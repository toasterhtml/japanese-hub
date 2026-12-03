local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VIM = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local Cam = Workspace.CurrentCamera

local CFG = {
	Aim = false, Shoot = false, VisCheck = true, Smooth = 0.25, Fov = 140,
	Aura = false, Range = 14, AutoGun = false, AutoCoin = false,
	Spin = false, SpinSpd = 45, FlingM = false, FlingS = false, FlingDur = 1.6,
	Esp = true, Spd = false, WalkSpd = 26, Jump = false, JumpPow = 68, Noclip = false, Bright = false
}
local ST = { Shot = 0, Aura = 0, Fling = 0, Target = nil, Until = 0, HL = {} }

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

local COLORS = { Murderer = Color3.fromRGB(255,55,55), Sheriff = Color3.fromRGB(60,140,255), Innocent = Color3.fromRGB(65,225,110) }
local function clearHL(p) if ST.HL[p] then ST.HL[p]:Destroy(); ST.HL[p] = nil end end

local function stepEsp(p)
	if not CFG.Esp or p == LP then clearHL(p); return end
	local ch = p.Character
	if not ch or not ch:FindFirstChild("HumanoidRootPart") then clearHL(p); return end
	local hl = ST.HL[p]
	if not hl or hl.Parent ~= ch then
		clearHL(p)
		hl = Instance.new("Highlight"); hl.Name = "JH_ESP"; hl.Adornee = ch; hl.FillTransparency = 0.55; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = ch
		ST.HL[p] = hl
	end
	local col = COLORS[roleOf(p)] or COLORS.Innocent
	hl.FillColor, hl.OutlineColor = col, col
end

local function visible(part)
	if not Cam or not part then return false end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { LP.Character, part.Parent }
	return Workspace:Raycast(Cam.CFrame.Position, part.Position - Cam.CFrame.Position, rp) == nil
end

local function bestTarget()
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
	ST.Shot = os.clock(); pcall(function() g:Activate() end)
	if Cam then
		local c = Cam.ViewportSize * 0.5
		pcall(function() VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 1); task.wait(0.025); VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 1) end)
	end
end

local function startFling(p) if p and p ~= LP then ST.Target = p; ST.Until = os.clock() + CFG.FlingDur; ST.Fling = os.clock() end end
local function findRole(rn)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and roleOf(p) == rn then local h = humOf(p); if h and h.Health > 0 then return p end end
	end
end

local function stepLoops()
	local r, ch, h = rootOf(LP), LP.Character, humOf(LP)
	if h then h.WalkSpeed = CFG.Spd and CFG.WalkSpd or 16; h.UseJumpPower = true; h.JumpPower = CFG.Jump and CFG.JumpPow or 50 end
	if CFG.Noclip and ch then for _, x in ipairs(ch:GetDescendants()) do if x:IsA("BasePart") then x.CanCollide = false end end end
	if CFG.Bright then Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false end

	if CFG.Aura and r and os.clock() - ST.Aura >= 0.18 then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local tr, th = rootOf(p), humOf(p)
				if tr and th and th.Health > 0 and (r.Position - tr.Position).Magnitude <= CFG.Range then
					local k = equipTool({ "knife", "murder" }); if k then ST.Aura = os.clock(); pcall(function() k:Activate() end) end; break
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

	if CFG.AutoCoin and r then
		for _, o in ipairs(Workspace:GetDescendants()) do
			if o:IsA("BasePart") and string.find(string.lower(o.Name), "coin", 1, true) then pcall(function() r.CFrame = o.CFrame end); break end
		end
	end

	if r and ch then
		if (CFG.FlingM or CFG.FlingS) and not ST.Target and os.clock() - ST.Fling > CFG.FlingDur + 0.6 then
			local tg = (CFG.FlingM and findRole("Murderer")) or (CFG.FlingS and findRole("Sheriff")); if tg then startFling(tg) end
		end
		if ST.Target then
			local tr, th = rootOf(ST.Target), humOf(ST.Target)
			if os.clock() < ST.Until and tr and th and th.Health > 0 then
				r.CFrame = tr.CFrame * CFrame.new(0,0,-1.2); r.AssemblyLinearVelocity = Vector3.new(0,120,0); r.AssemblyAngularVelocity = Vector3.new(0, CFG.SpinSpd * 2.5, 0)
			else ST.Target = nil end
		elseif CFG.Spin then
			r.AssemblyAngularVelocity = Vector3.new(0, CFG.SpinSpd, 0)
		end
	end

	if CFG.Aim and Cam then
		local pt = bestTarget()
		if pt then Cam.CFrame = Cam.CFrame:Lerp(CFrame.lookAt(Cam.CFrame.Position, pt.Position), CFG.Smooth) end
	end
	if CFG.Shoot and crosshairMurder() then shootGun() end
end

local pg = LP:WaitForChild("PlayerGui")
if pg:FindFirstChild("JH_UI") then pg.JH_UI:Destroy() end
local gui = Instance.new("ScreenGui"); gui.Name = "JH_UI"; gui.ResetOnSpawn = false; gui.Parent = pg

