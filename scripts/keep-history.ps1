<#
    MySetup: keep this computer's report history in a Git repository of your own.

        powershell -NoProfile -ExecutionPolicy Bypass -File keep-history.ps1 REPOSITORY [-Scanner FILE]

    It runs the MySetup scan (mysetup-scan.ps1 beside this file, or the app, mysetup-scan-windows-x86-64.exe, named with
    -Scanner), checks that it gave a whole report, and when the report differs from the one last committed, writes it to
    report.txt in REPOSITORY and commits that file alone. An unchanged computer makes no commit and leaves report.txt as it
    is. The commit is signed when the repository's Git signs commits (git config commit.gpgsign true). Nothing is sent
    anywhere, and nothing else is changed: publishing the repository is up to you. The steps, Task Scheduler included, are
    in the README ("Keep your own history").

    Exit code: 0 committed or unchanged; 1 the scan or the commit failed (report.txt keeps the last whole report); 2 wrong
    use or a repository that is not ready.
#>
param(
    [Parameter(Position = 0)][string]$Repository,
    [string]$Scanner,
    [switch]$Help
)

# Not 'Stop': Windows PowerShell 5.1 turns a program's error output into an exception then. Each step checks its own result.
$ErrorActionPreference = 'Continue'

function Write-Usage {
    [Console]::Error.WriteLine("Keeps this computer's MySetup report history in a Git repository of your own.")
    [Console]::Error.WriteLine('')
    [Console]::Error.WriteLine('Usage: powershell -NoProfile -ExecutionPolicy Bypass -File keep-history.ps1 REPOSITORY ' +
        '[-Scanner FILE]')
    [Console]::Error.WriteLine('')
    [Console]::Error.WriteLine('  -Scanner FILE  The scan to run: mysetup-scan.ps1 (the default, beside this file) or the app.')
    [Console]::Error.WriteLine('')
    [Console]::Error.WriteLine('It commits REPOSITORY\report.txt when the report changed, and nothing when it did not.')
}

function Exit-With([int]$Code, [string]$Message) {
    [Console]::Error.WriteLine("keep-history: $Message")
    exit $Code
}

if ($Help) { Write-Usage; exit 0 }
if (-not $Repository) { Write-Usage; exit 2 }
# Set here, not in param(): Windows PowerShell 5.1 has no $PSScriptRoot there when run with -File.
if (-not $Scanner) { $Scanner = Join-Path $PSScriptRoot 'mysetup-scan.ps1' }

if (-not (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)) { Exit-With 2 'Git is not installed.' }
if (-not (Test-Path -LiteralPath $Scanner -PathType Leaf)) { Exit-With 2 "There is no scan at $Scanner." }
$Scanner = (Resolve-Path -LiteralPath $Scanner).ProviderPath
$NotReady = "$Repository is not a Git repository of its own. Make it one first: git init `"$Repository`""
# The folder as named, never a path read back from Git: Windows PowerShell 5.1 reads a program's output in the console's code
# page, so a folder named with letters beyond ASCII (a user folder with an o with two dots, say) would come back garbled. This
# file itself stays ASCII, as 5.1 reads a script without a byte order mark in the ANSI code page.
$Top = Resolve-Path -LiteralPath $Repository -ErrorAction SilentlyContinue
if (-not $Top -or -not (Test-Path -LiteralPath $Top.ProviderPath -PathType Container)) { Exit-With 2 $NotReady }
$Top = $Top.ProviderPath
# The folder itself, not the top of a repository it is in (a user folder kept in Git, say), where report.txt would go into
# that other repository and its commits.
$Cdup = & git -C $Top rev-parse --show-cdup
if ($LASTEXITCODE -ne 0 -or $Cdup) { Exit-With 2 $NotReady }
# Only a name and an email set on purpose: otherwise Git makes them up from this computer's user and host names, which a
# report never carries and a published history would.
foreach ($Key in 'user.name', 'user.email') {
    $Value = & git -C $Top config $Key
    if ($LASTEXITCODE -ne 0 -or -not $Value) {
        Exit-With 2 "Git has no $Key for $Top. Set one, for example: git -C `"$Top`" config $Key `"...`""
    }
}

