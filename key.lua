-------------------------------------------------------------------------------
--! cryptography library
local a=2^32;local b=a-1;local function c(d,e)local f,g=0,1;while d~=0 or e~=0 do local h,i=d%2,e%2;local j=(h+i)%2;f=f+j*g;d=math.floor(d/2)e=math.floor(e/2)g=g*2 end;return f%a end;local function k(d,e,l,...)local m;if e then d=d%a;e=e%a;m=c(d,e)if l then m=k(m,l,...)end;return m elseif d then return d%a else return 0 end end;local function n(d,e,l,...)local m;if e then d=d%a;e=e%a;m=(d+e-c(d,e))/2;if l then m=n(m,l,...)end;return m elseif d then return d%a else return b end end;local function o(p)return b-p end;local function q(d,r)if r<0 then return lshift(d,-r)end;return math.floor(d%2^32/2^r)end;local function s(p,r)if r>31 or r<-31 then return 0 end;return q(p%a,r)end;local function lshift(d,r)if r<0 then return s(d,-r)end;return d*2^r%2^32 end;local function t(p,r)p=p%a;r=r%32;local u=n(p,2^r-1)return s(p,r)+lshift(u,32-r)end;local v={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}local function w(x)return string.gsub(x,".",function(l)return string.format("%02x",string.byte(l))end)end;local function y(z,A)local x=""for B=1,A do local C=z%256;x=string.char(C)..x;z=(z-C)/256 end;return x end;local function D(x,B)local A=0;for B=B,B+3 do A=A*256+string.byte(x,B)end;return A end;local function E(F,G)local H=64-(G+9)%64;G=y(8*G,8)F=F.."\128"..string.rep("\0",H)..G;assert(#F%64==0)return F end;local function I(J)J[1]=0x6a09e667;J[2]=0xbb67ae85;J[3]=0x3c6ef372;J[4]=0xa54ff53a;J[5]=0x510e527f;J[6]=0x9b05688c;J[7]=0x1f83d9ab;J[8]=0x5be0cd19;return J end;local function K(F,B,J)local L={}for M=1,16 do L[M]=D(F,B+(M-1)*4)end;for M=17,64 do local N=L[M-15]local O=k(t(N,7),t(N,18),s(N,3))N=L[M-2]L[M]=(L[M-16]+O+L[M-7]+k(t(N,17),t(N,19),s(N,10)))%a end;local d,e,l,P,Q,R,S,T=J[1],J[2],J[3],J[4],J[5],J[6],J[7],J[8]for B=1,64 do local O=k(t(d,2),t(d,13),t(d,22))local U=k(n(d,e),n(d,l),n(e,l))local V=(O+U)%a;local W=k(t(Q,6),t(Q,11),t(Q,25))local X=k(n(Q,R),n(o(Q),S))local Y=(T+W+X+v[B]+L[B])%a;T=S;S=R;R=Q;Q=(P+Y)%a;P=l;l=e;e=d;d=(Y+V)%a end;J[1]=(J[1]+d)%a;J[2]=(J[2]+e)%a;J[3]=(J[3]+l)%a;J[4]=(J[4]+P)%a;J[5]=(J[5]+Q)%a;J[6]=(J[6]+R)%a;J[7]=(J[7]+S)%a;J[8]=(J[8]+T)%a end;local lDigest=function(F)F=E(F,#F)local J=I({})for B=1,#F,64 do K(F,B,J)end;return w(y(J[1],4)..y(J[2],4)..y(J[3],4)..y(J[4],4)..y(J[5],4)..y(J[6],4)..y(J[7],4)..y(J[8],4))end;
-------------------------------------------------------------------------------

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local service = 38621
local secret = "__PLATOBOOST_SECRET__"
local useNonce = true

local statusLabelRef = nil
local statusDotRef = nil
local setStatus = function(m, mode)
	if statusLabelRef then statusLabelRef.Text = tostring(m) end
	if statusDotRef then
		statusDotRef.BackgroundColor3 = mode == "ok" and Color3.fromRGB(74, 222, 128)
			or mode == "err" and Color3.fromRGB(248, 113, 113)
			or mode == "warn" and Color3.fromRGB(250, 204, 21)
			or Color3.fromRGB(148, 163, 184)
	end
end

repeat task.wait(1) until game:IsLoaded()
local requestSending = false
local fSetClipboard = setclipboard or toclipboard
local fRequest = request or http_request or syn_request or (http and http.request)
local fGetHwid = gethwid or function() return tostring(Players.LocalPlayer.UserId) end
local cachedLink, cachedTime = "", 0
local host = "https://api.platoboost.com"

if fRequest then
	local okHost, hostResponse = pcall(function() return fRequest({ Url = host .. "/public/connectivity", Method = "GET" }) end)
	if not okHost or type(hostResponse) ~= "table" or (hostResponse.StatusCode ~= 200 and hostResponse.StatusCode ~= 429) then
		host = "https://api.platoboost.net"
	end
end

local function cacheLink()
	if not fRequest then setStatus("HTTP request unavailable.", "err"); return false, "HTTP unavailable" end
	if cachedTime + 600 < os.time() then
		local okReq, res = pcall(function()
			return fRequest({
				Url = host .. "/public/start",
				Method = "POST",
				Body = HttpService:JSONEncode({ service = service, identifier = lDigest(fGetHwid()) }),
				Headers = { ["Content-Type"] = "application/json" }
			})
		end)
		if okReq and type(res) == "table" and res.StatusCode == 200 then
			local d = HttpService:JSONDecode(res.Body)
			if d.success then cachedLink = d.data.url; cachedTime = os.time(); return true, cachedLink end
			setStatus(d.message, "err"); return false, d.message
		end
		setStatus("Failed to cache link.", "err"); return false, "Failed to cache link."
	end
	return true, cachedLink
end

local function genNonce()
	local s = ""
	for _ = 1, 16 do s = s .. string.char(math.floor(math.random() * 26) + 97) end
	return s
end

local function redeemKey(key)
	local nonce = genNonce()
	local okReq, res = pcall(function()
		return fRequest({
			Url = host .. "/public/redeem/" .. tostring(service),
			Method = "POST",
			Body = HttpService:JSONEncode({ identifier = lDigest(fGetHwid()), key = key, nonce = useNonce and nonce or nil }),
			Headers = { ["Content-Type"] = "application/json" }
		})
	end)
	if okReq and type(res) == "table" and res.StatusCode == 200 then
		local d = HttpService:JSONDecode(res.Body)
		if d.success and d.data and d.data.valid then
			if not useNonce or d.data.hash == lDigest("true-" .. nonce .. "-" .. secret) then return true end
			setStatus("failed to verify integrity.", "err"); return false
		end
		setStatus((d and d.message) or "key is invalid.", "err"); return false
	end
	setStatus("server returned an invalid status code", "err"); return false
end

local function verifyKey(key)
	if not fRequest then setStatus("HTTP request unavailable.", "err"); return false end
	if requestSending then setStatus("slow down, request in progress.", "warn"); return false end
	requestSending = true
	local nonce = genNonce()
	local url = host .. "/public/whitelist/" .. tostring(service) .. "?identifier=" .. lDigest(fGetHwid()) .. "&key=" .. key .. (useNonce and ("&nonce=" .. nonce) or "")
	local okReq, res = pcall(function() return fRequest({ Url = url, Method = "GET" }) end)
	requestSending = false
	if okReq and type(res) == "table" and res.StatusCode == 200 then
		local d = HttpService:JSONDecode(res.Body)
		if d.success and d.data and d.data.valid then
			if not useNonce or d.data.hash == lDigest("true-" .. nonce .. "-" .. secret) then return true end
			setStatus("failed to verify integrity.", "err"); return false
		end
		if string.sub(key, 1, 4) == "KEY_" then return redeemKey(key) end
		setStatus("key is invalid.", "err"); return false
	end
	setStatus("server returned an invalid status code", "err"); return false
end

local function makeDraggable(dragBar, target)
	local dragging, dragStart, startPos = false, nil, nil
	dragBar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = inp.Position; startPos = target.Position
			inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function promptKey()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	if pg:FindFirstChild("JH_KeyUI") then pg.JH_KeyUI:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "JH_KeyUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = pg

	local card = Instance.new("Frame")
	card.Size = UDim2.new(0, 390, 0, 236)
	card.Position = UDim2.new(0.5, -195, 0.5, -118)
	card.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
	card.BorderSizePixel = 0
	card.Parent = gui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
	Instance.new("UIStroke", card).Color = Color3.fromRGB(45, 52, 68)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	header.BorderSizePixel = 0
	header.Parent = card
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
	makeDraggable(header, card)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 4, 0, 22)
	accent.Position = UDim2.new(0, 14, 0.5, -11)
	accent.BackgroundColor3 = Color3.fromRGB(244, 63, 94)
	accent.BorderSizePixel = 0
	accent.Parent = header
	Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -95, 0, 20)
	title.Position = UDim2.new(0, 26, 0, 7)
	title.BackgroundTransparency = 1
	title.Text = "JAPANESE HUB"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(248, 250, 252)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.Parent = header

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -95, 0, 16)
	sub.Position = UDim2.new(0, 26, 0, 25)
	sub.BackgroundTransparency = 1
	sub.Text = "Platoboost Key Gate • Service #38621"
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(148, 163, 184)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 10
	sub.Parent = header

	local badge = Instance.new("Frame")
	badge.Size = UDim2.new(0, 62, 0, 22)
	badge.Position = UDim2.new(1, -74, 0.5, -11)
	badge.BackgroundColor3 = Color3.fromRGB(36, 41, 54)
	badge.BorderSizePixel = 0
	badge.Parent = header
	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

	local badgeTxt = Instance.new("TextLabel")
	badgeTxt.Size = UDim2.new(1, 0, 1, 0)
	badgeTxt.BackgroundTransparency = 1
	badgeTxt.Text = "MM2"
	badgeTxt.TextColor3 = Color3.fromRGB(251, 113, 133)
	badgeTxt.Font = Enum.Font.GothamBold
	badgeTxt.TextSize = 10
	badgeTxt.Parent = badge

	local boxWrap = Instance.new("Frame")
	boxWrap.Size = UDim2.new(1, -32, 0, 40)
	boxWrap.Position = UDim2.new(0, 16, 0, 62)
	boxWrap.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	boxWrap.BorderSizePixel = 0
	boxWrap.Parent = card
	Instance.new("UICorner", boxWrap).CornerRadius = UDim.new(0, 9)

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(51, 65, 85)
	boxStroke.Thickness = 1
	boxStroke.Parent = boxWrap

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -20, 1, 0)
	box.Position = UDim2.new(0, 10, 0, 0)
	box.BackgroundTransparency = 1
	box.ClearTextOnFocus = false
	box.PlaceholderText = "Paste your Platoboost key here..."
	box.PlaceholderColor3 = Color3.fromRGB(100, 116, 139)
	box.Text = ""
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextColor3 = Color3.fromRGB(248, 250, 252)
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 12
	box.Parent = boxWrap

	box.Focused:Connect(function()
		TweenService:Create(boxStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(244, 63, 94) }):Play()
	end)
	box.FocusLost:Connect(function()
		TweenService:Create(boxStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(51, 65, 85) }):Play()
	end)

	local statusCard = Instance.new("Frame")
	statusCard.Size = UDim2.new(1, -32, 0, 40)
	statusCard.Position = UDim2.new(0, 16, 0, 112)
	statusCard.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
	statusCard.BorderSizePixel = 0
	statusCard.Parent = card
	Instance.new("UICorner", statusCard).CornerRadius = UDim.new(0, 9)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 8, 0, 8)
	dot.Position = UDim2.new(0, 12, 0.5, -4)
	dot.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
	dot.BorderSizePixel = 0
	dot.Parent = statusCard
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	statusDotRef = dot

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -32, 1, -6)
	lbl.Position = UDim2.new(0, 26, 0, 3)
	lbl.BackgroundTransparency = 1
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = "Get key link, complete checkpoint, then verify."
	lbl.TextColor3 = Color3.fromRGB(203, 213, 225)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.Parent = statusCard
	statusLabelRef = lbl

	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(0.47, -10, 0, 38)
	copyBtn.Position = UDim2.new(0, 16, 1, -52)
	copyBtn.BackgroundColor3 = Color3.fromRGB(34, 39, 52)
	copyBtn.BorderSizePixel = 0
	copyBtn.Text = "Copy Key Link"
	copyBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
	copyBtn.Font = Enum.Font.GothamBold
	copyBtn.TextSize = 12
	copyBtn.Parent = card
	Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 9)

	local checkBtn = Instance.new("TextButton")
	checkBtn.Size = UDim2.new(0.53, -10, 0, 38)
	checkBtn.Position = UDim2.new(0.47, -2, 1, -52)
	checkBtn.BackgroundColor3 = Color3.fromRGB(225, 29, 72)
	checkBtn.BorderSizePixel = 0
	checkBtn.Text = "Verify & Launch"
	checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	checkBtn.Font = Enum.Font.GothamBold
	checkBtn.TextSize = 12
	checkBtn.Parent = card
	Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 9)

	copyBtn.MouseButton1Click:Connect(function()
		setStatus("Generating key link...", "warn")
		local ok, link = cacheLink()
		if ok then
			if fSetClipboard then pcall(fSetClipboard, link) end
			setStatus(fSetClipboard and "Link copied to clipboard!" or tostring(link), "ok")
		end
	end)

	local done = false
	checkBtn.MouseButton1Click:Connect(function()
		local k = string.match(box.Text, "^%s*(.-)%s*$")
		if k == "" then setStatus("Enter a key first.", "warn"); return end
		setStatus("Verifying key...", "warn")
		if verifyKey(k) then
			setStatus("Key verified! Loading hub...", "ok")
			task.wait(0.25)
			gui:Destroy()
			done = true
		end
	end)

	repeat task.wait(0.1) until done
	return true
end

return promptKey()