local tog = Instance.new("TextButton"); tog.Size = UDim2.new(0,130,0,30); tog.Position = UDim2.new(0,14,0.5,-170); tog.BackgroundColor3 = Color3.fromRGB(26,28,36); tog.TextColor3 = Color3.new(1,1,1); tog.Font = Enum.Font.GothamBold; tog.TextSize = 11; tog.Text = "JAPANESE HUB"; tog.Parent = gui; Instance.new("UICorner", tog).CornerRadius = UDim.new(0,7)
local main = Instance.new("Frame"); main.Size = UDim2.new(0,480,0,320); main.Position = UDim2.new(0.5,-240,0.5,-160); main.BackgroundColor3 = Color3.fromRGB(19,21,27); main.Parent = gui; Instance.new("UICorner", main).CornerRadius = UDim.new(0,10)
tog.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

local nav = Instance.new("Frame"); nav.Size = UDim2.new(0,120,1,-14); nav.Position = UDim2.new(0,7,0,7); nav.BackgroundColor3 = Color3.fromRGB(26,29,38); nav.Parent = main; Instance.new("UICorner", nav).CornerRadius = UDim.new(0,8); Instance.new("UIListLayout", nav).Padding = UDim.new(0,5)
local box = Instance.new("Frame"); box.Size = UDim2.new(1,-141,1,-14); box.Position = UDim2.new(0,134,0,7); box.BackgroundColor3 = Color3.fromRGB(26,29,38); box.Parent = main; Instance.new("UICorner", box).CornerRadius = UDim.new(0,8)

local pages = {}
local function page(n)
	local p = Instance.new("ScrollingFrame"); p.Name = n; p.Size = UDim2.new(1,-10,1,-10); p.Position = UDim2.new(0,5,0,5); p.BackgroundTransparency = 1; p.ScrollBarThickness = 4; p.CanvasSize = UDim2.new(0,0,0,460); p.Visible = false; p.Parent = box; Instance.new("UIListLayout", p).Padding = UDim.new(0,5); pages[n] = p; return p
end
local function openPage(n) for k, p in pairs(pages) do p.Visible = (k == n) end end
local function tab(n, act)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1,-8,0,28); b.BackgroundColor3 = act and Color3.fromRGB(205,65,85) or Color3.fromRGB(38,42,54); b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamSemibold; b.TextSize = 11; b.Text = n; b.Parent = nav; Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
	b.MouseButton1Click:Connect(function()
		for _, c in ipairs(nav:GetChildren()) do if c:IsA("TextButton") then c.BackgroundColor3 = Color3.fromRGB(38,42,54) end end
		b.BackgroundColor3 = Color3.fromRGB(205,65,85); openPage(n)
	end)
end
local function toggle(par, lbl, v0, fn)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1,-6,0,28); b.BackgroundColor3 = v0 and Color3.fromRGB(45,135,85) or Color3.fromRGB(44,48,60); b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamSemibold; b.TextSize = 11; b.Text = lbl .. ": " .. (v0 and "ON" or "OFF"); b.Parent = par; Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
	local s = v0
	b.MouseButton1Click:Connect(function() s = not s; b.Text = lbl .. ": " .. (s and "ON" or "OFF"); b.BackgroundColor3 = s and Color3.fromRGB(45,135,85) or Color3.fromRGB(44,48,60); fn(s) end)
end

local p1, p2, p3, p4 = page("Combat"), page("Auto"), page("Fling"), page("Misc")
tab("Combat", true); tab("Auto", false); tab("Fling", false); tab("Misc", false)

toggle(p1, "Aimbot Murderer", CFG.Aim, function(v) CFG.Aim = v end)
toggle(p1, "Auto-Shoot", CFG.Shoot, function(v) CFG.Shoot = v end)
toggle(p1, "Vis Check", CFG.VisCheck, function(v) CFG.VisCheck = v end)

toggle(p2, "Kill Aura", CFG.Aura, function(v) CFG.Aura = v end)
toggle(p2, "Auto-Gun", CFG.AutoGun, function(v) CFG.AutoGun = v end)
toggle(p2, "Auto-Coins", CFG.AutoCoin, function(v) CFG.AutoCoin = v end)

toggle(p3, "Fling Spin", CFG.Spin, function(v) CFG.Spin = v end)
toggle(p3, "Auto-Fling Murderer", CFG.FlingM, function(v) CFG.FlingM = v end)
toggle(p3, "Auto-Fling Sheriff", CFG.FlingS, function(v) CFG.FlingS = v end)

toggle(p4, "Role ESP", CFG.Esp, function(v) CFG.Esp = v end)
toggle(p4, "Speed Hack", CFG.Spd, function(v) CFG.Spd = v end)
toggle(p4, "High Jump", CFG.Jump, function(v) CFG.Jump = v end)
toggle(p4, "Noclip", CFG.Noclip, function(v) CFG.Noclip = v end)
toggle(p4, "Fullbright", CFG.Bright, function(v) CFG.Bright = v end)

openPage("Combat")
Players.PlayerRemoving:Connect(clearHL)
RunService.RenderStepped:Connect(function() for _, p in ipairs(Players:GetPlayers()) do stepEsp(p) end; stepLoops() end)