$Base = Join-Path $Top ".report.txt.$PID"
$Raw = "$Base.scan"
$Errors = "$Base.err"
$NoInput = "$Base.in"
$New = $Base
# In the repository's own .git folder, built from the folder as named, so no path is read back from Git. Only a .git that is
# a file (a worktree, a submodule) needs Git to name the place, which is ASCII for a usual path.
if (Test-Path -LiteralPath (Join-Path $Top '.git') -PathType Container) { $Lock = Join-Path $Top '.git\keep-history.lock' }
else {
    $Lock = [string](& git -C $Top rev-parse --git-path keep-history.lock)
    if ($LASTEXITCODE -ne 0 -or -not $Lock) { Exit-With 1 'Git could not name its own folder.' }
    if (-not [IO.Path]::IsPathRooted($Lock)) { $Lock = Join-Path $Top $Lock }
}
# One run at a time: a run that is still going commits what changed, so this one is not needed. A lock older than an hour
# was left by a run that was cut off (a power cut, say) and is taken over. Two runs that take over the same old lock at the
# same moment can both go on; the worst then is that one fails on Git's own lock, says so, and the next run commits.
try { $null = New-Item -ItemType Directory -Path $Lock -ErrorAction Stop }
catch {
    $Held = Get-Item -LiteralPath $Lock -Force -ErrorAction SilentlyContinue
    # No lock to wait for, so the folder could not be written: a Git folder made as administrator, say, or a full disk.
    if (-not $Held) { Exit-With 1 "Nothing can be written in Git's folder of $Top, so report.txt is unchanged." }
    if ($Held.LastWriteTime -gt (Get-Date).AddHours(-1)) { exit 0 }
    try {
        Remove-Item -LiteralPath $Lock -Force -ErrorAction Stop
        $null = New-Item -ItemType Directory -Path $Lock -ErrorAction Stop
    }
    catch { exit 0 }
}
try {
    try {
        try { [IO.File]::WriteAllText($Raw, '') }
        catch { Exit-With 1 "Nothing can be written in $Top, so report.txt is unchanged." }
        # Its own process with every stream a file: the app sees no console, so it never asks whether to send or waits for Enter,
        # and its notes are kept for a failure only, so a quiet day prints nothing.
        [IO.File]::WriteAllText($NoInput, '')
        if ($Scanner -like '*.ps1') {
            $Process = Start-Process -FilePath 'powershell.exe' `
                -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$Scanner`"" -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $Raw -RedirectStandardError $Errors -RedirectStandardInput $NoInput
        }
        else {
            $Process = Start-Process -FilePath $Scanner -ArgumentList '--cli' -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $Raw -RedirectStandardError $Errors -RedirectStandardInput $NoInput
        }
        $ScanErrors = if (Test-Path -LiteralPath $Errors) { [IO.File]::ReadAllText($Errors) } else { '' }
        if ($Process.ExitCode -ne 0) {
            [Console]::Error.Write($ScanErrors)
            Exit-With 1 'The scan failed, so report.txt is unchanged.'
        }

        # The report alone, from its first line to its last (docs/report-format.md: a reader ignores anything around it, as the
        # notes the PowerShell scan prints beside it), with LF line endings as on every other system.
        $Lines = New-Object System.Collections.ArrayList
        $Found = $false
        $Ended = $false
        foreach ($Line in ([IO.File]::ReadAllText($Raw) -split "`r?`n")) {
            if (-not $Found -and $Line -ceq 'mysetup-report 1') { $Found = $true }
            if ($Found) {
                [void]$Lines.Add($Line)
                if ($Line -ceq 'mysetup-report-end') { $Ended = $true; break }
            }
        }
        if (-not $Ended) {
            [Console]::Error.Write($ScanErrors)
            Exit-With 1 'The scan gave no whole report, so report.txt is unchanged.'
        }
        $Text = ($Lines -join "`n") + "`n"

        $Report = Join-Path $Top 'report.txt'
        $Same = (Test-Path -LiteralPath $Report -PathType Leaf) -and ([IO.File]::ReadAllText($Report) -ceq $Text)
        if (-not $Same) {
            [IO.File]::WriteAllText($New, $Text, (New-Object System.Text.ASCIIEncoding))
            # [NullString]::Value, not $null: PowerShell passes $null to .NET as an empty path, which Replace refuses.
            if (Test-Path -LiteralPath $Report) { [IO.File]::Replace($New, $Report, [NullString]::Value) }
            else { [IO.File]::Move($New, $Report) }
        }
    }
    catch {
        Exit-With 1 "report.txt could not be written in ${Top}: $($_.Exception.Message)"
    }
    finally {
        foreach ($File in $Raw, $Errors, $NoInput, $New) { Remove-Item -LiteralPath $File -Force -ErrorAction SilentlyContinue }
    }

    # report.txt goes into Git as written, LF and all: Git for Windows converts line endings by default (core.autocrlf true)
    # and warns about it on every change.
    $Bytes = @('-c', 'core.autocrlf=false', '-c', 'core.safecrlf=false')
    & git -C $Top @Bytes add -- report.txt
    if ($LASTEXITCODE -ne 0) { Exit-With 1 'Git could not add report.txt.' }
    # Against the last commit, not the file: a commit that failed (a signing key that was locked, say) is made next time.
    $null = & git -C $Top rev-parse --verify --quiet HEAD
    if ($LASTEXITCODE -eq 0) {
        & git -C $Top @Bytes diff --cached --quiet HEAD -- report.txt
        if ($LASTEXITCODE -eq 0) { exit 0 }
        # Each field once, byte by byte in order, as the other tool's sort gives them.
        $Fields = [string[]]@(& git -C $Top @Bytes diff --cached --no-color -U0 HEAD -- report.txt | ForEach-Object {
                if ($_ -cmatch '^[-+]([a-z][a-z0-9_.]*)=') { $Matches[1] }
            } | Select-Object -Unique)
        [Array]::Sort($Fields, [StringComparer]::Ordinal)
        $Message = @('-m', "MySetup report of $(Get-Date -Format 'yyyy-MM-dd')", '-m', "Changed: $($Fields -join ', ')")
    }
    else {
        $Message = @('-m', 'First MySetup report')
    }
    & git -C $Top @Bytes commit -q @Message -- report.txt
    if ($LASTEXITCODE -ne 0) { Exit-With 1 'Git could not commit report.txt; it is added, and the next run tries again.' }
    # The quotes are added here: Windows PowerShell 5.1 drops double quotes inside a program's arguments.
    $Subject = & git -C $Top log -1 --format=%s
    Write-Output "keep-history: committed `"$Subject`"."
    exit 0
}
finally {
    # exit runs this too, so the lock goes with every run that took it.
    Remove-Item -LiteralPath $Lock -Force -ErrorAction SilentlyContinue
}
