-------------------------------------------------------------------------------
--! cryptography library
local a=2^32;local b=a-1;local function c(d,e)local f,g=0,1;while d~=0 or e~=0 do local h,i=d%2,e%2;local j=(h+i)%2;f=f+j*g;d=math.floor(d/2)e=math.floor(e/2)g=g*2 end;return f%a end;local function k(d,e,l,...)local m;if e then d=d%a;e=e%a;m=c(d,e)if l then m=k(m,l,...)end;return m elseif d then return d%a else return 0 end end;local function n(d,e,l,...)local m;if e then d=d%a;e=e%a;m=(d+e-c(d,e))/2;if l then m=n(m,l,...)end;return m elseif d then return d%a else return b end end;local function o(p)return b-p end;local function q(d,r)if r<0 then return lshift(d,-r)end;return math.floor(d%2^32/2^r)end;local function s(p,r)if r>31 or r<-31 then return 0 end;return q(p%a,r)end;local function lshift(d,r)if r<0 then return s(d,-r)end;return d*2^r%2^32 end;local function t(p,r)p=p%a;r=r%32;local u=n(p,2^r-1)return s(p,r)+lshift(u,32-r)end;local v={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}local function w(x)return string.gsub(x,".",function(l)return string.format("%02x",string.byte(l))end)end;local function y(z,A)local x=""for B=1,A do local C=z%256;x=string.char(C)..x;z=(z-C)/256 end;return x end;local function D(x,B)local A=0;for B=B,B+3 do A=A*256+string.byte(x,B)end;return A end;local function E(F,G)local H=64-(G+9)%64;G=y(8*G,8)F=F.."\128"..string.rep("\0",H)..G;assert(#F%64==0)return F end;local function I(J)J[1]=0x6a09e667;J[2]=0xbb67ae85;J[3]=0x3c6ef372;J[4]=0xa54ff53a;J[5]=0x510e527f;J[6]=0x9b05688c;J[7]=0x1f83d9ab;J[8]=0x5be0cd19;return J end;local function K(F,B,J)local L={}for M=1,16 do L[M]=D(F,B+(M-1)*4)end;for M=17,64 do local N=L[M-15]local O=k(t(N,7),t(N,18),s(N,3))N=L[M-2]L[M]=(L[M-16]+O+L[M-7]+k(t(N,17),t(N,19),s(N,10)))%a end;local d,e,l,P,Q,R,S,T=J[1],J[2],J[3],J[4],J[5],J[6],J[7],J[8]for B=1,64 do local O=k(t(d,2),t(d,13),t(d,22))local U=k(n(d,e),n(d,l),n(e,l))local V=(O+U)%a;local W=k(t(Q,6),t(Q,11),t(Q,25))local X=k(n(Q,R),n(o(Q),S))local Y=(T+W+X+v[B]+L[B])%a;T=S;S=R;R=Q;Q=(P+Y)%a;P=l;l=e;e=d;d=(Y+V)%a end;J[1]=(J[1]+d)%a;J[2]=(J[2]+e)%a;J[3]=(J[3]+l)%a;J[4]=(J[4]+P)%a;J[5]=(J[5]+Q)%a;J[6]=(J[6]+R)%a;J[7]=(J[7]+S)%a;J[8]=(J[8]+T)%a end;local lDigest=function(F)F=E(F,#F)local J=I({})for B=1,#F,64 do K(F,B,J)end;return w(y(J[1],4)..y(J[2],4)..y(J[3],4)..y(J[4],4)..y(J[5],4)..y(J[6],4)..y(J[7],4)..y(J[8],4))end;
-------------------------------------------------------------------------------

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local service = 38621
local secret = "__PLATOBOOST_SECRET__"
local useNonce = true
local statusLabelRef = nil
local onMessage = function(m) if statusLabelRef then statusLabelRef.Text = tostring(m) end end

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
	if not fRequest then onMessage("HTTP unavailable"); return false, "HTTP unavailable" end
	if cachedTime + 600 < os.time() then
		local okReq, res = pcall(function()
			return fRequest({ Url = host .. "/public/start", Method = "POST", Body = HttpService:JSONEncode({ service = service, identifier = lDigest(fGetHwid()) }), Headers = { ["Content-Type"] = "application/json" } })
		end)
		if okReq and type(res) == "table" and res.StatusCode == 200 then
			local d = HttpService:JSONDecode(res.Body)
			if d.success then cachedLink = d.data.url; cachedTime = os.time(); return true, cachedLink end
			onMessage(d.message); return false, d.message
		end
		onMessage("Failed to cache link."); return false, "Failed to cache link."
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
		return fRequest({ Url = host .. "/public/redeem/" .. tostring(service), Method = "POST", Body = HttpService:JSONEncode({ identifier = lDigest(fGetHwid()), key = key, nonce = useNonce and nonce or nil }), Headers = { ["Content-Type"] = "application/json" } })
	end)
	if okReq and type(res) == "table" and res.StatusCode == 200 then
		local d = HttpService:JSONDecode(res.Body)
		if d.success and d.data and d.data.valid then
			if not useNonce or d.data.hash == lDigest("true-" .. nonce .. "-" .. secret) then return true end
			onMessage("failed to verify integrity."); return false
		end
		onMessage((d and d.message) or "key is invalid."); return false
	end
	onMessage("server returned an invalid status code"); return false
