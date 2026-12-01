---
name: android-qa-test
description: Test an Android app on a real phone over adb, end to end - from a test plan, checklist, acceptance criteria, a developer's fix list or a previous report - installing the APK, creating clearly marked QA accounts with e-mail aliases, driving the app with uiautomator and adb input, collecting screenshots and recordings, and delivering an HTML report plus a printable PDF. Use when the user asks to test, QA, validate, smoke-test, retest or replay tests of an Android app or APK on a connected device.
---

# Android app testing over adb

You test an app on the user's real phone and hand back a report a team can act on. The phone is driven by `adb`: you read the screen with `uiautomator dump`, act with `adb shell input`, and back every result with a screenshot. The same flow works for:

- a first full pass over a test plan;
- a smoke test of a new build;
- checking a developer's list of fixes;
- replaying an earlier report.

Helper scripts are in `scripts/` next to this file. Call them by absolute path.

## 0. Inputs to gather first

Ask only for what you cannot find:

1. **What to test.** This can be a test plan, a checklist, acceptance criteria, a fix list, or a previous report (read an artifact link with the Artifact tool). If the user gives only "test the app", draft a short plan from the app's main screens and ask them to confirm it before starting. Number every test point. Each one becomes one item in the report, with its wording quoted verbatim.
2. **The APK and the device.** Look in `~/Downloads` for the newest `*.apk`, or ask.
3. **The base e-mail for aliases.** Ask which mailbox to use, and check that its provider supports plus-addressing (`name+tag@domain`); most do. Also ask how confirmation e-mails will be read: a mail app on the phone, or the user forwarding links. Never assume a specific provider.
4. **Roles the app cannot grant itself,** such as admin, moderator or staff. See step 3.
5. **Related web pieces.** Ask whether there is a website or repo to check too, such as deep links, terms pages or a deploy.

Write the report in the language of the test plan. Verdicts are **OK**, **Parcial**, **Falha** and **Não testado**. On a retest of fixes, "OK" can read "Corrigido". Use the plan's own words for the labels when it has them.

## 1. Preflight

```bash
export QA_OUT=<scratchpad>/qa              # evidence and report go here
export QA_ACCOUNTS=<project>/contas-teste.md
S=~/.claude/skills/android-qa-test/scripts
adb devices                                 # exactly one device, state "device"
adb shell wm size                           # coordinates depend on this size
AAPT=$(ls -d ~/Android/Sdk/build-tools/*/ | tail -1)aapt
$AAPT dump badging app.apk | head -1        # package, versionCode, versionName
adb shell dumpsys package <package> | grep -E "versionName|versionCode|lastUpdateTime"
```

- **Install:** use `adb install -r app.apk`. Installing on top keeps the app data. Skip it if the same `versionCode` is already installed. Do a clean install (`adb uninstall` first) only when the plan tests the first run, and only with the user's OK, because it wipes data.
- **Report header:** record the device model, Android version, resolution, app version and build (`adb shell getprop ro.product.model`, `ro.build.version.release`).

Wake the phone and open the app:

```bash
adb shell input keyevent KEYCODE_WAKEUP
adb shell monkey -p <package> 1
```

## 2. Driving the phone

| Need | Command |
|---|---|
| See what's on screen | `$S/ui.sh` (text and labels with tap centers) · `$S/ui.sh --click` also lists unlabeled clickable icons |
| Tap by text | `$S/tap.sh "Continuar"` · `$S/tap.sh -n 2 "Sair"` |
| Tap by position | `adb shell input tap X Y` |
| Type | `adb shell input text 'Nome%sSobrenome'` (`%s` = space) |
| Password | `$S/type-secret.sh` (never echoes it) |
| Scroll | `adb shell input swipe 360 1200 360 500 400` (down); reverse the y values to go up |
| Back / hide keyboard | `adb shell input keyevent 4` |
| Screenshot | `$S/shot.sh NAME`, then Read the jpg |
| Short-lived states | `$S/record.sh NAME 5 "<adb command>"` → contact sheet of frames |
| Status bar or detail check | `$S/crop.sh NAME 0 0 720 260` |

Lessons from earlier runs:

