local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local SERVICE_ID = 38621
local SECRET = "__PLATOBOOST_SECRET__"
local USE_NONCE = true
local KEY_FILE = "JH_SavedKey.txt"

local fWriteFile = writefile
local fReadFile = readfile
local fIsFile = isfile
local fDelFile = delfile
local fRequest = request or http_request or syn_request or (http and http.request)
local fGetHwid = gethwid or function() return tostring(Players.LocalPlayer.UserId) end

-------------------------------------------------------------------------------
--! SHA-256 library
local a=2^32;local b=a-1;local function c(d,e)local f,g=0,1;while d~=0 or e~=0 do local h,i=d%2,e%2;local j=(h+i)%2;f=f+j*g;d=math.floor(d/2)e=math.floor(e/2)g=g*2 end;return f%a end;local function k(d,e,l,...)local m;if e then d=d%a;e=e%a;m=c(d,e)if l then m=k(m,l,...)end;return m elseif d then return d%a else return 0 end end;local function n(d,e,l,...)local m;if e then d=d%a;e=e%a;m=(d+e-c(d,e))/2;if l then m=n(m,l,...)end;return m elseif d then return d%a else return b end end;local function o(p)return b-p end;local function q(d,r)if r<0 then return lshift(d,-r)end;return math.floor(d%2^32/2^r)end;local function s(p,r)if r>31 or r<-31 then return 0 end;return q(p%a,r)end;local function lshift(d,r)if r<0 then return s(d,-r)end;return d*2^r%2^32 end;local function t(p,r)p=p%a;r=r%32;local u=n(p,2^r-1)return s(p,r)+lshift(u,32-r)end;local v={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}local function w(x)return string.gsub(x,".",function(l)return string.format("%02x",string.byte(l))end)end;local function y(z,A)local x=""for B=1,A do local C=z%256;x=string.char(C)..x;z=(z-C)/256 end;return x end;local function D(x,B)local A=0;for B=B,B+3 do A=A*256+string.byte(x,B)end;return A end;local function E(F,G)local H=64-(G+9)%64;G=y(8*G,8)F=F.."\128"..string.rep("\0",H)..G;assert(#F%64==0)return F end;local function I(J)J[1]=0x6a09e667;J[2]=0xbb67ae85;J[3]=0x3c6ef372;J[4]=0xa54ff53a;J[5]=0x510e527f;J[6]=0x9b05688c;J[7]=0x1f83d9ab;J[8]=0x5be0cd19;return J end;local function K(F,B,J)local L={}for M=1,16 do L[M]=D(F,B+(M-1)*4)end;for M=17,64 do local N=L[M-15]local O=k(t(N,7),t(N,18),s(N,3))N=L[M-2]L[M]=(L[M-16]+O+L[M-7]+k(t(N,17),t(N,19),s(N,10)))%a end;local d,e,l,P,Q,R,S,T=J[1],J[2],J[3],J[4],J[5],J[6],J[7],J[8]for B=1,64 do local O=k(t(d,2),t(d,13),t(d,22))local U=k(n(d,e),n(d,l),n(e,l))local V=(O+U)%a;local W=k(t(Q,6),t(Q,11),t(Q,25))local X=k(n(Q,R),n(o(Q),S))local Y=(T+W+X+v[B]+L[B])%a;T=S;S=R;R=Q;Q=(P+Y)%a;P=l;l=e;e=d;d=(Y+V)%a end;J[1]=(J[1]+d)%a;J[2]=(J[2]+e)%a;J[3]=(J[3]+l)%a;J[4]=(J[4]+P)%a;J[5]=(J[5]+Q)%a;J[6]=(J[6]+R)%a;J[7]=(J[7]+S)%a;J[8]=(J[8]+T)%a end;local function lDigest(F)F=E(F,#F)local J=I({})for B=1,#F,64 do K(F,B,J)end;return w(y(J[1],4)..y(J[2],4)..y(J[3],4)..y(J[4],4)..y(J[5],4)..y(J[6],4)..y(J[7],4)..y(J[8],4))end;
-------------------------------------------------------------------------------

local function readSavedKey()
	if fIsFile and fReadFile then
		local okEx, ex = pcall(fIsFile, KEY_FILE)
		if okEx and ex then
			local okRd, txt = pcall(fReadFile, KEY_FILE)
			if okRd and type(txt) == "string" then
				local k = string.match(txt, "^%s*(.-)%s*$")
				if k ~= "" then return k end
			end
		end
	end
	return nil
end

local function writeSavedKey(k)
	if fWriteFile and type(k) == "string" and k ~= "" then
		pcall(fWriteFile, KEY_FILE, k)
	end
end

local function deleteSavedKey()
	if fDelFile and fIsFile then
		pcall(function()
			if fIsFile(KEY_FILE) then fDelFile(KEY_FILE) end
		end)
	elseif fWriteFile then
		pcall(fWriteFile, KEY_FILE, "")
	end
end

local function genNonce()
	local s = ""
	for _ = 1, 16 do
		s = s .. string.char(math.floor(math.random() * 26) + 97)
	end
	return s
end

local function checkKeyRemote(key)
	if not fRequest or not key or key == "" then return false end
	local host = "https://api.platoboost.com"
	local okH, hRes = pcall(function()
		return fRequest({ Url = host .. "/public/connectivity", Method = "GET" })
	end)
	if not okH or type(hRes) ~= "table" or (hRes.StatusCode ~= 200 and hRes.StatusCode ~= 429) then
		host = "https://api.platoboost.net"
	end

	local nonce = genNonce()
	local url = host .. "/public/whitelist/" .. tostring(SERVICE_ID)
		.. "?identifier=" .. lDigest(tostring(fGetHwid()))
		.. "&key=" .. key
		.. (USE_NONCE and ("&nonce=" .. nonce) or "")

	local okR, res = pcall(function()
		return fRequest({ Url = url, Method = "GET" })
	end)
	if not okR or type(res) ~= "table" or res.StatusCode ~= 200 then
		return false
	end

	local okD, decoded = pcall(function()
		return HttpService:JSONDecode(res.Body)
	end)
	if not okD or type(decoded) ~= "table" or decoded.success ~= true or not decoded.data or decoded.data.valid ~= true then
		return false
	end

	if USE_NONCE then
		return decoded.data.hash == lDigest("true-" .. nonce .. "-" .. SECRET)
	end
	return true
end

local function runCheck()
	local saved = readSavedKey()
	if not saved then return false end
	if checkKeyRemote(saved) then
		return true
	end
	deleteSavedKey()
	return false
end

_G.JH_KeyStore = {
	file = KEY_FILE,
	read = readSavedKey,
	save = writeSavedKey,
	clear = deleteSavedKey,
	check = runCheck
}

return runCheck()
