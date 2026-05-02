# C³ — Chrome for Claude for Chrome

A 30-line launcher that opens Google Chrome with `--silent-debugger-extension-api` so [Claude for Chrome](https://www.anthropic.com/news/claude-for-chrome) can drive your browser without the **"Claude is debugging this browser — Cancel"** banner appearing every few seconds.

**It does not touch Chrome.** Google's signed `Chrome.app` is left exactly as Google shipped it. Auto-updates work normally. Uninstalling C³ is a single `rm`.

## What it actually is

`Chrome (Quiet).app` is a standalone macOS app bundle whose entire executable is:

```bash
#!/bin/bash
exec /usr/bin/open -ga "Google Chrome" --args --silent-debugger-extension-api
```

That's it. Two lines. It launches your normal Google Chrome with one extra flag, so the Chrome DevTools Protocol infobar that Claude for Chrome triggers stays hidden. Same profile, same extensions, same everything — same Chrome, just quieter.

## Install

### Option 1: One-line install (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/rsktaker/c3/main/scripts/install.sh | bash
```

Downloads the latest release, strips the macOS quarantine attribute (so Gatekeeper accepts the ad-hoc signature), and drops `Chrome (Quiet).app` into `/Applications`.

### Option 2: Manual

1. Download `Chrome-Quiet.zip` from the [latest release](https://github.com/rsktaker/c3/releases/latest).
2. Unzip it and move `Chrome (Quiet).app` into `/Applications`.
3. **Important:** the first time you double-click it, macOS will say *"Apple could not verify…"*. **Don't move it to Trash.** Right-click the app → **Open** → **Open**. After that one ceremony, future launches are unprompted.

   Or, from the terminal, skip the dialog entirely:
   ```bash
   xattr -cr "/Applications/Chrome (Quiet).app"
   ```

## Use

Just open `Chrome (Quiet).app` instead of `Google Chrome.app`. Same profile, same tabs, same extensions — the debugger banner is gone.

To make it your default Dock entry (swaps `Google Chrome` → `Chrome (Quiet)`, backs up your Dock plist first):

```bash
~/Documents/c3/scripts/set-as-default.sh
```

Reverse with `scripts/restore-dock.sh`.

## Uninstall

```bash
rm -rf "/Applications/Chrome (Quiet).app"
```

That's the entire footprint. C³ writes nothing else to disk and modifies no system state.

## Is this safe?

Fair question for anything you `curl | bash`. Three things to know:

1. **Chrome itself is untouched.** The launcher is a sibling app in `/Applications`, not a modified Chrome bundle. Google's code signature on `Chrome.app` is intact and notarized — verify with `codesign -dv "/Applications/Google Chrome.app"`.
2. **The launcher is 30 bytes of shell.** [Read it.](Chrome%20%28Quiet%29.app/Contents/MacOS/launcher) There is nothing else.
3. **The flag is documented Chromium behavior.** `--silent-debugger-extension-api` is a [public Chromium switch](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/chrome/common/chrome_switches.cc) that suppresses the DevTools Protocol infobar for extensions using `chrome.debugger`. It does not change what the extension can do — it only hides the banner. Claude for Chrome's permissions are unchanged.

## Why

Claude for Chrome attaches via the Chrome DevTools Protocol to read and act on the page. Chrome shows a persistent yellow banner whenever any extension is attached this way, with a "Cancel" button that detaches it. That banner is good security UX in general — and intolerable when you're using an agent that legitimately stays attached for a whole session.

Google ships a flag for exactly this case. C³ is a thirty-byte way to use it.

## License

MIT. See [LICENSE](LICENSE).
