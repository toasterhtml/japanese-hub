local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local AvatarEditorService = game:GetService("AvatarEditorService")

local UI = _G.JH; if not UI then return end
local LP = Players.LocalPlayer
local CFG = { Esp = true, Bright = false, Spd = false, WalkSpd = 26, Jump = false, JumpPow = 68, Noclip = false }
local ST = { HL = {}, Track = nil }
local PACKS = {
	Ninja = { idle1 = "rbxassetid://656117400", idle2 = "rbxassetid://656118341", walk = "rbxassetid://656121766", run = "rbxassetid://656118852", jump = "rbxassetid://656117878", fall = "rbxassetid://656115606", climb = "rbxassetid://656114359" },
	Floating = { idle1 = "rbxassetid://616006778", idle2 = "rbxassetid://616008087", walk = "rbxassetid://616013216", run = "rbxassetid://616010382", jump = "rbxassetid://616008936", fall = "rbxassetid://616005863", climb = "rbxassetid://616003713" },
	Action = { idle1 = "rbxassetid://616136790", idle2 = "rbxassetid://616138447", walk = "rbxassetid://616146177", run = "rbxassetid://616140816", jump = "rbxassetid://616139451", fall = "rbxassetid://616134815", climb = "rbxassetid://616133594" }
}
local COLORS = { Murderer = Color3.fromRGB(244, 63, 94), Sheriff = Color3.fromRGB(56, 189, 248), Innocent = Color3.fromRGB(74, 222, 128) }

local function roleOf(p)
	for _, c in ipairs({ p:FindFirstChild("Backpack"), p.Character }) do
		if c then for _, it in ipairs(c:GetChildren()) do if it:IsA("Tool") then local n = string.lower(it.Name); if string.find(n, "knife", 1, true) or string.find(n, "murder", 1, true) then return "Murderer" end; if string.find(n, "gun", 1, true) or string.find(n, "revolver", 1, true) or string.find(n, "sheriff", 1, true) then return "Sheriff" end end end end
	end; return "Innocent"
end
local function clearHL(p) if ST.HL[p] then ST.HL[p]:Destroy(); ST.HL[p] = nil end end
local function stepEsp(p)
	if not CFG.Esp or p == LP then clearHL(p); return end
	local ch = p.Character; if not ch or not ch:FindFirstChild("HumanoidRootPart") then clearHL(p); return end
	local hl = ST.HL[p]; if not hl or hl.Parent ~= ch then clearHL(p); hl = Instance.new("Highlight"); hl.Name = "JH_ESP"; hl.Adornee = ch; hl.FillTransparency = 0.55; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = ch; ST.HL[p] = hl end
	local col = COLORS[roleOf(p)] or COLORS.Innocent; hl.FillColor, hl.OutlineColor = col, col
end
local function applyPack(pack)
	local anim = LP.Character and LP.Character:FindFirstChild("Animate"); if not pack or not anim then return end
	pcall(function()
		local function setS(fN, cN, val) if not val then return end; local f = anim:FindFirstChild(fN); local a = f and f:FindFirstChild(cN); if a and a:IsA("Animation") then a.AnimationId = string.find(tostring(val), "rbxassetid://", 1, true) and tostring(val) or ("rbxassetid://" .. tostring(val)) end end
		setS("idle", "Animation1", pack.idle1); setS("idle", "Animation2", pack.idle2); setS("walk", "WalkAnim", pack.walk); setS("run", "RunAnim", pack.run); setS("jump", "JumpAnim", pack.jump); setS("fall", "FallAnim", pack.fall); setS("climb", "ClimbAnim", pack.climb)
	end)
end
local function searchCat(kw, isEmote)
	if not AvatarEditorService then return {} end
	local p = CatalogSearchParams.new(); p.SearchKeyword = isEmote and (kw or "") or (((kw and kw ~= "") and (kw .. " animation pack") or "animation pack")); if isEmote then p.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation } end; p.Limit = 14
	local ok, pg = pcall(function() return AvatarEditorService.SearchCatalogAsync and AvatarEditorService:SearchCatalogAsync(p) or AvatarEditorService:SearchCatalog(p) end)
	local out = {}; if ok and pg then pcall(function() for _, it in ipairs(pg:GetCurrentPage()) do if type(it) == "table" and it.Id then table.insert(out, { Id = it.Id, Name = it.Name or tostring(it.Id), ItemType = it.ItemType }) end end end) end; return out
