<#
    Tests scripts/keep-history.ps1 against a made-up scan and a throwaway Git repository; no real computer is read.

        powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_keep_history.ps1
#>

$ErrorActionPreference = 'Continue'
$script:Failures = 0
$Tool = Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts\keep-history.ps1'

function Assert-That([bool]$Condition, [string]$What) {
    if ($Condition) { Write-Output "ok   $What" } else { Write-Output "FAIL $What"; $script:Failures++ }
}

$Folder = Join-Path ([IO.Path]::GetTempPath()) ("keep-history-" + [guid]::NewGuid().ToString('N'))
$Repository = Join-Path $Folder 'history'
$null = New-Item -ItemType Directory -Path $Repository
# A Git of its own: no global or system settings of whoever runs the tests.
$env:GIT_CONFIG_NOSYSTEM = '1'
$env:GIT_CONFIG_GLOBAL = Join-Path $Folder 'gitconfig'

$Output = Join-Path $Folder 'scan-output'
$Status = Join-Path $Folder 'scan-status'
$Arguments = Join-Path $Folder 'scan-arguments'
$Scan = Join-Path $Folder 'mysetup-scan.ps1'
[IO.File]::WriteAllText($Scan, @"
Write-Host 'MySetup scan, made up. It sends nothing anywhere.'
Write-Host ''
foreach (`$Line in [IO.File]::ReadAllLines('$Output')) { Write-Output `$Line }
Write-Host ''
Write-Host 'A note, made up.'
exit ([int][IO.File]::ReadAllText('$Status'))
"@)
$App = Join-Path $Folder 'mysetup-scan.cmd'
[IO.File]::WriteAllText($App, "@echo off`r`necho %*> `"$Arguments`"`r`ntype `"$Output`"`r`nexit /b 0`r`n")

$Report = "mysetup-report 1`nsource=script-ps1/0.2.0`ntested=yes`nos.family=windows`nstorage.0.model=Samsung SSD 990 PRO 2TB`nmysetup-report-end`n"

function Set-Scan([string]$Text, [int]$Code = 0) {
    [IO.File]::WriteAllText($Output, $Text)
    [IO.File]::WriteAllText($Status, [string]$Code)
}

function Invoke-Tool([string[]]$More = @(), [string]$Target = $Repository) {
    $Out = Join-Path $Folder 'tool-out'
    $Err = Join-Path $Folder 'tool-err'
    $Line = "-NoProfile -ExecutionPolicy Bypass -File `"$Tool`" `"$Target`" " + ($More -join ' ')
    $Process = Start-Process -FilePath 'powershell.exe' -ArgumentList $Line -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $Out -RedirectStandardError $Err
    return [pscustomobject]@{ Code = $Process.ExitCode; Out = [IO.File]::ReadAllText($Out); Err = [IO.File]::ReadAllText($Err) }
}

function Get-Commits {
    $null = & git -C $Repository rev-parse --verify --quiet HEAD
    if ($LASTEXITCODE -ne 0) { return @() }
    return @(& git -C $Repository log --format=%s)
}

try {
    & git -C $Repository init -q
    & git -C $Repository config user.name 'Test Member'
    & git -C $Repository config user.email 'member@example.org'
    $ReportFile = Join-Path $Repository 'report.txt'

    Set-Scan $Report
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
    Assert-That ($Result.Code -eq 0) "the first report is committed ($($Result.Err.Trim()))"
    Assert-That ((@(Get-Commits) -join '|') -ceq 'First MySetup report') 'as the first report'
    Assert-That ([IO.File]::ReadAllText($ReportFile) -ceq $Report) 'report.txt holds the report alone, with LF line endings'
    Assert-That (-not ([IO.File]::ReadAllText($ReportFile).Contains('made up'))) 'the notes around it are left out'
    Assert-That ($Result.Out.Contains('committed "First MySetup report"')) 'it says what it committed'
    $Left = @(Get-ChildItem -LiteralPath $Repository -Force | ForEach-Object { $_.Name } | Sort-Object)
    Assert-That (($Left -join ',') -ceq '.git,report.txt') 'no file is left behind'

    [IO.File]::SetLastWriteTimeUtc($ReportFile, [datetime]'2001-09-09')
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
    Assert-That (($Result.Code -eq 0) -and ($Result.Out -eq '') -and ($Result.Err -eq '')) 'an unchanged computer prints nothing'
    Assert-That (@(Get-Commits).Count -eq 1) 'and makes no commit'
    Assert-That ([IO.File]::GetLastWriteTimeUtc($ReportFile) -eq [datetime]'2001-09-09') 'and leaves report.txt as it is'

    Set-Scan ($Report.Replace('Samsung SSD 990 PRO 2TB', 'WD Black SN850X 4TB').Replace('tested=yes', 'tested=no'))
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
    Assert-That (($Result.Code -eq 0) -and ((@(Get-Commits)[0]) -cmatch '^MySetup report of \d{4}-\d{2}-\d{2}$')) 'a change is committed'
    Assert-That (((& git -C $Repository log -1 --format=%b) -join '').Trim() -ceq 'Changed: storage.0.model, tested') 'with what changed'
    $Kept = [IO.File]::ReadAllText($ReportFile)

    foreach ($Case in @(@($Report.Replace("mysetup-report-end`n", ''), 0), @('', 0), @($Report, 4))) {
        Set-Scan $Case[0] $Case[1]
        $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
        Assert-That (($Result.Code -eq 1) -and $Result.Err.Contains('report.txt is unchanged')) "a cut-short report or a failed scan fails (exit $($Case[1]))"
        Assert-That (([IO.File]::ReadAllText($ReportFile) -ceq $Kept) -and (@(Get-Commits).Count -eq 2)) 'and changes nothing'
    }

    Set-Scan $Report.Replace('source=script-ps1/0.2.0', 'source=app/0.3.0')
    $Result = Invoke-Tool @('-Scanner', "`"$App`"")
    Assert-That (($Result.Code -eq 0) -and ([IO.File]::ReadAllText($Arguments).Trim() -ceq '--cli')) 'the app is run in the terminal mode'
    Assert-That (@(Get-Commits).Count -eq 3) 'and its report committed'

    # Without -Scanner: mysetup-scan.ps1 beside the tool.
    Copy-Item -LiteralPath $Tool -Destination (Join-Path $Folder 'keep-history.ps1')
    Set-Scan $Report.Replace('tested=yes', 'tested=beside')
    $Saved = $Tool
    $Tool = Join-Path $Folder 'keep-history.ps1'
    $Result = Invoke-Tool @()
    $Tool = $Saved
    Assert-That (($Result.Code -eq 0) -and (@(Get-Commits).Count -eq 4)) "the scan beside the tool is the default ($($Result.Err.Trim()))"

    # Git for Windows converts line endings by default; the report goes in as written, with no warning.
    & git -C $Repository config core.autocrlf true
    & git -C $Repository config core.safecrlf true
    Set-Scan $Report.Replace('tested=yes', 'tested=crlf')
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
    Assert-That (($Result.Code -eq 0) -and ($Result.Err -eq '') -and (@(Get-Commits).Count -eq 5)) "a Git that converts line endings changes nothing ($($Result.Err.Trim()))"
    Assert-That ([IO.File]::ReadAllText($ReportFile) -ceq $Report.Replace('tested=yes', 'tested=crlf')) 'and report.txt keeps LF'
    & git -C $Repository config --unset core.autocrlf
    & git -C $Repository config --unset core.safecrlf

    $Plain = Join-Path $Folder 'plain'
    $null = New-Item -ItemType Directory -Path $Plain
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"") $Plain
    Assert-That (($Result.Code -eq 2) -and $Result.Err.Contains('git init')) 'a folder that is not a repository is refused'
    & git -C $Repository config --unset user.email
    $Result = Invoke-Tool @('-Scanner', "`"$Scan`"")
    Assert-That (($Result.Code -eq 2) -and $Result.Err.Contains('user.email')) 'a repository without a name and email set is refused'
    $Result = Invoke-Tool @() ''
    Assert-That (($Result.Code -eq 2) -and $Result.Err.Contains('Usage:')) 'no repository is wrong use'
}
finally {
    Remove-Item -LiteralPath $Folder -Recurse -Force -ErrorAction SilentlyContinue
}

if ($script:Failures -gt 0) { Write-Output "$script:Failures failed"; exit 1 }
Write-Output 'all passed'
