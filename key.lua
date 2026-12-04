local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local SERVICE, SECRET, USE_NONCE = 38621, "__PLATOBOOST_SECRET__", true
local statusLbl, statusDot = nil, nil
local function onMsg(m)
	if statusLbl then statusLbl.Text = tostring(m) end
	if statusDot then
		local low = string.lower(tostring(m))
		statusDot.BackgroundColor3 = (string.find(low, "fail", 1, true) or string.find(low, "invalid", 1, true) or string.find(low, "error", 1, true)) and Color3.fromRGB(248, 113, 113)
			or ((string.find(low, "rate", 1, true) or string.find(low, "slow", 1, true)) and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(74, 222, 128))
	end
end

repeat task.wait(1) until game:IsLoaded()
local busy, linkCache, linkTime = false, "", 0
local fClip = setclipboard or toclipboard
local fReq = request or http_request or syn_request or (http and http.request)
local fHwid = gethwid or function() return tostring(Players.LocalPlayer.UserId) end
local store = _G.JH_KeyStore or {}
local sha = store.hash or function(s) return tostring(s) end
local host = "https://api.platoboost.com"
if fReq then
	local okH, hR = pcall(function() return fReq({ Url = host .. "/public/connectivity", Method = "GET" }) end)
	if not okH or type(hR) ~= "table" or (hR.StatusCode ~= 200 and hR.StatusCode ~= 429) then host = "https://api.platoboost.net" end
end
local function getLink()
	if not fReq then onMsg("HTTP unavailable."); return false, "" end
	if linkTime + 600 < os.time() then
		local ok, r = pcall(function()
			return fReq({ Url = host .. "/public/start", Method = "POST", Headers = { ["Content-Type"] = "application/json" },
				Body = game:GetService("HttpService"):JSONEncode({ service = SERVICE, identifier = sha(tostring(fHwid())) }) })
		end)
		if ok and type(r) == "table" and r.StatusCode == 200 then
			local d = game:GetService("HttpService"):JSONDecode(r.Body)
			if d.success then linkCache = d.data.url; linkTime = os.time(); return true, linkCache end
			onMsg(d.message); return false, d.message
		end
		onMsg("Failed to get key link."); return false, ""
	end
	return true, linkCache
end

local function checkKey(key)
	if not fReq then onMsg("HTTP unavailable."); return false end
	if busy then onMsg("Request already running."); return false end
	busy = true
	local n = ""; for _ = 1, 16 do n = n .. string.char(math.random(97, 122)) end
	local url = host .. "/public/whitelist/" .. tostring(SERVICE) .. "?identifier=" .. sha(tostring(fHwid())) .. "&key=" .. key .. (USE_NONCE and ("&nonce=" .. n) or "")
	local ok, r = pcall(function() return fReq({ Url = url, Method = "GET" }) end)
	busy = false
	if ok and type(r) == "table" and r.StatusCode == 200 then
		local d = game:GetService("HttpService"):JSONDecode(r.Body)
		if d.success and d.data and d.data.valid then
			if not USE_NONCE or d.data.hash == sha("true-" .. n .. "-" .. SECRET) then return true end
			onMsg("failed to verify integrity."); return false
		end
		onMsg("key is invalid."); return false
	end
	onMsg("server returned invalid status."); return false