end
local function usePack(it)
	local ok, det = pcall(function() if AvatarEditorService and AvatarEditorService.GetItemDetailsAsync then return AvatarEditorService:GetItemDetailsAsync(it.Id, (it.ItemType == "Asset") and Enum.AvatarItemType.Asset or Enum.AvatarItemType.Bundle) end end)
	local b = {}; if ok and type(det) == "table" and type(det.BundledItems) == "table" then for _, x in ipairs(det.BundledItems) do local at = string.lower(tostring(x.AssetType or x.Type or "")); local id = x.Id or x.AssetId; if id then if string.find(at, "idle", 1, true) then b.idle1 = b.idle1 or id; b.idle2 = id elseif string.find(at, "walk", 1, true) then b.walk = id elseif string.find(at, "run", 1, true) then b.run = id elseif string.find(at, "jump", 1, true) then b.jump = id elseif string.find(at, "fall", 1, true) then b.fall = id elseif string.find(at, "climb", 1, true) then b.climb = id end end end end
	if next(b) then applyPack(b) else applyPack({ idle1 = it.Id, idle2 = it.Id, walk = it.Id, run = it.Id, jump = it.Id, fall = it.Id, climb = it.Id }) end
end
local function playEmote(id)
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); local an = h and (h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)); if not an then return end
	if ST.Track then pcall(function() ST.Track:Stop() end) end
	pcall(function() local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. tostring(id); local tr = an:LoadAnimation(a); tr.Priority = Enum.AnimationPriority.Action; tr:Play(); ST.Track = tr end)
end
local pV, pA = UI.addTab("VISUAL", 250), UI.addTab("ANIMATIONS", 480)
UI.addSection(pV, "ESP & World"); UI.addToggle(pV, "Role ESP", CFG.Esp, function(v) CFG.Esp = v end); UI.addToggle(pV, "Fullbright", CFG.Bright, function(v) CFG.Bright = v end); UI.addToggle(pV, "Noclip", CFG.Noclip, function(v) CFG.Noclip = v end)
UI.addSection(pV, "Movement"); UI.addToggle(pV, "Speed Hack", CFG.Spd, function(v) CFG.Spd = v end); UI.addStep(pV, "WalkSpeed", 4, 16, 64, CFG.WalkSpd, function(v) CFG.WalkSpd = v end); UI.addToggle(pV, "High Jump", CFG.Jump, function(v) CFG.Jump = v end); UI.addStep(pV, "JumpPower", 8, 50, 120, CFG.JumpPow, function(v) CFG.JumpPow = v end)

UI.addSection(pA, "Preset Animation Packs")
local pBar = Instance.new("Frame"); pBar.Size = UDim2.new(1, -4, 0, 28); pBar.BackgroundTransparency = 1; pBar.Parent = pA; Instance.new("UIListLayout", pBar).FillDirection = Enum.FillDirection.Horizontal
for _, nm in ipairs({ "Ninja", "Floating", "Action" }) do
	local b = Instance.new("TextButton"); b.Size = UDim2.new(0.333, -3, 1, 0); b.BackgroundColor3 = Color3.fromRGB(36, 41, 54); b.BorderSizePixel = 0; b.Text = nm; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Parent = pBar; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function() applyPack(PACKS[nm]) end)
end