end

local function verifyKey(key)
	if not fRequest then onMessage("HTTP unavailable"); return false end
	if requestSending then onMessage("slow down."); return false end
	requestSending = true
	local nonce = genNonce()
	local url = host .. "/public/whitelist/" .. tostring(service) .. "?identifier=" .. lDigest(fGetHwid()) .. "&key=" .. key .. (useNonce and ("&nonce=" .. nonce) or "")
	local okReq, res = pcall(function() return fRequest({ Url = url, Method = "GET" }) end)
	requestSending = false
	if okReq and type(res) == "table" and res.StatusCode == 200 then
		local d = HttpService:JSONDecode(res.Body)
		if d.success and d.data and d.data.valid then
			if not useNonce or d.data.hash == lDigest("true-" .. nonce .. "-" .. secret) then return true end
			onMessage("failed to verify integrity."); return false
		end
		if string.sub(key, 1, 4) == "KEY_" then return redeemKey(key) end
		onMessage("key is invalid."); return false
	end
	onMessage("server returned an invalid status code"); return false
end

local function promptKey()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	if pg:FindFirstChild("JAPANESE_HUB_KeyUI") then pg.JAPANESE_HUB_KeyUI:Destroy() end
	local gui = Instance.new("ScreenGui"); gui.Name = "JAPANESE_HUB_KeyUI"; gui.ResetOnSpawn = false; gui.Parent = pg
	local frame = Instance.new("Frame"); frame.Size = UDim2.new(0, 360, 0, 200); frame.Position = UDim2.new(0.5, -180, 0.5, -100); frame.BackgroundColor3 = Color3.fromRGB(22, 24, 30); frame.Parent = gui; Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
	local title = Instance.new("TextLabel"); title.Size = UDim2.new(1, -20, 0, 26); title.Position = UDim2.new(0, 10, 0, 8); title.BackgroundTransparency = 1; title.Text = "JAPANESE HUB | KEY SYSTEM"; title.TextColor3 = Color3.new(1,1,1); title.Font = Enum.Font.GothamBold; title.TextSize = 13; title.Parent = frame
	local box = Instance.new("TextBox"); box.Size = UDim2.new(1, -24, 0, 32); box.Position = UDim2.new(0, 12, 0, 42); box.BackgroundColor3 = Color3.fromRGB(36, 40, 50); box.TextColor3 = Color3.new(1,1,1); box.PlaceholderText = "Вставь ключ..."; box.Text = ""; box.Font = Enum.Font.Gotham; box.TextSize = 12; box.Parent = frame; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -24, 0, 34); lbl.Position = UDim2.new(0, 12, 0, 80); lbl.BackgroundTransparency = 1; lbl.TextWrapped = true; lbl.Text = "Скопируй ссылку, пройди ключ и проверь"; lbl.TextColor3 = Color3.fromRGB(190, 200, 220); lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11; lbl.Parent = frame; statusLabelRef = lbl
	local copyBtn = Instance.new("TextButton"); copyBtn.Size = UDim2.new(0.5, -15, 0, 32); copyBtn.Position = UDim2.new(0, 12, 1, -42); copyBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 74); copyBtn.TextColor3 = Color3.new(1,1,1); copyBtn.Font = Enum.Font.GothamBold; copyBtn.TextSize = 11; copyBtn.Text = "Скопировать ссылку"; copyBtn.Parent = frame; Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)
	local checkBtn = Instance.new("TextButton"); checkBtn.Size = UDim2.new(0.5, -15, 0, 32); checkBtn.Position = UDim2.new(0.5, 3, 1, -42); checkBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 85); checkBtn.TextColor3 = Color3.new(1,1,1); checkBtn.Font = Enum.Font.GothamBold; checkBtn.TextSize = 11; checkBtn.Text = "Проверить ключ"; checkBtn.Parent = frame; Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 6)
	copyBtn.MouseButton1Click:Connect(function()
		local ok, link = cacheLink()
		if ok and fSetClipboard then pcall(fSetClipboard, link); lbl.Text = "Ссылка скопирована!" elseif not ok then lbl.Text = tostring(link) end
	end)
	local done = false
	checkBtn.MouseButton1Click:Connect(function()
		local k = string.match(box.Text, "^%s*(.-)%s*$")
		if k == "" then lbl.Text = "Введи ключ"; return end
		if verifyKey(k) then lbl.Text = "Успешно!"; task.wait(0.2); gui:Destroy(); done = true end
	end)
	repeat task.wait(0.1) until done
	return true
end

return promptKey()