end
local function promptKey()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	if pg:FindFirstChild("JH_KeyUI") then pg.JH_KeyUI:Destroy() end
	local gui = Instance.new("ScreenGui"); gui.Name = "JH_KeyUI"; gui.ResetOnSpawn = false; gui.Parent = pg
	local card = Instance.new("Frame"); card.Size = UDim2.new(0, 380, 0, 224); card.Position = UDim2.new(0.5, -190, 0.5, -112); card.BackgroundColor3 = Color3.fromRGB(15, 17, 23); card.BorderSizePixel = 0; card.Parent = gui; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 13); Instance.new("UIStroke", card).Color = Color3.fromRGB(45, 52, 68)
	local hdr = Instance.new("Frame"); hdr.Size = UDim2.new(1, 0, 0, 44); hdr.BackgroundColor3 = Color3.fromRGB(22, 25, 34); hdr.BorderSizePixel = 0; hdr.Parent = card; Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 13)
	local tLbl = Instance.new("TextLabel"); tLbl.Size = UDim2.new(1, -24, 1, 0); tLbl.Position = UDim2.new(0, 14, 0, 0); tLbl.BackgroundTransparency = 1; tLbl.Text = "JAPANESE HUB  •  KEY"; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.TextColor3 = Color3.new(1,1,1); tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 13; tLbl.Parent = hdr
	local box = Instance.new("TextBox"); box.Size = UDim2.new(1, -28, 0, 38); box.Position = UDim2.new(0, 14, 0, 56); box.BackgroundColor3 = Color3.fromRGB(24, 28, 38); box.BorderSizePixel = 0; box.ClearTextOnFocus = false; box.PlaceholderText = "Paste key here..."; box.Text = ""; box.TextColor3 = Color3.new(1,1,1); box.Font = Enum.Font.GothamMedium; box.TextSize = 12; box.Parent = card; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
	local stBar = Instance.new("Frame"); stBar.Size = UDim2.new(1, -28, 0, 36); stBar.Position = UDim2.new(0, 14, 0, 104); stBar.BackgroundColor3 = Color3.fromRGB(20, 23, 31); stBar.BorderSizePixel = 0; stBar.Parent = card; Instance.new("UICorner", stBar).CornerRadius = UDim.new(0, 8)
	statusDot = Instance.new("Frame"); statusDot.Size = UDim2.new(0, 8, 0, 8); statusDot.Position = UDim2.new(0, 10, 0.5, -4); statusDot.BackgroundColor3 = Color3.fromRGB(148, 163, 184); statusDot.BorderSizePixel = 0; statusDot.Parent = stBar; Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)
	statusLbl = Instance.new("TextLabel"); statusLbl.Size = UDim2.new(1, -26, 1, 0); statusLbl.Position = UDim2.new(0, 24, 0, 0); statusLbl.BackgroundTransparency = 1; statusLbl.Text = "Get link, finish step, then verify."; statusLbl.TextXAlignment = Enum.TextXAlignment.Left; statusLbl.TextColor3 = Color3.fromRGB(203, 213, 225); statusLbl.Font = Enum.Font.Gotham; statusLbl.TextSize = 11; statusLbl.Parent = stBar
	local cBtn = Instance.new("TextButton"); cBtn.Size = UDim2.new(0.46, -8, 0, 36); cBtn.Position = UDim2.new(0, 14, 1, -48); cBtn.BackgroundColor3 = Color3.fromRGB(34, 39, 52); cBtn.BorderSizePixel = 0; cBtn.Text = "Copy Link"; cBtn.TextColor3 = Color3.new(1,1,1); cBtn.Font = Enum.Font.GothamBold; cBtn.TextSize = 12; cBtn.Parent = card; Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 8)
	local vBtn = Instance.new("TextButton"); vBtn.Size = UDim2.new(0.54, -8, 0, 36); vBtn.Position = UDim2.new(0.46, 2, 1, -48); vBtn.BackgroundColor3 = Color3.fromRGB(225, 29, 72); vBtn.BorderSizePixel = 0; vBtn.Text = "Verify & Launch"; vBtn.TextColor3 = Color3.new(1,1,1); vBtn.Font = Enum.Font.GothamBold; vBtn.TextSize = 12; vBtn.Parent = card; Instance.new("UICorner", vBtn).CornerRadius = UDim.new(0, 8)
	cBtn.MouseButton1Click:Connect(function() onMsg("Fetching link..."); local ok, lnk = getLink(); if ok then if fClip then pcall(fClip, lnk) end; onMsg(fClip and "Link copied!" or tostring(lnk)) end end)
	local done = false
	vBtn.MouseButton1Click:Connect(function()
		local k = string.match(box.Text, "^%s*(.-)%s*$"); if k == "" then onMsg("Enter key first."); return end
		onMsg("Checking key..."); if checkKey(k) then if store.save then store.save(k) end; onMsg("Verified!"); task.wait(0.2); gui:Destroy(); done = true end
	end)
	repeat task.wait(0.1) until done; return true
end
return promptKey()
