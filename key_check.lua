local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local SERVICE_ID = 38621
local SECRET = "__PLATOBOOST_SECRET__"
local USE_NONCE = true
local KEY_FILE = "JH_SavedKey.txt"

local env = getgenv and getgenv() or _G
local fWrite = writefile or env.writefile
local fRead = readfile or env.readfile
local fIsFile = isfile or env.isfile
local fDel = delfile or env.delfile
local fReq = request or http_request or syn_request or (http and http.request) or env.request
local fHwid = gethwid or env.gethwid or function()
	return tostring(Players.LocalPlayer.UserId)
end
local function readKey()
	if not (fIsFile and fRead) then return nil end
	local okE, exists = pcall(fIsFile, KEY_FILE)
	if not (okE and exists) then return nil end
	local okR, raw = pcall(fRead, KEY_FILE)
	if not (okR and type(raw) == "string") then return nil end
	local cleaned = string.match(raw, "^%s*(.-)%s*$")
	return (cleaned and cleaned ~= "") and cleaned or nil
end

local function saveKey(k)
	if fWrite and type(k) == "string" and k ~= "" then
		pcall(fWrite, KEY_FILE, k)
	end
end

local function clearKey()
	if fDel and fIsFile then
		pcall(function() if fIsFile(KEY_FILE) then fDel(KEY_FILE) end end)
	elseif fWrite then
		pcall(fWrite, KEY_FILE, "")
	end
end
local function makeNonce()
	local out = ""
	for _ = 1, 16 do
		out = out .. string.char(math.random(97, 122))
	end
	return out
end

local function verifySaved(key)
	if not (fReq and key and key ~= "") then return false end
	local host = "https://api.platoboost.com"
	local okC, resC = pcall(function()
		return fReq({ Url = host .. "/public/connectivity", Method = "GET" })
	end)
	if not okC or type(resC) ~= "table" or (resC.StatusCode ~= 200 and resC.StatusCode ~= 429) then
		host = "https://api.platoboost.net"
	end
	local nonce = makeNonce()
	local url = host .. "/public/whitelist/" .. tostring(SERVICE_ID)
		.. "?identifier=" .. tostring(fHwid())
		.. "&key=" .. key .. (USE_NONCE and ("&nonce=" .. nonce) or "")
	local okW, resW = pcall(function() return fReq({ Url = url, Method = "GET" }) end)
	if not okW or type(resW) ~= "table" or resW.StatusCode ~= 200 then return false end
	local okJ, data = pcall(function() return HttpService:JSONDecode(resW.Body) end)
	if not okJ or type(data) ~= "table" or data.success ~= true or type(data.data) ~= "table" then return false end
	return data.data.valid == true
end
local function run()
	local key = readKey()
	if not key then return false end
	if verifySaved(key) then return true end
	clearKey()
	return false
end

_G.JH_KeyStore = {
	file = KEY_FILE,
	read = readKey,
	save = saveKey,
	clear = clearKey,
	check = run
}

return run()
