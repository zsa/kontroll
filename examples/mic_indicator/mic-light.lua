-- Mic indicator: light one keyboard key while any app is using a microphone.
-- Needs Kontroll 2.0 or later.
local KONTROLL = "/usr/local/bin/kontroll" -- from `which kontroll`
local LED      = "17"                      -- LED number from the LED index map
local COLOR    = "ff0000"                  -- no "#"
local RELIGHT  = 10                        -- seconds between re-lighting the key while the mic is on

local LIGHT = { "set-rgb", "--led", LED, "--color", COLOR }
-- Whole keyboard instead: local LIGHT = { "set-rgb-all", "--color", COLOR }

-- A global table, so Hammerspoon doesn't garbage-collect the devices and their watchers.
micLed = { devices = {}, lit = nil }

-- Runs Kontroll for the state `want`. Only one program can have the keyboard open at
-- a time, so if another Kontroll command has it (the focus timer, say), try again
-- shortly, unless the mic has changed state meanwhile.
local function kontroll(args, want, tries)
  tries = tries or 0
  hs.task.new(KONTROLL, function(code, _, err)
    if code == 0 or micLed.lit ~= want then return end
    if err:find("exclusive access", 1, true) and tries < 10 then
      micLed.retry = hs.timer.doAfter(0.2, function()
        if micLed.lit == want then kontroll(args, want, tries + 1) end
      end)
    else
      print("kontroll failed (" .. code .. "): " .. err)
      micLed.lit = nil -- state unknown, so the next check tries again
    end
  end, args):start()
end

local function update()
  local inUse = false
  for _, dev in ipairs(micLed.devices) do
    if dev:inUse() then inUse = true end
  end
  if inUse == micLed.lit then return end -- only call Kontroll when something changes
  micLed.lit = inUse
  if inUse then
    kontroll(LIGHT, true)
  else
    kontroll({ "restore-rgb-leds" }, false)
  end
end

local function watchInputs()
  for _, dev in ipairs(micLed.devices) do dev:watcherCallback(nil) end
  micLed.devices = hs.audiodevice.allInputDevices()
  for _, dev in ipairs(micLed.devices) do
    dev:watcherCallback(function(_, event)
      if event == "gone" then update() end -- "gone" means the in-use state changed
    end)
    dev:watcherStart()
  end
  update()
end

-- Look again when a microphone is plugged in or removed.
hs.audiodevice.watcher.setCallback(function(event)
  if event == "dev#" then watchInputs() end
end)
hs.audiodevice.watcher.start()

-- A slow check as a safety net, in case a change is missed.
micLed.timer = hs.timer.doEvery(2, update)

-- While the mic is on, light the key again now and then. If another recipe, such as
-- the focus timer, puts your normal lighting back, that turns the key off too.
micLed.relight = hs.timer.doEvery(RELIGHT, function()
  if micLed.lit then kontroll(LIGHT, true) end
end)

watchInputs()
