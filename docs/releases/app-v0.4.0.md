Version 0.4.0 of the MySetup scan app, for Windows and Linux: **the same computer gives the same report, byte for byte.** It reads
your computer's hardware (the computer's own model, processor, graphics, motherboard, memory and storage, by name only) and shows
the report on a page in your web browser, or in the terminal with `--cli`. You check every part on
[MySetup](https://mysetup.is) before anything is saved.

**What it sends, and when:** only when you click **Send to mysetup.is** on its page, or type **y** where the terminal asks; only to
mysetup.is over HTTPS; and only the report you see. It writes no files and installs nothing.

**New since 0.3.0**

- **The same report every time:** disks and graphics are listed by what they are, not in the order the system found them at
  start-up, which could change from one boot to the next. A disk's or a card's number in the report (`storage.0`, `gpu.1`) is only
  its place in the report.
- **For your own history:** the scan scripts' new history tool (scripts release
  [v0.3.0](https://github.com/eddinn/mysetup-scanner/releases/tag/v0.3.0)) can run the app instead of the script, with
  `--scanner`. It then runs as with `--cli`, with no one to answer, so it never sends. The steps are in the
  [README](https://github.com/eddinn/mysetup-scanner/blob/app-v0.4.0/README.md#keep-your-own-history).

Sending works as in 0.3.0: click **Send to mysetup.is** (in the terminal, type **y**), and the tab goes on to MySetup, where you
choose the build, check each part and click **Add these parts**. Nothing changes in your build until you do.

Each file comes with `SHA256SUMS` and GitHub's attestation that it was built from this repository at this tag. The app is not
code-signed yet, so Windows SmartScreen warns about it: click **More info**, then **Run anyway**.

**All changes since app-v0.3.0:** [app-v0.3.0...app-v0.4.0](https://github.com/eddinn/mysetup-scanner/compare/app-v0.3.0...app-v0.4.0), every commit and changed file between the two tags.
