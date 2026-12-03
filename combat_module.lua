local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VIM = game:GetService("VirtualInputManager")

local UI = _G.JH
if not UI then return end

local LP = Players.LocalPlayer
local Cam = Workspace.CurrentCamera
local CFG = {
	KillAura = false, AuraRange = 14, AutoKnife = false, AutoStab = false,
	Spin = false, SpinSpd = 45, FlingM = false, FlingS = false, FlingDur = 1.6, Orbit = false,
	Aim = false, Shoot = false, VisCheck = true, Smooth = 0.25, Fov = 140, AutoGun = false
}
local ST = { Shot = 0, Aura = 0, Stab = 0, Fling = 0, Target = nil, Until = 0 }

local function hasTool(p, kwds)
	for _, c in ipairs({ p:FindFirstChild("Backpack"), p.Character }) do
		if c then
			for _, it in ipairs(c:GetChildren()) do
				if it:IsA("Tool") then
					local n = string.lower(it.Name)
					for _, k in ipairs(kwds) do if string.find(n, k, 1, true) then return true end end
				end
			end
		end
	end
	return false
end

local function roleOf(p)
	if hasTool(p, { "knife", "murder" }) then return "Murderer" end
	if hasTool(p, { "gun", "revolver", "sheriff" }) then return "Sheriff" end
	return "Innocent"
end

local function rootOf(p) return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function humOf(p) return p and p.Character and p.Character:FindFirstChildOfClass("Humanoid") end

local function equipTool(kwds)
	local ch, bp = LP.Character, LP:FindFirstChild("Backpack")
	if not ch or not bp then return nil end
	for _, it in ipairs(ch:GetChildren()) do
		if it:IsA("Tool") then
			local n = string.lower(it.Name)
			for _, k in ipairs(kwds) do if string.find(n, k, 1, true) then return it end end
		end
	end
	for _, it in ipairs(bp:GetChildren()) do
		if it:IsA("Tool") then
			local n = string.lower(it.Name)
			for _, k in ipairs(kwds) do if string.find(n, k, 1, true) then it.Parent = ch; return it end end
		end
	end
end

local function clickActivate(tool)
	pcall(function() tool:Activate() end)
	if Cam then
		local c = Cam.ViewportSize * 0.5
		pcall(function()
			VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 1)
			task.wait(0.02)
			VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 1)
		end)
	end
end

local function visible(part)
	if not Cam or not part then return false end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { LP.Character, part.Parent }
	return Workspace:Raycast(Cam.CFrame.Position, part.Position - Cam.CFrame.Position, rp) == nil
end

local function bestMurderTarget()
	if not Cam then return nil end
	local ctr = Vector2.new(Cam.ViewportSize.X * 0.5, Cam.ViewportSize.Y * 0.5)
	local best, bestD = nil, CFG.Fov
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and roleOf(p) == "Murderer" then
			local ch = p.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid"); local pt = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
			if h and h.Health > 0 and pt then
				local pos, on = Cam:WorldToViewportPoint(pt.Position)
				if on and pos.Z > 0 then
					local d = (Vector2.new(pos.X, pos.Y) - ctr).Magnitude
					if d <= bestD and (not CFG.VisCheck or visible(pt)) then bestD, best = d, pt end
				end
			end
		end
	end
	return best
end

local function crosshairMurder()
	if not Cam then return false end
	local ctr = Cam.ViewportSize * 0.5
	local r = Cam:ViewportPointToRay(ctr.X, ctr.Y)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { LP.Character }
	local hit = Workspace:Raycast(r.Origin, r.Direction * 350, rp)
	if not hit or not hit.Instance then return false end
	local m = hit.Instance:FindFirstAncestorOfClass("Model")
	local p = m and Players:GetPlayerFromCharacter(m)
	return p and p ~= LP and roleOf(p) == "Murderer"
end

local function shootGun()
	if os.clock() - ST.Shot < 0.22 then return end
	local g = equipTool({ "gun", "revolver" }); if not g then return end
	ST.Shot = os.clock(); clickActivate(g)
end

local function startFling(p) if p and p ~= LP then ST.Target = p; ST.Until = os.clock() + CFG.FlingDur; ST.Fling = os.clock() end end
local function findRole(rn)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and roleOf(p) == rn then local h = humOf(p); if h and h.Health > 0 then return p end end
	end
end
local function nearestPlayerRoot()
	local r = rootOf(LP); if not r then return nil end
	local best, bestD = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local tr, th = rootOf(p), humOf(p)
			if tr and th and th.Health > 0 then
				local d = (r.Position - tr.Position).Magnitude
				if d < bestD then bestD, best = d, tr end
			end
		end
	end
	return best
end

local pM = UI.addTab("MURDER", 190)
local pT = UI.addTab("TROLL", 390)
local pS = UI.addTab("SHERIFF", 230)

UI.addSection(pM, "Murderer")
UI.addToggle(pM, "Kill Aura", CFG.KillAura, function(v) CFG.KillAura = v end)
UI.addStep(pM, "Aura Range", 2, 4, 45, CFG.AuraRange, function(v) CFG.AuraRange = v end)
UI.addToggle(pM, "Auto-Equip Knife", CFG.AutoKnife, function(v) CFG.AutoKnife = v end)
UI.addToggle(pM, "Auto-Stab Nearest", CFG.AutoStab, function(v) CFG.AutoStab = v end)