- **Look before you judge.** `ui.sh` gives text and positions. Only a screenshot shows overlap, clipping, colors, or something hidden behind a system bar. Read the screenshot for every visual claim.
- **Dialogs may be invisible to uiautomator.** In WebView, Capacitor or React Native apps, modal dialogs often don't appear in the dump. Screenshot them and work out the tap point from the image. A 540px-wide jpg maps to the real screen at ×(screen width / 540).
- **Off-screen elements report collapsed bounds,** for example `y1 == y2` or `(0,0)`. Scroll, then dump again.
- **Unlabeled icons.** An icon with no label has no text to match. Use `ui.sh --click` and pick it by its bounds. Report the missing label as an accessibility finding.
- **Typing limits.** `adb input text` cannot type accented characters. Type the plain letter and note it, because it changes stored data. Wrap `!` and quotes in single quotes. Read the field back with `ui.sh` to catch stray characters. Pressing `KEYCODE_ESCAPE` (111) once appended a `>`. Close the keyboard with Back (4).
- **Back inside a multi-step form** may go to the previous step instead of closing the keyboard. Check which step you are on afterwards.
- **Wait for loading before the evidence shot.** A screenshot taken right after navigation can show only a spinner. Poll `ui.sh` until the expected text is there, then shoot. Re-take any evidence that shows a loading screen.
- **System bars.** The navigation bar is roughly the bottom 90px on a 1600px-tall screen, and the status bar the top ~45px. A button whose bounds reach into the navigation bar is behind it. Content visible behind the clock counts as overlap even when the bar has a translucent background. Crop and look.
- **Pickers.** Native date and time pickers show up in the dump as columns of values: tap the value, then `DEFINIR` or `OK`. Native selects open a full-screen list.
- **Settle time.** Use `sleep 1.5–3` after taps that navigate or load. Use `record.sh` for anything that lasts under a second, such as spinners, toasts or scroll-to-top.

## 3. Test accounts

- **Names make it obvious they are QA.** Use `<Role> Teste QA <N>` (or `<Role> QA Test <N>` in English). Use a new suffix per test round so old data doesn't interfere. Put "Conta de teste QA - ignorar" in bios and descriptions, and "TESTE QA <N> - ignorar" in anything created, like posts, orders, events or forms.
- **E-mail aliases:** `<base>+qa<role><N>@<domain>`. Each account gets its own alias, all landing in one mailbox.
- **One shared generated password per round,** created with `openssl rand -hex 4` plus a prefix and a symbol. Store it only in `$QA_ACCOUNTS` (see `templates/accounts-example.md`), never in chat or reports. Tell the user the file is sensitive.
- **Plan the account matrix from the test plan.** List every role the plan needs, including "another account of the same type". Examples: a second user to receive notifications, a second seller for a duplicate-registration check, a buyer and a seller for one transaction. Create all accounts upfront.
- **E-mail confirmation:** open the mail app on the phone (`adb shell monkey -p <mail package> 1`; find the package with `pm list packages | grep -i mail`). Open the newest confirmation addressed to *that alias*. Check the recipient, because confirmations for different aliases land in the same thread. Tap the confirm button and note whether the link opens the app or the browser.
- **Elevated roles: stop and ask.** Create the account as a normal user, then ask the user to promote it in the backend ("Created Admin Teste QA 2, please give it admin rights and tell me when done"). After they confirm, restart the app (`adb shell am force-stop <pkg>`, then launch it) and check that the admin entry appears. Never try to escalate privileges yourself.
- **Partial accounts for negative tests:** to check a validation error during sign-up, such as a duplicate document or invalid data, stop that account's sign-up at the relevant step and run the check yourself.

**Subagents.** Account creation is long and repetitive, so you can delegate it to subagents (for example Sonnet) if the user wants. With one phone, run them **one at a time**, because parallel agents tap over each other. Each brief includes:

- the script paths;
- the account data;
- where to read the password and the rule never to print it;
- the exact steps, the stop point and the final state (logged out on the login screen);
- the pitfalls above;
- a request to report bugs with exact on-screen text.

Treat their reports as claims. Verify anything that goes into the report yourself.

## 4. Upload media

If any test needs an image or video upload, generate test media and put it in the phone's gallery first:

```bash
$S/media.sh 200     # qa-image.jpg, qa-video-10s.mp4, qa-video-long.mp4 (200 s) → /sdcard/DCIM/QA
```

Set the long video's length just above the app's limit, for example 200 s for a 3-minute cap. If the files don't show in the picker, newer Android may ignore the scan broadcast. Run `adb shell content call --uri content://media --method scan_volume --arg external_primary`, or force-stop the gallery and picker apps. Delete the files afterwards with `adb shell rm -r /sdcard/DCIM/QA`.

