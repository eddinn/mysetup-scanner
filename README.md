# MySetup scan

Tells [MySetup](https://mysetup.is) what hardware your computer has. MySetup offers three ways to scan, on your build page:

| | Browser | Script | App |
|---|---|---|---|
| Needs | Nothing | Nothing installed | A download |
| Detail | Least | Full | Full |
| Best mark | Detected | Detected | Verified, when the app sends it |

This repository holds the app and the script. Both read the same report of your computer's hardware: the processor, graphics,
motherboard, memory and storage, by name only. You check it on your build page before anything is saved.

- **The app** is the easiest: download it, double-click it, and your report opens on a page in your web browser. Click **Send to
  mysetup.is** there and that tab goes on to choose your build ([the last steps](#last-send-it-to-your-build)). Its release for
  Windows and Linux is [app-v0.4.0](https://github.com/eddinn/mysetup-scanner/releases/tag/app-v0.4.0).
- **The script** is a text file you can read before you run it, for every system including macOS. It sends nothing: you copy its
  report and paste it on your build page ([the last steps](#last-paste-it-on-your-build)). Its release is
  [v0.3.0](https://github.com/eddinn/mysetup-scanner/releases/tag/v0.3.0).

The app sends only when you ask it to, only to mysetup.is, and only the report you see. You can copy and paste its report instead,
as with the script.

To keep your own record of how your computer changes over time, the history tool runs the scan on a schedule and keeps each change
in a Git repository of your own ([Keep your own history](#keep-your-own-history)).

Below, click a line to open its steps.

## The app, step by step

One file with nothing to install. It reads your hardware, and sends the report to mysetup.is only when you click **Send to
mysetup.is** (or type **y** where the terminal asks); it writes no files and installs nothing. Its page is served from your own computer only, and the app stops when you
click Done, close the page, or after 15 minutes.

There are two ways to start it. Pick one and follow its steps to the end:

- **Double-click it** (the usual way): your report opens on a page in your web browser, with a Send button and the steps.
- **In a terminal, with `--cli`**: the report is printed in the terminal, with the steps. This is the way on a server or over SSH.

<details>
<summary><b>Windows: download and double-click</b></summary>

1. Download the app: [mysetup-scan-windows-x86-64.exe](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-windows-x86-64.exe).
   On a Windows computer with an ARM processor (such as a Snapdragon laptop), download
   [mysetup-scan-windows-arm64.exe](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-windows-arm64.exe) instead.
2. If your browser says the file "isn't commonly downloaded", keep it:
   - in Edge, point at the warning, click the three dots `...`, click **Keep**, then **Show more**, then **Keep anyway**;
   - in Chrome, click **Keep**.
3. Open your Downloads folder: press the Windows key and **E** together, then click **Downloads** on the left.
4. Double-click **mysetup-scan-windows-x86-64**.
5. Windows shows a blue box, "Windows protected your PC". Click **More info**, then **Run anyway**. Windows says this because the app
   is new and not yet code-signed.
6. A page opens in your web browser with your report. Follow the steps on that page.

If Windows says **Smart App Control** blocked the app and offers no way to run it, use [the script](#the-script-step-by-step)
instead: Smart App Control blocks apps that are not code-signed yet.

</details>

<details>
<summary><b>Linux: download, extract and double-click</b></summary>

1. Download the app: [mysetup-scan-linux-x86-64.tar.gz](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-linux-x86-64.tar.gz).
   On an ARM computer, such as a Raspberry Pi 4 or 5 with a 64-bit system, download
   [mysetup-scan-linux-arm64.tar.gz](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-linux-arm64.tar.gz) instead; its names below end in `arm64`.
2. Open your Downloads folder in your file manager (on Ubuntu, the **Files** app).
3. Double-click **mysetup-scan-linux-x86-64.tar.gz**. Ubuntu's Files unpacks it into a new folder,
   **mysetup-scan-linux-x86-64**. If your file manager shows what is inside the file instead, right-click the file and click
   **Extract Here** (some file managers call it **Extract**).
4. Double-click the folder **mysetup-scan-linux-x86-64** to open it, then double-click **mysetup-scan** in it. If a box asks
   whether to run it, click **Run** (some file managers call it **Execute**).
5. A page opens in your web browser with your report. Follow the steps on that page.

The program in the download is already allowed to run; you do not need to change anything. If nothing happens at step 4, your file
manager does not start programs: follow **Linux: in a terminal** below instead. If something goes wrong, the app says so in a
message box.

</details>

<details>
<summary><b>Windows: in a terminal (<code>--cli</code>)</b></summary>

1. Download the app: [mysetup-scan-windows-x86-64.exe](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-windows-x86-64.exe) (on ARM,
   [mysetup-scan-windows-arm64.exe](https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-windows-arm64.exe), and use that name in step 4). If your browser warns
   about it, keep it as in step 2 of **Windows: download and double-click**.
2. Open PowerShell: press the Windows key, type **PowerShell**, and press **Enter**. A window opens where you can type.
3. Copy this line, paste it into PowerShell (a right-click in the window pastes), and press **Enter**. It takes PowerShell to your
   Downloads folder, wherever Windows keeps it:

   ```powershell
   cd (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path
   ```

4. Do the same with this line, which starts the app:

   ```powershell
   .\mysetup-scan-windows-x86-64.exe --cli
   ```

   If a blue box says "Windows protected your PC", click **More info**, then **Run anyway**.
5. The report is printed in the window, from the line `mysetup-report 1` down to `mysetup-report-end`, with the steps under it.
   The app then asks whether to send it: type **y**, press **Enter** and open the link it prints, as in
   [the last steps](#last-send-it-to-your-build). To copy and paste the report instead, press **Enter** alone, select the report's
   lines with the mouse, press **Ctrl+C**, and go on with [these steps](#last-paste-it-on-your-build).

</details>

<details>
<summary><b>Linux: in a terminal, or over SSH (<code>--cli</code>)</b></summary>

1. Open a terminal, the window where you type commands: press **Ctrl**, **Alt** and **T** together. That works on Ubuntu, Linux Mint
   and most others; if nothing opens, open your list of applications and search for **Terminal**. Over SSH, your SSH session is
   the terminal.
2. Copy each line below, paste it into the terminal with **Ctrl+Shift+V** (in a terminal, plain Ctrl+V does not paste), and press
   **Enter** after each. The first goes to your Downloads folder, whatever it is called in your language. The second downloads
   the app. The third unpacks it. The fourth starts it:

   ```sh
   cd "$(xdg-user-dir DOWNLOAD 2>/dev/null | grep -vxF "$HOME" || echo ~/Downloads)"
   curl -fLO https://github.com/eddinn/mysetup-scanner/releases/download/app-v0.4.0/mysetup-scan-linux-x86-64.tar.gz
   tar -xzf mysetup-scan-linux-x86-64.tar.gz
   ./mysetup-scan-linux-x86-64/mysetup-scan --cli
   ```

   On an ARM computer, write `arm64` instead of `x86-64` in the last three lines. If you already downloaded the file with your
   browser, skip the `curl` line.
3. The report is printed in the terminal, from the line `mysetup-report 1` down to `mysetup-report-end`, with the steps under it.
   The app then asks whether to send it: type **y**, press **Enter** and open the link it prints, as in
   [the last steps](#last-send-it-to-your-build); over SSH, open it in the browser of the computer you are sitting at. To copy and
   paste the report instead, press **Enter** alone, select the report's lines with the mouse, press **Ctrl+Shift+C**, and go on
   with [these steps](#last-paste-it-on-your-build).

Started with `sudo` (`sudo ./mysetup-scan-linux-x86-64/mysetup-scan --cli`), it also reads memory modules on systems without udev.

</details>

<details>
<summary><b>Mac</b></summary>

There is no Mac app yet. Use [the script](#the-script-step-by-step) (**On a Mac, in Terminal**).

</details>

| Option | Does |
|---|---|
| `--cli` | Prints the report in the terminal instead of opening the page |
| `--no-browser` | Serves the page without opening a browser, and prints its address to open yourself |
| `--help`, `--version` | Shows the options, or the version |

Started with `sudo` without `--cli`, the app reads first, then gives up root and opens the page in your browser as you. On a
computer with no desktop, such as a server you reach over SSH, it prints the report in the terminal, as `--cli` does.

### Check an app download

Each release carries `SHA256SUMS` and GitHub's attestation that its files were built from this repository at that tag:

```sh
sha256sum -c SHA256SUMS --ignore-missing
gh attestation verify mysetup-scan-linux-x86-64.tar.gz --repo eddinn/mysetup-scanner
```

Anyone can also rebuild the files and compare the bytes ([docs/app.md](docs/app.md#releases)). How the app reads each system, how
its page is hardened, and what has been tested are in [docs/app.md](docs/app.md).

## The script, step by step

A text file that prints the report. Please read it before you run it; it is meant to be read. It only reads: it uses no network,
writes no files, installs nothing and does not ask for root unless you say so. There is deliberately no pipe-to-shell one-liner,
since that would skip the reading. Your build page on MySetup serves the same files as the
[release](https://github.com/eddinn/mysetup-scanner/releases/tag/v0.3.0).

<details>
<summary><b>Windows, in PowerShell</b></summary>

1. Download [mysetup-scan.ps1](https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/mysetup-scan.ps1).
2. Open PowerShell: press the Windows key, type **PowerShell**, and press **Enter**. A window opens where you can type.
3. Copy this line, paste it into PowerShell (a right-click in the window pastes), and press **Enter**. It takes PowerShell to
   your Downloads folder, wherever Windows keeps it:

   ```powershell
   cd (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path
   ```

4. Do the same with this line. It runs the script and copies its report for you, so the window shows nothing; that is right:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\mysetup-scan.ps1 | Set-Clipboard
   ```

   Windows blocks unsigned scripts from the internet by default. `-ExecutionPolicy Bypass` lifts that for this one run and changes
   no setting. A work computer may still refuse it.
5. The report is now copied. Go on with [the last steps](#last-paste-it-on-your-build).

</details>

<details>
<summary><b>Mac, in Terminal</b></summary>

1. Download [mysetup-scan.sh](https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/mysetup-scan.sh).
2. Open Terminal: press **Cmd** and the **space bar** together, type **Terminal**, and press **Return**.
3. Copy this line, paste it into Terminal with **Cmd+V**, and press **Return**. It takes Terminal to your Downloads folder:

   ```sh
   cd ~/Downloads
   ```

4. Do the same with this line. It runs the script and copies its report for you:

   ```sh
   sh mysetup-scan.sh | pbcopy
   ```

5. The report is now copied, even though Terminal still shows a line saying to copy it. Go on with
   [the last steps](#last-paste-it-on-your-build).

</details>

<details>
<summary><b>Linux and other Unix-like systems</b></summary>

1. Download [mysetup-scan.sh](https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/mysetup-scan.sh).
2. Open a terminal: press **Ctrl**, **Alt** and **T** together, or search your applications for **Terminal**.
3. Copy each line, paste it into the terminal with **Ctrl+Shift+V**, and press **Enter**. The first goes to your Downloads folder;
   the second runs the script and puts its report in a file there; the third opens that file in your text editor:

   ```sh
   cd "$(xdg-user-dir DOWNLOAD 2>/dev/null | grep -vxF "$HOME" || echo ~/Downloads)"
   sh mysetup-scan.sh > mysetup-report.txt
   xdg-open mysetup-report.txt
   ```

4. In the text editor, press **Ctrl+A** to select everything, then **Ctrl+C** to copy it. Go on with
   [the last steps](#last-paste-it-on-your-build).

If the script says something it could use is missing, it prints the command to install it and leaves that to you. If it says
"untested on this system", check the report before you paste it.

</details>

<details>
<summary><b>A computer with no desktop, over SSH</b></summary>

Download and run it there, then copy the report from your own terminal window:

```sh
curl -fLO https://mysetup.is/scan-script/mysetup-scan.sh
sh mysetup-scan.sh
```

</details>

### Check a script download

Each release carries the two scripts, the two history tools ([Keep your own history](#keep-your-own-history)), `SHA256SUMS`, and
GitHub's attestation that these files were built from this repository at that release's tag:

```sh
sha256sum -c SHA256SUMS --ignore-missing
gh attestation verify mysetup-scan.sh --repo eddinn/mysetup-scanner
gh attestation verify keep-history.sh --repo eddinn/mysetup-scanner
```

MySetup's build page shows each file's SHA-256 too. The scripts are not code-signed yet. The report format is in
[docs/report-format.md](docs/report-format.md).

## Last: send it to your build

The app, on its page or in the terminal:

1. Send it: on its page, click **Send to mysetup.is**, and that tab goes on to mysetup.is; in the terminal where it asks, type
   **y** and press **Enter**, then open the link it prints in your web browser (on this computer or another): select it, copy it,
   paste it into the address bar and press **Enter**. It sends the report you see to mysetup.is, and nothing else. The link works
   once, for 30 minutes.
2. Sign in if it asks. Check that the scan shown is yours (the computer, the processor, the system).
3. Choose your build and click **Review this scan**. The build whose page you opened last is chosen already. No build yet? The
   page says how to make one.
4. Check each part, then click **Add these parts**. Nothing changes in your build until you do.

## Last: paste it on your build

1. Go to [mysetup.is/setups](https://mysetup.is/setups) in your web browser and sign in if it asks.
2. Click your build. No build yet? Click **Create setup** first.
3. Scroll down to **Hardware** and find **Scan this computer**.
4. Click in the box **Paste your report here** and paste: **Ctrl+V** (on a Mac **Cmd+V**).
5. Click **Review the report**. Check each part, then click **Add these parts**. Nothing changes in your build until you do.

## Keep your own history

The history tool keeps a record of your computer for you. It runs the scan on a schedule, every hour or every day, and keeps
every report that differs from the last one in a Git repository of your own: a folder in which Git keeps each version of a file
with its date. Later, one command shows when each part of your computer changed. The tool is a script of its own, beside the
scan: `keep-history.sh` for Linux, macOS and other Unix-like systems, and `keep-history.ps1` for Windows.

- The scan itself still writes no files and sends nothing. The history tool writes one file, `report.txt`, in the folder you give
  it, and commits that file alone.
- When nothing changed, it makes no commit and prints nothing. A scan that fails or stops halfway changes nothing. A commit that
  fails is made on the next run.
- Nothing is sent anywhere. The repository stays on your computer until you publish it yourself
  ([below](#publish-your-history)). MySetup does not read it: to update your build, paste the newest `report.txt` as in
  [the last steps](#last-paste-it-on-your-build).
- This history is of your computer's hardware. Your build's own history on MySetup, the revisions you publish there, comes as a
  Git repository too: on your build's page, open **Revision history**, then **Download the history as a Git repository**, and
  follow its steps (or use the list in Account settings).
- Git writes a name and an email address into every commit. The tool stops until you have set both for the repository (the
  `user.name` and `user.email` step below). Otherwise Git would make them up from your computer's user name and the computer's
  own name, which a report never carries.

The steps use the script. To have the tool run the app instead, give the app's path with `--scanner` (on Windows `-Scanner`)
before the repository; the tool runs it as with `--cli`, and the app then never sends. Keep to one of them: the app and the
script name themselves in the report and may list graphics in another order, so a switch between them makes a commit of its own.

Below, click a line to open its steps.

<details>
<summary><b>Linux and other Unix-like systems (every hour, with cron)</b></summary>

1. Open a terminal: press **Ctrl**, **Alt** and **T** together, or search your applications for **Terminal**. Paste each line
   below into it with **Ctrl+Shift+V** and press **Enter** after each.
2. Check that Git is installed:

   ```sh
   git --version
   ```

   It prints a version, such as `git version 2.47.3`. If it says `command not found`, install Git with the line for your system,
   then run `git --version` again:

   | System | Line |
   |---|---|
   | Debian, Ubuntu, Linux Mint | `sudo apt install git` |
   | Fedora | `sudo dnf install git` |
   | Arch Linux | `sudo pacman -S git` |
   | openSUSE | `sudo zypper install git` |

3. Make a folder for the tools, named `mysetup` in your home folder:

   ```sh
   mkdir -p ~/mysetup
   ```

4. Go into it:

   ```sh
   cd ~/mysetup
   ```

5. Download the scan and the history tool into it, one line at a time. Please read both files before you go on; they are meant
   to be read:

   ```sh
   curl -fLO https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/mysetup-scan.sh
   ```

   ```sh
   curl -fLO https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/keep-history.sh
   ```

6. Make the repository, a folder named `history` inside `mysetup`:

   ```sh
   git init -b main ~/mysetup/history
   ```

   It prints `Initialized empty Git repository in /home/you/mysetup/history/.git/`, with your own home folder. If it says
   `unknown switch 'b'`, your Git is older: run the line again without `-b main`.
7. Give the repository your name and email address, each in its own line. Put your own between the quotes. Anyone you publish the
   history to sees them. On GitHub you can keep your address private: under **Settings**, then **Emails**, GitHub gives you an
   address ending in `users.noreply.github.com` to use here.

   ```sh
   git -C ~/mysetup/history config user.name "Your Name"
   ```

   ```sh
   git -C ~/mysetup/history config user.email "you@example.org"
   ```

8. Run the tool once. It scans this computer and commits the first report:

   ```sh
   sh ~/mysetup/keep-history.sh ~/mysetup/history
   ```

   It prints `keep-history: committed "First MySetup report".`
9. Run the same line again. This time it prints nothing: nothing changed, so there is nothing to commit.
10. Make it run by itself every hour, at 17 minutes past. This line adds it to your *crontab*, your list of scheduled commands.
    Run it once only:

    ```sh
    (crontab -l 2>/dev/null; echo '17 * * * * sh "$HOME/mysetup/keep-history.sh" "$HOME/mysetup/history" >>"$HOME/mysetup/keep-history.log" 2>&1') | crontab -
    ```

    Then check that the line is there:

    ```sh
    crontab -l
    ```

    It prints the line you added. An hour when the computer is off is skipped; nothing is lost, as the next run sees the same
    hardware. If it says `crontab: command not found`, your system has no cron yet: install it with the lines for your system,
    then run the first line of this step again.

    | System | Lines |
    |---|---|
    | Debian, Ubuntu, Linux Mint | `sudo apt install cron` |
    | Fedora | `sudo dnf install cronie`, then `sudo systemctl enable --now crond` |
    | Arch Linux | `sudo pacman -S cronie`, then `sudo systemctl enable --now cronie` |

11. Each run that commits, or fails, writes a line about it at the end of `keep-history.log` in the `mysetup` folder; a run
    with no change writes nothing. To see whether the runs work, show its last lines, the newest at the bottom:

    ```sh
    tail -n 5 ~/mysetup/keep-history.log
    ```

    `keep-history: committed "MySetup report of 2026-12-13".` is a run that kept a change. A line saying the scan or Git failed
    is a run that changed nothing, and the next run tries again; run the line of step 8 yourself to see whether it still
    fails. To see when the newest line was written, `ls -l ~/mysetup/keep-history.log` shows the date and time.

To read your history, see [Read your history](#read-your-history). To stop the schedule, this line takes the tool's line out of
your crontab and leaves the rest:

```sh
crontab -l | grep -v keep-history.sh | crontab -
```

</details>

<details>
<summary><b>Mac (every hour, with cron)</b></summary>

These steps have not been tried on a real Mac yet. Please tell us how they went.

1. Open Terminal: press **Cmd** and the **space bar** together, type **Terminal**, and press **Return**. Paste each line below
   into it with **Cmd+V** and press **Return** after each.
2. Check that Git is installed:

   ```sh
   git --version
   ```

   If it prints a line starting with `git version`, go on. If a box asks to install the *command line
   developer tools*, click **Install**, wait until it is done, and run `git --version` again.
3. Do steps 3 to 9 of **Linux and other Unix-like systems** above: they are the same on a Mac, with **Cmd+V** to paste.
4. Make it run by itself every hour, at 17 minutes past. This line adds it to your *crontab*, your list of scheduled commands.
   Run it once only:

   ```sh
   (crontab -l 2>/dev/null; echo '17 * * * * sh "$HOME/mysetup/keep-history.sh" "$HOME/mysetup/history" >>"$HOME/mysetup/keep-history.log" 2>&1') | crontab -
   ```

   If macOS asks whether Terminal may administer your computer, click **OK**. Then check that the line is there:

   ```sh
   crontab -l
   ```

5. Each run that commits, or fails, writes a line about it at the end of `keep-history.log` in the `mysetup` folder, as in
   step 11 of **Linux and other Unix-like systems**: `tail -n 5 ~/mysetup/keep-history.log` shows the newest lines.

To stop the schedule, `crontab -l | grep -v keep-history.sh | crontab -` takes the tool's line out of your crontab.

</details>

<details>
<summary><b>Windows (every day, with Task Scheduler)</b></summary>

1. Open PowerShell: press the Windows key, type **PowerShell**, and press **Enter**. Paste each line below into it with a
   right-click in the window, and press **Enter** after each.
2. Check that Git is installed:

   ```powershell
   git --version
   ```

   It prints a version, such as `git version 2.56.1.windows.2`. If it says `git` is not recognized, install Git with this line,
   click **Yes** if Windows asks whether to allow it, then close PowerShell, open it again as in step 1, and run `git --version`
   again:

   ```powershell
   winget install --id Git.Git -e --source winget
   ```

3. Download [mysetup-scan.ps1](https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/mysetup-scan.ps1) and
   [keep-history.ps1](https://github.com/eddinn/mysetup-scanner/releases/download/v0.3.0/keep-history.ps1) with your web
   browser. Please read both files before you go on; they are meant to be read.
4. Go to your Downloads folder, wherever Windows keeps it:

   ```powershell
   cd (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path
   ```

5. Make a folder for the tools, named `mysetup` in your home folder:

   ```powershell
   New-Item -ItemType Directory -Force "$HOME\mysetup"
   ```

6. Move the two files into it. If your browser named one `keep-history (1).ps1` because you downloaded it before, rename it first.

   ```powershell
   Move-Item mysetup-scan.ps1, keep-history.ps1 "$HOME\mysetup"
   ```

7. Make the repository, a folder named `history` inside `mysetup`:

   ```powershell
   git init -b main "$HOME\mysetup\history"
   ```

   It prints `Initialized empty Git repository in C:/Users/you/mysetup/history/.git/`, with your own user folder.
8. Give the repository your name and email address, each in its own line. Put your own between the quotes. Anyone you publish the
   history to sees them. On GitHub you can keep your address private: under **Settings**, then **Emails**, GitHub gives you an
   address ending in `users.noreply.github.com` to use here.

   ```powershell
   git -C "$HOME\mysetup\history" config user.name "Your Name"
   ```

   ```powershell
   git -C "$HOME\mysetup\history" config user.email "you@example.org"
   ```

9. Run the tool once. It scans this computer and commits the first report, in a few seconds:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\mysetup\keep-history.ps1" "$HOME\mysetup\history"
   ```

   It prints `keep-history: committed "First MySetup report".` `-ExecutionPolicy Bypass` lets Windows run the two downloaded
   scripts for this one run and changes no setting.
10. Run the same line again. This time it prints nothing: nothing changed, so there is nothing to commit.
11. Make it run by itself every day. The first three lines below describe the task: what it runs, when (every day at 9 in the
    morning), and that it runs as soon as the computer is on if it was off at 9, and on battery too. The fourth line hands it to
    Task Scheduler, under the name **MySetup history**. Run them in this order:

    ```powershell
    $Action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$HOME\mysetup\keep-history.ps1`" `"$HOME\mysetup\history`""
    ```

    ```powershell
    $Trigger = New-ScheduledTaskTrigger -Daily -At 9am
    ```

    ```powershell
    $Settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    ```

    ```powershell
    Register-ScheduledTask -TaskName 'MySetup history' -Action $Action -Trigger $Trigger -Settings $Settings
    ```

    The last line prints the task with the state `Ready`. To try it now rather than tomorrow, run
    `Start-ScheduledTask -TaskName 'MySetup history'`. A PowerShell window may show for a moment while it runs.

12. To see whether the runs work, ask Task Scheduler how the last one went:

    ```powershell
    Get-ScheduledTaskInfo -TaskName 'MySetup history'
    ```

    `LastTaskResult` is `0` when the last run committed a change or found none. `1` means the scan or Git failed and nothing
    changed, and `2` that the repository is not ready: run the line of step 9 yourself to see why. The next run tries again.

To stop the schedule, this line removes the task:

```powershell
Unregister-ScheduledTask -TaskName 'MySetup history' -Confirm:$false
```

</details>

### Read your history

Every commit is one change of your computer. In the terminal or PowerShell where you set it up:

1. The list of changes, newest first, one line each:

   ```sh
   git -C ~/mysetup/history log --oneline
   ```

   Each line is a commit, such as `3f2a9c1 MySetup report of 2026-12-13`. Under each commit's title, `git log` without
   `--oneline` shows which fields changed, such as `Changed: storage.1.model, storage.1.size_bytes`.
2. What changed in each, newest first:

   ```sh
   git -C ~/mysetup/history log -p report.txt
   ```

   A line starting with `-` is what the computer had before, a line starting with `+` what it had after. Press **Space** for more
   and **q** to quit.

On Windows, write `"$HOME\mysetup\history"` instead of `~/mysetup/history`.

### Sign your history

A signature shows that the commits are yours and unchanged. When the repository is set to sign, the tool's commits are signed
from then on; earlier commits stay as they were. The scheduled runs happen with no one there to type a passphrase, so these steps
make a key used for nothing but signing this history, without a passphrase. If you would rather sign with a key of your own that
has a passphrase, the runs fail while it is locked, and the first run after you unlock it commits what changed.

**Linux and Mac**, in the terminal:

1. Make your `.ssh` folder, if there is none yet, readable by you alone:

   ```sh
   mkdir -p -m 700 ~/.ssh
   ```

2. Make the key in it:

   ```sh
   ssh-keygen -t ed25519 -N "" -C "MySetup history" -f ~/.ssh/mysetup-history
   ```

3. Tell the repository to sign with it, in three lines:

   ```sh
   git -C ~/mysetup/history config gpg.format ssh
   ```

   ```sh
   git -C ~/mysetup/history config user.signingkey ~/.ssh/mysetup-history.pub
   ```

   ```sh
   git -C ~/mysetup/history config commit.gpgsign true
   ```

4. After the next commit, check that it is signed. This prints `-----BEGIN SSH SIGNATURE-----`:

   ```sh
   git -C ~/mysetup/history cat-file commit HEAD | grep 'BEGIN SSH SIGNATURE'
   ```

**Windows**, in PowerShell:

1. Make your `.ssh` folder, if there is none yet:

   ```powershell
   New-Item -ItemType Directory -Force "$HOME\.ssh"
   ```

2. Make the key. The `'""'` is right: it is how PowerShell passes an empty passphrase.

   ```powershell
   ssh-keygen -t ed25519 -N '""' -C "MySetup history" -f "$HOME\.ssh\mysetup-history"
   ```

3. Tell the repository to sign with it, in three lines:

   ```powershell
   git -C "$HOME\mysetup\history" config gpg.format ssh
   ```

   ```powershell
   git -C "$HOME\mysetup\history" config user.signingkey "$HOME\.ssh\mysetup-history.pub"
   ```

   ```powershell
   git -C "$HOME\mysetup\history" config commit.gpgsign true
   ```

4. After the next commit, check that it is signed. This prints `-----BEGIN SSH SIGNATURE-----`:

   ```powershell
   git -C "$HOME\mysetup\history" cat-file commit HEAD | Select-String 'BEGIN SSH SIGNATURE'
   ```

On GitHub, a signed commit shows **Verified** once GitHub knows the key. Open **Settings**, then **SSH and GPG keys**, click
**New SSH key**, choose **Signing Key** as the key type, and paste the contents of `mysetup-history.pub`. Show it with
`cat ~/.ssh/mysetup-history.pub`, or on Windows `Get-Content "$HOME\.ssh\mysetup-history.pub"`. The commits' email address must
be one of your addresses on GitHub, such as the `users.noreply.github.com` one.

### Publish your history

The tool never publishes anything. To publish your history, push the repository to a Git host of your choice whenever you like.
Everyone who can see it there sees each report, which carries your computer's hardware by name and never a serial number, user
name, computer name or address. They also see the date of each change, and the name and email address you set in step 7 (on
Windows, step 8). On GitHub:

1. On github.com, click **+** at the top, then **New repository**. Name it, for example, `mysetup-history`. Choose **Public** or
   **Private**, leave everything else as it is (no README), and click **Create repository**.
2. Tell your repository where it goes. Put your GitHub user name in place of `YOU`:

   ```sh
   git -C ~/mysetup/history remote add origin https://github.com/YOU/mysetup-history.git
   ```

3. Push it. Git asks you to sign in to GitHub the first time; on Windows, a window opens for that.

   ```sh
   git -C ~/mysetup/history push -u origin main
   ```

   If you made the repository without `-b main` (the `git init` step), write `master` instead of `main`.

4. Later, push again to publish what has changed since:

   ```sh
   git -C ~/mysetup/history push
   ```

On Windows, write `"$HOME\mysetup\history"` instead of `~/mysetup/history`.

## What the script needs

| System | Reads with | To install | Tested on a real machine |
|---|---|---|---|
| Windows x86-64 | Windows' own classes | Nothing | Yes |
| Windows on ARM | Windows' own classes | Nothing | No |
| Linux x86-64 with systemd | `/sys`, `lscpu`, `lsblk`, `udevadm`, `lspci` | Nothing; `pciutils` adds graphics names | Yes |
| Linux on ARM, such as a Raspberry Pi | The same, and the device tree | Nothing; `pciutils` adds graphics names | No |
| Linux without systemd, such as Alpine, Void or some NAS | `/sys`, `/proc` | `dmidecode` and root for memory modules | No |
| macOS | `sysctl`, `system_profiler`, `diskutil` | Nothing | No |
| FreeBSD | `sysctl`, `pciconf`, `kenv`, `geom` | `dmidecode` and root for memory modules | No |
| OpenBSD, NetBSD, illumos | `sysctl` or their own tools | `dmidecode` and root for memory modules | No: the basics only |

The Unix script itself needs only `sh`, `awk`, `tr`, `uname`, `id` and `sort`. Everything else is optional and tried in order. When
something is missing, the script prints the exact install command for your system and leaves it to you. It installs nothing.

`--with-root` uses `dmidecode` through `sudo` or `doas` to read memory modules where they cannot be read otherwise. It is never
used without being asked for, and it is used for nothing else.

Until a real machine of a system has passed, the script says "untested on this system" there and the report says `tested=no`.
Please check such a report before you paste it, and tell us how it went: that is how a system gets listed.

Inside WSL the script sends you to the Windows script, because WSL sees virtual hardware. In a virtual machine or a container it
reports what it was given and says so.

## What it never reads or sends

Usernames, hostnames, IP or MAC addresses, motherboard or system UUIDs, machine GUIDs, Windows SIDs, product keys, serial numbers of
the computer, its chassis or any part, asset tags, file paths, file names, network names or other software. The app sends nothing
but the report, and only when you ask it to.

Some sources hold such things beside what the report wants. So sources are read by exact key, and only the fields named in one
function can be printed. The tests build made-up computers whose sources are full of planted serial numbers, hostnames and
addresses, and fail if any get through.

## Development

The scripts need only what they check for themselves. The tests need Python 3 (its standard library only), and the linters
`shellcheck` and PSScriptAnalyzer (`Install-Module PSScriptAnalyzer -Scope CurrentUser`). The same steps run for every change to the
scripts or tests, in two places. This repository lives on MySetup's own Git server, and GitHub is its mirror, which receives every
push. The lint, the tests, the run on Linux and the runs in containers of eight other distributions are on that server's own runner
([`.forgejo/workflows/scripts.yml`](.forgejo/workflows/scripts.yml)). Windows and macOS, and Windows and Linux on ARM processors,
which need GitHub's runners, run there ([`.github/workflows/scripts.yml`](.github/workflows/scripts.yml)).

**Linux, macOS and other Unix-like systems:**

```sh
shellcheck -s sh scripts/mysetup-scan.sh scripts/keep-history.sh
python3 -B tests/test_scan_sh.py
python3 -B tests/test_keep_history.py
sh scripts/mysetup-scan.sh > report.txt
python3 -B tests/validate_report.py report.txt
```

`shellcheck` checks the scan and the history tool as POSIX `sh`. `test_scan_sh.py` runs the scan on made-up computers: fake commands and files whose
sources are full of planted serial numbers, hostnames and addresses, none of which may reach the report; it runs under every shell
(dash, bash in POSIX mode, BusyBox sh, zsh, ksh, mksh, yash) and awk it finds. The last two lines scan the computer you are on and
check its report against [docs/report-format.md](docs/report-format.md); inside WSL the script declines, as it does for members.
`test_keep_history.py` runs the history tool with a made-up scan in a throwaway repository whose path has spaces and letters
beyond ASCII: a first commit, an unchanged run, a change, a scan that fails or stops halfway, a commit that fails, a Git that
converts line endings, one run at a time, an app that must get no input, and the refusals (no repository, a folder inside
another repository, no name or email, a folder that cannot be written).

**Windows, in PowerShell:**

```powershell
Invoke-ScriptAnalyzer -Path scripts\mysetup-scan.ps1 -Severity Warning,Error -ExcludeRule PSAvoidUsingWriteHost
Invoke-ScriptAnalyzer -Path scripts\keep-history.ps1 -Severity Warning,Error -ExcludeRule PSAvoidUsingWriteHost
powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_scan_ps1.ps1 -ReportPath made-up.txt
python -B tests\validate_report.py made-up.txt
powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_keep_history.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\mysetup-scan.ps1 | Set-Content -Encoding ascii report.txt
python -B tests\validate_report.py report.txt
```

`test_scan_ps1.ps1` does the same with a made-up computer, by standing in for Windows' classes; `-ReportPath` keeps its report for
the check. `test_keep_history.ps1` tests the Windows history tool as `test_keep_history.py` does the other. The last two lines
scan this computer with the members' own command.

`-B` keeps Python from writing bytecode into `tests/`; `report.txt` and `made-up.txt` are ignored by Git.

The app has its own steps in [docs/app.md](docs/app.md#build-and-test).

`tools/measure-matches.php` measures how often real reports' parts match the MySetup catalogue, through the site's own parser and
matcher; it runs in `php artisan tinker` in a checkout of the site (the file says how).

A release of the scripts starts from a signed tag `v<version>` matching the scripts' version, with its notes in `docs/releases/`,
which end with the link to every change since the scripts' release before (`compare/v<before>...v<version>`).
The release workflow checks the version, attaches the two scripts, the two history tools and `SHA256SUMS`, attests them and drafts the release, which a
person reads and publishes with `gh release edit v<version> --draft=false --latest=false`: the repository's latest release is
the app's. Run by hand on a branch, it does the checks and stops before the attestation and the release. The app's
releases start from a tag `app-v<version>` and have their own workflow ([docs/app.md](docs/app.md#releases)).

## Licence

Apache-2.0.