UI.addSection(pT, "Fling & Chaos")
UI.addToggle(pT, "Fling Spin", CFG.Spin, function(v) CFG.Spin = v end)
UI.addStep(pT, "Spin Speed", 10, 10, 150, CFG.SpinSpd, function(v) CFG.SpinSpd = v end)
UI.addToggle(pT, "Orbit Nearest", CFG.Orbit, function(v) CFG.Orbit = v end)
UI.addToggle(pT, "Auto-Fling Murderer", CFG.FlingM, function(v) CFG.FlingM = v end)
UI.addToggle(pT, "Auto-Fling Sheriff", CFG.FlingS, function(v) CFG.FlingS = v end)

local ref = Instance.new("TextButton"); ref.Size = UDim2.new(1, -4, 0, 28); ref.BackgroundColor3 = Color3.fromRGB(51, 65, 85); ref.BorderSizePixel = 0; ref.Text = "Refresh Fling Targets"; ref.TextColor3 = Color3.new(1,1,1); ref.Font = Enum.Font.GothamBold; ref.TextSize = 11; ref.Parent = pT; Instance.new("UICorner", ref).CornerRadius = UDim.new(0, 6)
local box = Instance.new("Frame"); box.Size = UDim2.new(1, -4, 0, 170); box.BackgroundTransparency = 1; box.Parent = pT; Instance.new("UIListLayout", box).Padding = UDim.new(0, 4)
local function rebuild()
	for _, c in ipairs(box:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = Color3.fromRGB(28, 32, 43); b.BorderSizePixel = 0; b.Text = "  Fling " .. p.Name .. " [" .. roleOf(p) .. "]"; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextColor3 = Color3.fromRGB(226, 232, 240); b.Font = Enum.Font.GothamBold; b.TextSize = 10; b.Parent = box; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
			b.MouseButton1Click:Connect(function() startFling(p) end)
		end
	end
end
ref.MouseButton1Click:Connect(rebuild); rebuild()

UI.addSection(pS, "Sheriff")
UI.addToggle(pS, "Aimbot (Murderer)", CFG.Aim, function(v) CFG.Aim = v end)
UI.addToggle(pS, "Auto-Shoot", CFG.Shoot, function(v) CFG.Shoot = v end)
UI.addToggle(pS, "Visibility Check", CFG.VisCheck, function(v) CFG.VisCheck = v end)
UI.addToggle(pS, "Auto-Grab GunDrop", CFG.AutoGun, function(v) CFG.AutoGun = v end)
UI.addStep(pS, "Aim FOV", 20, 40, 500, CFG.Fov, function(v) CFG.Fov = v end)
UI.addStep(pS, "Smoothness", 0.05, 0.05, 1.0, CFG.Smooth, function(v) CFG.Smooth = v end)

RunService.RenderStepped:Connect(function()
	local r, ch = rootOf(LP), LP.Character
	if CFG.AutoKnife and roleOf(LP) == "Murderer" then equipTool({ "knife", "murder" }) end
	if CFG.AutoStab and r and os.clock() - ST.Stab >= 0.25 then
		local nr = nearestPlayerRoot()
		if nr then ST.Stab = os.clock(); pcall(function() r.CFrame = nr.CFrame * CFrame.new(0, 0, -1.3) end); local k = equipTool({ "knife", "murder" }); if k then clickActivate(k) end end
	end
	if CFG.KillAura and r and os.clock() - ST.Aura >= 0.18 then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local tr, th = rootOf(p), humOf(p)
				if tr and th and th.Health > 0 and (r.Position - tr.Position).Magnitude <= CFG.AuraRange then
					local k = equipTool({ "knife", "murder" }); if k then ST.Aura = os.clock(); clickActivate(k) end; break
				end
			end
		end
	end
	if CFG.AutoGun and r and not equipTool({ "gun", "revolver" }) then
		for _, o in ipairs(Workspace:GetDescendants()) do
			if o:IsA("BasePart") and string.find(string.lower(o.Name), "gundrop", 1, true) then
				local old = r.CFrame; pcall(function() r.CFrame = o.CFrame + Vector3.new(0,1.5,0) end); task.wait(0.08); pcall(function() if r and r.Parent then r.CFrame = old end end); break
			end
		end
	end
	if CFG.Aim and Cam then local pt = bestMurderTarget(); if pt then Cam.CFrame = Cam.CFrame:Lerp(CFrame.lookAt(Cam.CFrame.Position, pt.Position), CFG.Smooth) end end
	if CFG.Shoot and crosshairMurder() then shootGun() end
	if r and ch then
		if (CFG.FlingM or CFG.FlingS) and not ST.Target and os.clock() - ST.Fling > CFG.FlingDur + 0.6 then
			local tg = (CFG.FlingM and findRole("Murderer")) or (CFG.FlingS and findRole("Sheriff")); if tg then startFling(tg) end
		end
		if ST.Target then
			local tr, th = rootOf(ST.Target), humOf(ST.Target)
			if os.clock() < ST.Until and tr and th and th.Health > 0 then
				r.CFrame = tr.CFrame * CFrame.new(0,0,-1.2); r.AssemblyLinearVelocity = Vector3.new(0,120,0); r.AssemblyAngularVelocity = Vector3.new(0, CFG.SpinSpd * 2.5, 0)
			else ST.Target = nil end
		elseif CFG.Orbit then
			local nr = nearestPlayerRoot()
			if nr then local ang = os.clock() * (CFG.SpinSpd * 0.12); r.CFrame = CFrame.new(nr.Position + Vector3.new(math.cos(ang)*4.5, 0, math.sin(ang)*4.5), nr.Position) end
		elseif CFG.Spin then
			r.AssemblyAngularVelocity = Vector3.new(0, CFG.SpinSpd, 0)
		end
	end
end)
