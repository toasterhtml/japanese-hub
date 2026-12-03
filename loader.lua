local BASE = "https://raw.githubusercontent.com/toasterhtml/japanese-hub/main/"

if loadstring(game:HttpGet(BASE .. "key.lua"))() then
	loadstring(game:HttpGet(BASE .. "ui_core.lua"))()
	loadstring(game:HttpGet(BASE .. "combat_module.lua"))()
	loadstring(game:HttpGet(BASE .. "visual_anim_module.lua"))()
	if _G.JH and _G.JH.ready then
		_G.JH.ready()
	end
end
