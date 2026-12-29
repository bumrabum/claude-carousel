# Build Claude Carousel on Windows

For Claude Code on a Windows computer. The person wants this app built from source here, installed and working.
Explain steps in simple words, in the person's language. `README.md` describes what the app does and how the code is laid out.

## Company rules come first

This may be a work computer. If a company policy blocks an install, the build or the finished app
(AppLocker, WDAC / App Control, Smart App Control, antivirus, "blocked by your administrator"), stop.
Show the exact message and say that IT has to allow it. Don't work around the block: no policy or antivirus changes,
no exclusions, no renaming or moving files to get past it.

## 1. Check what is installed

Run in PowerShell:

```powershell
node --version      # need 18 or newer
rustc -vV           # need "host: x86_64-pc-windows-msvc" (or aarch64-pc-windows-msvc on ARM)
claude --version    # used for the "next step" texts
& "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
```

The last command prints a folder if the C++ build tools are there (on ARM, look for the ARM64 tools instead).
WebView2 is also needed; Windows 10 and 11 normally have it.

## 2. Install what is missing

Tell the person what is missing and ask before installing. The C++ tools take several GB and need admin rights.

```powershell
winget install OpenJS.NodeJS.LTS
winget install Rustlang.Rustup
winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

Open a new terminal afterwards so that `PATH` is up to date.

## 3. Build

In the folder with this file. A short path such as `C:\src\claude-carousel` outside OneDrive avoids path and sync problems.

```powershell
npm.cmd ci
npm.cmd run tauri build -- --no-bundle
```

`npm.cmd` works even where PowerShell scripts are disabled. The first build takes several minutes.
Result: `src-tauri\target\release\claude-carousel.exe`.

The build downloads packages from `registry.npmjs.org` and `crates.io`. If the company network blocks them,
ask the person whether the company has its own mirror or proxy.

## 4. Check what it sees

```powershell
cd src-tauri
cargo test
cargo test real_machine -- --ignored --nocapture     # sessions found on this computer
cargo test real_summaries -- --ignored --nocapture   # next steps for 5 sessions; calls claude, uses the subscription
```

## 5. Install and start

Copy the file to its permanent place **before** the first start: "Start at login" remembers the path it was started from.

```powershell
.\install-windows.ps1
```

Run it from the project folder in a normal PowerShell window. It closes a running copy, copies the app to
`%LOCALAPPDATA%\Programs\ClaudeCarousel\ClaudeCarousel.exe`, starts it and prints the login entries.
If another copy of the app was started here earlier, switch "Start at login" off and on in the tray menu to save the new path.

Done means:

- the icon is in the tray (maybe under the `^` arrow), and Ctrl+Shift+C shows and hides the carousel;
- cards show recent sessions with a next step;
- **Open** opens the right session;
- "Start at login" is ticked in the tray menu.

## Where to look if something doesn't work

Confirm the cause before changing anything.

| Problem | Look at |
|---|---|
| No cards from the desktop app | `claude_app_dir` in `scanner.rs` lists the folders it tries. Find the one that has `claude-code-sessions` and compare |
| Cards, but no next steps | `summaries.log` in `%APPDATA%\dev.local.claude-carousel\`. If `claude` is the npm version (`claude.cmd`), `call_claude` in `summarizer.rs` may fail: Rust refuses line breaks in arguments to `.cmd` files, and `PROMPT` has them. Setting `claudePath` in `state.json` to a real `claude.exe` avoids that |
| **Open** does nothing or opens the wrong thing | `open_url` in `actions.rs` (links to the Claude app), `resume_in_terminal` (CLI sessions) |
| Ctrl+Shift+C does nothing | Another app uses it. Change `hotkey` in `state.json` and restart |

Keep fixes small, keep the Mac behaviour as it is, and run `cargo test` after them.
At the end, tell the person what was changed, so the same fixes can go into the main repository.
