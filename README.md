# claude-skill-android-qa

A [Claude Code](https://claude.com/claude-code) skill for testing an Android app on a real phone over `adb`, end to end. Give it a test plan, a checklist, a developer's fix list or an earlier report, and Claude:

- checks the APK version and installs it on the phone;
- creates clearly marked QA accounts with e-mail aliases (`you+qauser1@domain`) and confirms them through the mail app on the phone;
- asks you to promote any account that needs admin rights in your backend;
- generates test images and videos when a test needs an upload;
- drives the app with `uiautomator dump` and `adb shell input`, backing every result with a screenshot or a screen recording;
- writes an HTML report with one card per test point, and prints it to an A4 PDF.

## Install

```bash
git clone https://github.com/TsukiGva2/claude-skill-android-qa ~/.claude/skills/android-qa-test
```

Then ask Claude Code to test your app, or run `/android-qa-test`.

## Requirements

- `adb` and an Android phone with USB debugging enabled
- Android SDK build-tools (`aapt`), for reading the APK version
- Python 3 with Pillow
- `ffmpeg`, for recordings and test media
- Chromium and `poppler-utils` (`pdftoppm`, `pdfinfo`), for the PDF

## Contents

| Path | What it is |
|---|---|
| `SKILL.md` | The full flow Claude follows: inputs, preflight, driving the phone, accounts, media, running the tests, report, PDF |
| `scripts/ui.sh` | Lists on-screen elements with tap coordinates |
| `scripts/tap.sh` | Taps an element by its text |
| `scripts/shot.sh`, `scripts/crop.sh` | Takes a screenshot, crops a detail |
| `scripts/record.sh` | Records the screen and makes a contact sheet of frames, to catch spinners and toasts |
| `scripts/type-secret.sh` | Types the QA password without showing it |
| `scripts/media.sh` | Generates a test image and test videos and pushes them to the phone's gallery |
| `scripts/site-check.sh` | Checks that a website's deep links load, and shows which server answers |
| `scripts/build-pdf.sh` | Prints the report to a PDF and makes a page strip to check page breaks |
| `templates/report-template.html` | The report layout, with placeholder content |
| `templates/accounts-example.md` | The format of the QA accounts file |

The report template is written in Portuguese; Claude writes the report in the language of your test plan.
