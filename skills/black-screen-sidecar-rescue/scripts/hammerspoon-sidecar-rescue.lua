-- Template excerpt for a blind Sidecar rescue hotkey.
-- Replace TARGET_DEVICE, SIDECAR_CLI, and LOG_PATH for the target Mac.

local TARGET_DEVICE = "James iPad"
local SIDECAR_CLI = os.getenv("HOME") .. "/.hammerspoon/bin/sidecar-rescue-cli"
local LOG_PATH = os.getenv("HOME") .. "/Desktop/sidecar-rescue.log"
local running = false

local function log(message)
  local line = os.date("%Y-%m-%d %H:%M:%S") .. " " .. tostring(message)
  print(line)
  local file = io.open(LOG_PATH, "a")
  if file then file:write(line .. "\n"); file:close() end
end

local function shellQuote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function announce(message)
  hs.execute("/usr/bin/say " .. shellQuote(message) .. " >/dev/null 2>&1 &", false)
end

local function sessionLocked()
  local ok, props = pcall(function() return hs.caffeinate.sessionProperties() end)
  return ok and type(props) == "table" and (
    props.CGSSessionScreenIsLocked == true or
    props.kCGSessionLoginDoneKey == false or
    props.kCGSSessionLoginDoneKey == false
  )
end

local function runCli(args, timeoutSeconds)
  local command = shellQuote(SIDECAR_CLI)
  for _, arg in ipairs(args or {}) do command = command .. " " .. shellQuote(arg) end
  local tenths = math.max(1, math.floor((timeoutSeconds or 28) * 10))
  local script = [[
tmp="$(/usr/bin/mktemp /tmp/sidecar-rescue-cli.XXXXXX)"
( ]] .. command .. [[ ) >"$tmp" 2>&1 &
pid=$!
i=0
while /bin/kill -0 "$pid" 2>/dev/null; do
  if [ "$i" -ge ]] .. tostring(tenths) .. [[ ]; then
    /bin/kill -TERM "$pid" 2>/dev/null
    /bin/sleep 0.2
    /bin/kill -KILL "$pid" 2>/dev/null
    /bin/cat "$tmp"; /bin/rm -f "$tmp"; exit 124
  fi
  /bin/sleep 0.1
  i=$((i + 1))
done
/bin/wait "$pid"; code=$?
/bin/cat "$tmp"; /bin/rm -f "$tmp"; exit "$code"
]]
  local output, ok, _, rc = hs.execute("/bin/zsh -lc " .. shellQuote(script), false)
  return rc or (ok and 0 or nil), output or ""
end

local function connectSidecar()
  log("trying SidecarCore CLI direct connect")
  local code, output = runCli({ "connect", TARGET_DEVICE }, 28)
  local lower = output:lower()
  if code == 0 or lower:find("already in use", 1, true) then
    log("success: SidecarCore CLI direct connect completed")
    announce("Sidecar connected.")
    return true
  end
  log("SidecarCore CLI connect failed: exit=" .. tostring(code) .. " output=" .. output)
  return false
end

function rescueSidecar(trigger)
  if running then return end
  if sessionLocked() then
    log("skipped " .. tostring(trigger) .. ": macOS session is locked")
    announce("Mac is locked. Unlock first.")
    return
  end
  running = true
  announce("Sidecar rescue started.")
  connectSidecar()
  running = false
end

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "I", function() rescueSidecar("hotkey") end)

local wakeWatcher = hs.caffeinate.watcher.new(function(event)
  if event == hs.caffeinate.watcher.systemDidWake
    or event == hs.caffeinate.watcher.screensDidWake
    or event == hs.caffeinate.watcher.screensDidUnlock
    or event == hs.caffeinate.watcher.sessionDidBecomeActive then
    hs.timer.doAfter(8, function() rescueSidecar("post-login/wake") end)
  end
end)
wakeWatcher:start()
hs.timer.doAfter(10, function() rescueSidecar("post-login/startup") end)
log("loaded Sidecar rescue")
