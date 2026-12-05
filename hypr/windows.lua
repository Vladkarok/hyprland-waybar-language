-- Personal window rules. Omarchy's defaults load first, these override them.

-- Keep a focused terminal (and the other apps Omarchy makes transparent) fully
-- opaque instead of o.transparent_window's 0.985; the pair is "<active> <inactive>".
o.window({ tag = "transparent-window" }, { opacity = "1 0.96" })

-- Chat apps all live on workspace 1 as one tabbed group: "set" opens each as a
-- group, and Hyprland's group.auto_group (on by default) merges the next one
-- into the focused group instead of tiling it beside.
local chat_apps = {
  [[^(discord|vesktop|webcord)$]],
  [[^(org\.telegram\.desktop|telegram-desktop|TelegramDesktop)$]],
  [[^(com\.rtosta\.zapzap)$]],
  [[^(Viber|viber)$]],
}

-- No "silent": auto_group only merges into the *focused* group, so each app has
-- to take focus as it maps or it starts a group of its own. autostart.lua staggers
-- the launches so they map in order and land in one group.
-- "tile" is load-bearing, not decoration: these apps map transient splash/login
-- windows under the same class, and a floating one joining the group drags the
-- whole group floating -- which is how they ended up as small floating windows.
for _, class in ipairs(chat_apps) do
  o.window(class, { workspace = "1", group = "set", float = false })
end

-- Discord's updater is a separate 320x370 window under the same class, and it
-- maps floating. Left alone it groups with the main window and drags the whole
-- group floating. Same shape of problem as Telegram's media viewer below.
o.window({
  class = [[^(discord|vesktop|webcord)$]],
  title = [[^(Discord Updater)$]],
}, {
  group = "override barred",
  float = true,
})

-- emote hides itself the moment it loses focus. With input.follow_mouse = 1,
-- merely sliding the pointer off the popup hands focus to the window
-- underneath and kills it mid-search, so pin focus for as long as it is open.
-- Esc and picking an emoji still close it.
o.window([[^(emote)$]], { stay_focused = true, center = true })

-- Wine's X11 window class. Up to GE-Proton11-12 every window without a
-- SteamAppId (our launcher sets none) was "steam_proton"; since 11-13 it is the
-- lowercased exe name (lastwar.exe, lastwarlauncher.exe, ...). Match both.
local lastwar_class = [[^(steam_proton|lastwar[a-z]*\.exe)$]]

-- Last War on workspace 5. Its auxiliary window has an empty title and belongs
-- with xclicker on workspace 15.
--
-- "float = false" is load-bearing: the game maps floating at a small size in the
-- top-left corner and otherwise has to be tiled by hand with SUPER + T. This is
-- the "tile on" rule that the windows.conf -> windows.lua migration dropped.
o.window({ title = [[^(Last War-Survival Game)$]] }, { workspace = "5 silent", float = false })
o.window({ class = lastwar_class, title = [[Last War]] }, { workspace = "5 silent", float = false })

-- "no_max_size" is load-bearing since Hyprland 0.57 (2026-10-29). Wine pins the
-- game window to a fixed size (WM_NORMAL_HINTS min == max), and dwindle floats
-- any window whose max size is smaller than its tile slot, after "float = false"
-- has already been applied. 0.56 compared the raw X11 pixels (2560x1552 at
-- scale 2), so the check never fired; 0.57 divides by the scale (1280x776), so
-- any launch with a smaller saved size no longer fits the 1280x776 slot.
o.window({ class = lastwar_class, title = [[^(Last War-Survival Game)$]] }, { no_max_size = true })

-- Ignore the game's own fullscreen requests. Wine asks for fullscreen whenever a
-- window covers the whole monitor, and the tiled game does exactly that while
-- the top bar is hidden -- or briefly gone during `omarchy restart shell`. The
-- game then stayed fullscreen over the bar after it came back, until SUPER + F.
-- SUPER + F still works. "maximize" is restated because this replaces Omarchy's
-- global suppress_event = "maximize" rule (see default/hypr/apps/battlenet.lua).
o.window({ class = lastwar_class, title = [[^(Last War-Survival Game)$]] }, { suppress_event = "fullscreen maximize" })

-- The vendor launcher (Rust/Iced) maps before the game and respawns while it
-- runs, so pin it to workspace 5 rather than letting it land on whatever
-- workspace happens to be focused. Deliberately left floating: tiling it would
-- split workspace 5 with the game.
o.window({ class = lastwar_class, title = [[^(Launcher - Iced)$]] }, { workspace = "5 silent", float = true })

-- Hyprland stops sending frame callbacks to windows on hidden workspaces, so a
-- Proton game blocks in vkQueuePresent and its loading stalls (and comes up
-- broken) unless workspace 5 stays on screen. Keep them ticking at
-- misc:render_unfocused_fps (15) while hidden.
o.window({ class = lastwar_class }, { render_unfocused = true })
o.window({ class = [[^(steam_app_.*)$]] }, { render_unfocused = true })

o.window({ class = [[^(xclicker)$]] }, { workspace = "15 silent" })

-- The empty-title auxiliary window (144x18) is Wine's system tray, owned by
-- explorer.exe, not by the game. Since GE-Proton11-13 its class is
-- "explorer.exe", so match that rather than lastwar_class. lastwar_class plus an
-- empty title also caught the game's own message boxes: Wine shows the file
-- dialog's "File does not exist" box with an empty caption, and sending it to
-- workspace 15 left the modal box out of sight and the game looking frozen.
o.window({ class = [[^(steam_proton|explorer\.exe)$]], title = [[^$]] }, { workspace = "15 silent" })

-- Telegram's image viewer is a separate window with the SAME class as the chat
-- window, so it inherits the group rule above and hijacks the group: fullscreen
-- a picture, close it, and the surviving member is stuck fullscreen. Float it
-- instead and bar it from grouping. Matched by title, so this stops working if
-- the Telegram UI language changes away from English.
o.window({
  class = [[^(org\.telegram\.desktop|telegram-desktop|TelegramDesktop)$]],
  title = [[^(Media viewer)$]],
}, {
  group = "override barred",
  float = true,
  -- Absolute pixels: percentage sizes are silently ignored here. 1440x900 is
  -- 90% of this display's 1600x1000 logical area, so it needs adjusting for a
  -- differently sized monitor.
  size = "1440 900",
  center = true,
})