UI.addSection(pA, "Roblox Catalog Search")
local sRow = Instance.new("Frame"); sRow.Size = UDim2.new(1, -4, 0, 32); sRow.BackgroundColor3 = Color3.fromRGB(28, 32, 43); sRow.BorderSizePixel = 0; sRow.Parent = pA; Instance.new("UICorner", sRow).CornerRadius = UDim.new(0, 7)
local sBox = Instance.new("TextBox"); sBox.Size = UDim2.new(1, -138, 1, 0); sBox.Position = UDim2.new(0, 8, 0, 0); sBox.BackgroundTransparency = 1; sBox.ClearTextOnFocus = false; sBox.PlaceholderText = "Search..."; sBox.Text = ""; sBox.TextColor3 = Color3.new(1,1,1); sBox.Font = Enum.Font.Gotham; sBox.TextSize = 11; sBox.Parent = sRow
local packBtn = Instance.new("TextButton"); packBtn.Size = UDim2.new(0, 52, 0, 22); packBtn.Position = UDim2.new(1, -128, 0.5, -11); packBtn.BackgroundColor3 = Color3.fromRGB(225, 29, 72); packBtn.BorderSizePixel = 0; packBtn.Text = "Packs"; packBtn.TextColor3 = Color3.new(1,1,1); packBtn.Font = Enum.Font.GothamBold; packBtn.TextSize = 10; packBtn.Parent = sRow; Instance.new("UICorner", packBtn).CornerRadius = UDim.new(0, 6)
local emBtn = Instance.new("TextButton"); emBtn.Size = UDim2.new(0, 52, 0, 22); emBtn.Position = UDim2.new(1, -70, 0.5, -11); emBtn.BackgroundColor3 = Color3.fromRGB(37, 99, 235); emBtn.BorderSizePixel = 0; emBtn.Text = "Emotes"; emBtn.TextColor3 = Color3.new(1,1,1); emBtn.Font = Enum.Font.GothamBold; emBtn.TextSize = 10; emBtn.Parent = sRow; Instance.new("UICorner", emBtn).CornerRadius = UDim.new(0, 6)
local stopBtn = Instance.new("TextButton"); stopBtn.Size = UDim2.new(0, 14, 0, 22); stopBtn.Position = UDim2.new(1, -15, 0.5, -11); stopBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85); stopBtn.BorderSizePixel = 0; stopBtn.Text = "■"; stopBtn.TextColor3 = Color3.new(1,1,1); stopBtn.Font = Enum.Font.GothamBold; stopBtn.TextSize = 9; stopBtn.Parent = sRow; Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 5)
stopBtn.MouseButton1Click:Connect(function() if ST.Track then pcall(function() ST.Track:Stop() end); ST.Track = nil end)

local resBox = Instance.new("Frame"); resBox.Size = UDim2.new(1, -4, 0, 340); resBox.BackgroundTransparency = 1; resBox.Parent = pA; Instance.new("UIListLayout", resBox).Padding = UDim.new(0, 4)
local function fillRes(items, isEmote)
	for _, c in ipairs(resBox:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	for _, it in ipairs(items) do
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = Color3.fromRGB(28, 32, 43); b.BorderSizePixel = 0; b.Text = (isEmote and "  Emote: " or "  Pack: ") .. tostring(it.Name) .. " (" .. tostring(it.Id) .. ")"; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.Gotham; b.TextSize = 10; b.Parent = resBox; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(function() if isEmote then playEmote(it.Id) else usePack(it) end end)
	end
end
packBtn.MouseButton1Click:Connect(function() local q = string.match(sBox.Text, "^%s*(.-)%s*$"); task.spawn(function() fillRes(searchCat(q, false), false) end) end)
emBtn.MouseButton1Click:Connect(function() local q = string.match(sBox.Text, "^%s*(.-)%s*$"); task.spawn(function() fillRes(searchCat(q, true), true) end) end)

Players.PlayerRemoving:Connect(clearHL)
RunService.RenderStepped:Connect(function()
	for _, p in ipairs(Players:GetPlayers()) do stepEsp(p) end
	local ch = LP.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = CFG.Spd and CFG.WalkSpd or 16; h.UseJumpPower = true; h.JumpPower = CFG.Jump and CFG.JumpPow or 50 end
	if CFG.Noclip and ch then for _, x in ipairs(ch:GetDescendants()) do if x:IsA("BasePart") then x.CanCollide = false end end end
	if CFG.Bright then Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false end
end)
	
