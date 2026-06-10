---
name: black-screen-sidecar-rescue
description: Build, audit, or repair a local macOS rescue automation for a broken-screen MacBook that uses an iPad as a Sidecar display. Use when the user needs keyboard-only or blind access after login, Hammerspoon hotkeys, SidecarCore CLI/private API fallback, System Settings Displays automation, iPad Sidecar troubleshooting, or a post-login recovery path when the built-in display is black and external HDMI may not be available.
---

# Black-Screen Sidecar Rescue

## Quick Start

Use this skill to create the strongest software-only Sidecar rescue path possible:

1. Confirm the hard boundary: Sidecar and Hammerspoon are post-login tools; they cannot reliably bypass macOS login, FileVault, or first password after restart.
2. Prefer this runtime order after login: SidecarCore CLI direct connect -> Hammerspoon Displays automation -> spoken/logged failure.
3. Keep the hotkey blind-friendly, for example `Command + Option + Control + I`.
4. Log to the Desktop and speak status with `say` so the user gets feedback on a black screen.
5. Validate with an external monitor first, then test sleep/wake + Touch ID + no-monitor as a separate field test.

For multilingual user-facing quick starts, read `references/language-quickstarts.md`.
For the original case study and requirements trail, read `references/case-study.md`.
For user-facing guides, use `assets/sidecar-rescue-guide.png` or the portable fallback `assets/sidecar-rescue-flow.svg`.

## Decision Tree

- **Cold boot or restart**: explain that Touch ID usually cannot perform first login. Recommend blind password entry, automatic login only with explicit security consent, or a hardware video path.
- **Sleep/lock wake**: use Touch ID, then rely on Hammerspoon startup/wake retry and hotkey.
- **Logged in but black screen**: install or repair the SidecarCore CLI and Hammerspoon rescue script.
- **Sidecar visible but wrong mode**: do not treat the iPad tile as success; verify the mode is not `Linked keyboard and mouse`.
- **CLI fails**: fall back to System Settings > Displays > Add Display > iPad > Use as.

## Implementation Pattern

1. Create a local Objective-C helper from `scripts/sidecar-rescue-cli.m` and compile it with:

```bash
clang -fobjc-arc -fblocks -framework Foundation scripts/sidecar-rescue-cli.m -o sidecar-rescue-cli
```

2. Install a Hammerspoon config based on `scripts/hammerspoon-sidecar-rescue.lua`.
3. Bind exactly one hotkey:

```lua
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "I", function()
  rescueSidecar("hotkey")
end)
```

4. Run the rescue order:

- Try `sidecar-rescue-cli connect "<iPad name>"`.
- Treat `connected` or `The device is already in use` as success.
- If CLI fails, open `x-apple.systempreferences:com.apple.Displays-Settings.extension`.
- Use AX selectors first; only use System Settings window-relative coordinates as fallback.
- Choose the `airplayvideo` / display entry, not the `Link keyboard and mouse` entry.
- Select the iPad tile, open `Use as`, change away from `Linked keyboard and mouse`, then choose `Mirror for Built-in Display` when available.

## Validation

Run the strongest available local checks:

- `sidecar-rescue-cli devices` shows the target iPad.
- Hammerspoon reloads and lists the hotkey.
- The log contains `success: SidecarCore CLI direct connect completed` or `success: final Use as is Mirror for Built-in Display`.
- System Profiler shows Sidecar as an AirPlay virtual display when connected.
- A no-monitor test is not complete unless the user confirms the workflow after unplugging HDMI.

## Safety Rules

- Never claim lock-screen Sidecar is reliable.
- Never enable automatic login, disable FileVault, or change account security without explicit user confirmation.
- Never rely only on old Screen Mirroring menu automation when Displays > Add Display is known to be the reliable path.
- Archive old helper scripts instead of deleting them.
- Keep the automation local; it must not require Codex at runtime.
