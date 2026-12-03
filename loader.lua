local BASE = "https://raw.githubusercontent.com/toasterhtml/japanese-hub/main/"
if loadstring(game:HttpGet(BASE .. "key.lua"))() then
	loadstring(game:HttpGet(BASE .. "hub.lua"))()
end