## 5. Running the tests

1. **Order by dependency, not by number.** Example: an admin approves an account before others can find it, a seller lists an item before a buyer purchases it, and a review comes after the service is completed. Each account switch costs a logout and a login, so batch the tests per account.
2. **Login and logout.** Use the app's own path (profile, settings, sign out, confirm) and the e-mail and password fields. Once you know the coordinates, write small per-app helpers into `$QA_OUT`. Re-entering the app is itself evidence for checks like "goes straight to Home".
3. **Each test point** gets the action, a wait for a settled screen, a screenshot named `t<N>-<what>`, and a verdict:
   - **OK:** fully meets the plan's wording.
   - **Parcial:** meets part of it, for example one of two screens. Say which part fails.
   - **Falha:** not met.
   - **Não testado:** couldn't be done. Say why, for example "needs a second device" or "no Apple ID available".
4. **Destructive or confirmation actions:** screenshot the dialog. Where it's safe, check that cancel leaves the state unchanged and that confirm applies the change. Ask before anything irreversible on data that isn't QA data.
5. **Note side findings** as you go: untranslated text, number and date formatting (`5.0` vs `5,0`), plurals, dead links, missing accessibility labels, elements behind system bars. They go in the bug list or "Observações", not into the verdicts.
6. **Keep a list of test data you leave behind,** such as accounts, posts and orders, for the report.

### Web and deploy checks

When the app opens site pages, such as terms or privacy, or uses deep links:

```bash
$S/site-check.sh https://<site> /legal/terms /legal/privacy /app
```

A SPA that returns 200 on `/` but 404 on deep routes is missing its fallback. Compare with the repo's deploy config (`Dockerfile`, `nginx.conf`, `_redirects`, `vercel.json`). If the repo already has the fallback, compare the live `server:` header with the image in the Dockerfile. A mismatch means the host isn't building from the repo, so the cause is the deployment and not the code. Report it that way, and recheck after a redeploy.

## 6. Report

Start from `templates/report-template.html` and replace its DemoApp placeholders. For a full test plan, use one `<section>` per app area. For a list of fixes, use a single section. Keep this structure:

- **Header:** app, version and build, test date, device, how it was tested. Name earlier reports in plain text; link them only if asked.
- **Resumo:** count pills per verdict and the summary table.
- **Items:** one `article.item.<ok|parcial|falha|nt>` per test point:
  - a blockquote with the plan's text verbatim;
  - a verdict pill and the observed result, quoting on-screen text exactly;
  - screenshots on the right.
  - Use `<div class="cols many">` for items with three or more screenshots, so the images go in a row under the text, and `<div class="cols noimg">` for items with none.
- **Para corrigir:** a numbered list of problems. Mark ones fixed later with a green pill, for example "Corrigido pela equipe de revisão", and only after you re-verify them.
- **Observações:** minor notes and the test data left in the app.

Publish it as an Artifact, after the `quickstart` and design steps the Artifact tool requires. The page goes in `$QA_OUT/report/index.html`, with the screenshots in `$QA_OUT/report/img/` passed through `files` and `root`. Check that every referenced image exists:

```bash
for f in $(grep -oE 'img/[^"]+\.jpg' index.html | sort -u); do [ -f "$f" ] || echo MISSING $f; done
```

The template's print CSS (`@media print`) does the following:

- forces light colors;
- shrinks screenshots and floats them beside the text;
- keeps each item whole on a page (`break-inside: avoid`).

Keep all of that when editing.

## 7. PDF

```bash
$S/build-pdf.sh $QA_OUT/report/index.html <project>/<App>-teste-<versão>.pdf
```

The script prints the page count and writes `<pdf>-pages.png`. Read that image and check that no item is split across pages and that no screenshot sits apart from its text. Then send the PDF with SendUserFile.

Printing from inside the claude.ai viewer can split items, because the page sits inside an embedded frame. Tell the user to print from the artifact's own page, or to use the PDF.

## 8. Wrap-up

- Tell the user the counts per verdict, the main failures, and the report link.
- Remind them that the report is private until they share it.
- Remind them that the accounts file holds the password.
- List what you couldn't check.
- Remove the generated media from the phone (`/sdcard/DCIM/QA`). Leave the QA accounts, since the next round may reuse them, unless the user says otherwise.
