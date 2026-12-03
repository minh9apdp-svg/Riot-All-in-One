# Riot All-in-One

Windows desktop registration assistant and local account manager.

## Build
GitHub Actions builds a Windows executable on pushes to main and on manual workflow dispatch.
Open Actions > Build Riot All-in-One EXE, then download the Riot-All-in-One-Windows artifact.

## Features
- Generate a random username and strong password.
- Open Riot's official signup page.
- Save local registration records.
- Passwords are encrypted with Windows DPAPI for the current Windows user.
- Export account metadata to CSV (passwords are intentionally excluded).

## Limitations
This app assists with registration; it does not automate bulk account creation or bypass CAPTCHA, email verification, rate limits, or Riot security controls. Complete registration and verification yourself on Riot's official website.

The EXE is a PS2EXE-packaged PowerShell/WinForms app, not a native standalone binary. Test it on Windows 10 before use.
