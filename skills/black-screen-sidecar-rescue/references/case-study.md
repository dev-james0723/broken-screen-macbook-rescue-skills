# Case Study: Broken-Screen MacBook Sidecar Rescue

## User Instructions Captured

- Build a reliable local macOS automation for a broken-screen MacBook.
- The iPad name is exactly `James iPad`.
- Hammerspoon is already installed.
- Bind exactly `Command + Option + Control + I`.
- The automation must run locally through Hammerspoon and must not require Codex at runtime.
- Use Computer Use or visual inspection to verify the actual macOS UI.
- Route through System Settings > Displays, not only the old Screen Mirroring menu.
- Click the Add Display `+` dropdown if `James iPad` is not visible.
- Choose `James iPad` from the Add Display menu.
- Select the `James iPad` display tile.
- Open the `Use as` dropdown.
- If it says `Linked keyboard and mouse`, change it to `Extended or mirrored display`.
- If available, set final mode to `Mirror for Built-in Display`.
- Success is `Mirror for Built-in Display` or at least `Extended or mirrored display`, never `Linked keyboard and mouse`.
- Use AX selectors where possible, coordinate fallback relative to System Settings window only.
- Log major steps and failures to `~/Desktop/sidecar-rescue.log`.
- Retry once after login/wake through `hs.caffeinate.watcher`; no infinite loops.
- Later requirement: make it work when no HDMI/external monitor is connected.
- Later requirement: research hard whether pure software can solve cold boot / lock screen / black screen.
- Later requirement: package the whole solved workflow as reusable skills and prepare GitHub upload.

## Important UI Facts

- Add Display control can appear as `AXPopUpButton | plus | Add`.
- Connected iPad tile can appear as `AXButton | Airplay Video James iPad` or `AXButton | James iPad`.
- Wrong mode: `Linked keyboard and mouse`.
- First conversion option: `Extended or mirrored display`.
- Final target: `Mirror for Built-in Display`.
- Add Display menu may contain two iPad entries:
  - `Link keyboard and mouse to` with a Universal Control-style item.
  - `Mirror or extend to` with `airplayvideo`, which is the target.

## What Failed

- A wrapper around old scripts was not reliable enough.
- Screen Mirroring-menu-only automation was not the right route.
- Treating a visible iPad tile as success was wrong; the tile could still represent Universal Control.
- Broad AX tree walks over System Settings were slow and sometimes timed out.
- Coordinate clicks failed until the code handled Hammerspoon geometry objects correctly.
- GUI verification after a successful private API connect was too fragile for black-screen rescue.
- Lock-screen hotkeys and pre-login GUI automation were not reliable.

## Final Working Logic

1. Archive old conflicting helpers.
2. Replace `~/.hammerspoon/init.lua` cleanly.
3. Build a local Objective-C helper using the private `SidecarCore.framework`.
4. In Hammerspoon, on startup/wake/hotkey:
   - Refuse or log if the macOS session is locked.
   - Speak status with `/usr/bin/say`.
   - Try `sidecar-rescue-cli connect "James iPad"` first.
   - Treat `connected` or `The device is already in use` as success.
   - Only if the CLI fails, open System Settings > Displays and use AX/relative-click fallback.
5. Keep logs on the Desktop.
6. Keep the shortcut blind-friendly and deterministic.

## Hard Boundary

This workflow cannot reliably bypass a true password login screen after shutdown/restart. Hammerspoon runs in the user GUI session. The best software-only path is to avoid shutdown, wake from sleep, unlock with Touch ID, and let the startup/wake retry or hotkey run.

## Evidence Commands

```bash
fdesetup status
system_profiler SPDisplaysDataType
~/.hammerspoon/bin/sidecar-rescue-cli devices
tail -n 80 ~/Desktop/sidecar-rescue.log
hs -c 'for _, h in ipairs(hs.hotkey.getHotkeys()) do print(table.concat(h.mods or {}, "+"), h.key or "") end'
```

