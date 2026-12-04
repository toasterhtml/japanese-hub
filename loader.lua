local BASE = "https://raw.githubusercontent.com/toasterhtml/japanese-hub/main/"

repeat task.wait(1) until game:IsLoaded()

local ok = loadstring(game:HttpGet(BASE .. "key_check.lua", true))()
if not ok then
	ok = loadstring(game:HttpGet(BASE .. "key.lua", true))()
end

if ok then
	loadstring(game:HttpGet(BASE .. "ui_core.lua", true))()
	loadstring(game:HttpGet(BASE .. "combat_module.lua", true))()
	loadstring(game:HttpGet(BASE .. "visual_anim_module.lua", true))()
	if _G.JH and _G.JH.ready then _G.JH.ready() end
end
