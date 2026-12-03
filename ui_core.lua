local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

if _G.JH and _G.JH.Gui then
	pcall(function() _G.JH.Gui:Destroy() end)
end

local function makeDraggable(bar, target)
	local drag, startP, winP = false, nil, nil
	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag = true; startP = inp.Position; winP = target.Position
			inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then drag = false end end)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - startP
			target.Position = UDim2.new(winP.X.Scale, winP.X.Offset + d.X, winP.Y.Scale, winP.Y.Offset + d.Y)
		end
	end)
end

local pg = LP:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "JH_MainUI"
gui.ResetOnSpawn = false
gui.Parent = pg

local tog = Instance.new("TextButton")
tog.Size = UDim2.new(0, 142, 0, 34)
tog.Position = UDim2.new(0, 14, 0.5, -185)
tog.BackgroundColor3 = Color3.fromRGB(225, 29, 72)
tog.BorderSizePixel = 0
tog.Text = "JAPANESE HUB"
tog.TextColor3 = Color3.new(1, 1, 1)
tog.Font = Enum.Font.GothamBold
tog.TextSize = 12
tog.Parent = gui
Instance.new("UICorner", tog).CornerRadius = UDim.new(0, 9)
makeDraggable(tog, tog)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 560, 0, 368)
main.Position = UDim2.new(0.5, -280, 0.5, -184)
main.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)
Instance.new("UIStroke", main).Color = Color3.fromRGB(45, 52, 68)
tog.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 42)
top.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 13)
makeDraggable(top, main)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.75, 0, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "JAPANESE HUB  •  MM2 SUITE"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(248, 250, 252)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = top

local side = Instance.new("Frame")
side.Size = UDim2.new(0, 134, 1, -56)
side.Position = UDim2.new(0, 8, 0, 48)
side.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
side.BorderSizePixel = 0
side.Parent = main
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 10)
local sPad = Instance.new("UIPadding", side); sPad.PaddingTop = UDim.new(0, 7); sPad.PaddingLeft = UDim.new(0, 7); sPad.PaddingRight = UDim.new(0, 7)
local sLay = Instance.new("UIListLayout", side); sLay.Padding = UDim.new(0, 6)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -156, 1, -56)
body.Position = UDim2.new(0, 148, 0, 48)
body.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
body.BorderSizePixel = 0
body.Parent = main
Instance.new("UICorner", body).CornerRadius = UDim.new(0, 10)

local pages, tabs, order = {}, {}, {}

local function openTab(name)
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for k, b in pairs(tabs) do
		b.BackgroundColor3 = (k == name) and Color3.fromRGB(225, 29, 72) or Color3.fromRGB(30, 35, 47)
		b.TextColor3 = (k == name) and Color3.new(1, 1, 1) or Color3.fromRGB(148, 163, 184)
	end
end

local function addTab(name, canvasH)
	local p = Instance.new("ScrollingFrame")
	p.Name = name
	p.Size = UDim2.new(1, -10, 1, -10)
	p.Position = UDim2.new(0, 5, 0, 5)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 3
	p.ScrollBarImageColor3 = Color3.fromRGB(244, 63, 94)
	p.CanvasSize = UDim2.new(0, 0, 0, canvasH or 420)
	p.Visible = false
	p.Parent = body
	local l = Instance.new("UIListLayout", p); l.Padding = UDim.new(0, 5)
	pages[name] = p

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 34)
	b.BackgroundColor3 = Color3.fromRGB(30, 35, 47)
	b.BorderSizePixel = 0
	b.Text = name
	b.TextColor3 = Color3.fromRGB(148, 163, 184)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = side
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	tabs[name] = b
	table.insert(order, name)
	b.MouseButton1Click:Connect(function() openTab(name) end)
	return p
end

local function addSection(par, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -4, 0, 18)
	l.BackgroundTransparency = 1
	l.Text = string.upper(text)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(251, 113, 133)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 10
	l.Parent = par
end

local function addToggle(par, lbl, v0, cb)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -4, 0, 32)
	r.BackgroundColor3 = Color3.fromRGB(28, 32, 43)
	r.BorderSizePixel = 0
	r.Parent = par
	Instance.new("UICorner", r).CornerRadius = UDim.new(0, 7)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(0.7, -8, 1, 0)
	t.Position = UDim2.new(0, 10, 0, 0)
	t.BackgroundTransparency = 1
	t.Text = lbl
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.fromRGB(226, 232, 240)
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 11
	t.Parent = r

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 52, 0, 22)
	b.Position = UDim2.new(1, -60, 0.5, -11)
	b.BackgroundColor3 = v0 and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(51, 65, 85)
	b.BorderSizePixel = 0
	b.Text = v0 and "ON" or "OFF"
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.Parent = r
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)

	local s = v0
	b.MouseButton1Click:Connect(function()
		s = not s
		b.Text = s and "ON" or "OFF"
		b.BackgroundColor3 = s and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(51, 65, 85)
		cb(s)
	end)
end

local function addStep(par, lbl, stp, mn, mx, v0, cb)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -4, 0, 32)
	r.BackgroundColor3 = Color3.fromRGB(28, 32, 43)
	r.BorderSizePixel = 0
	r.Parent = par
	Instance.new("UICorner", r).CornerRadius = UDim.new(0, 7)

	local v = v0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(0.62, -8, 1, 0)
	t.Position = UDim2.new(0, 10, 0, 0)
	t.BackgroundTransparency = 1
	t.Text = lbl .. ": " .. tostring(v)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.fromRGB(226, 232, 240)
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 11
	t.Parent = r

	local mB = Instance.new("TextButton")
	mB.Size = UDim2.new(0, 26, 0, 22)
	mB.Position = UDim2.new(1, -62, 0.5, -11)
	mB.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
	mB.BorderSizePixel = 0
	mB.Text = "-"
	mB.TextColor3 = Color3.new(1, 1, 1)
	mB.Font = Enum.Font.GothamBold
	mB.Parent = r
	Instance.new("UICorner", mB).CornerRadius = UDim.new(0, 6)

	local pB = Instance.new("TextButton")
	pB.Size = UDim2.new(0, 26, 0, 22)
	pB.Position = UDim2.new(1, -32, 0.5, -11)
	pB.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
	pB.BorderSizePixel = 0
	pB.Text = "+"
	pB.TextColor3 = Color3.new(1, 1, 1)
	pB.Font = Enum.Font.GothamBold
	pB.Parent = r
	Instance.new("UICorner", pB).CornerRadius = UDim.new(0, 6)

	local function upd()
		v = math.floor(v * 100 + 0.5) / 100
		t.Text = lbl .. ": " .. tostring(v)
		cb(v)
	end
	mB.MouseButton1Click:Connect(function() v = math.max(mn, v - stp); upd() end)
	pB.MouseButton1Click:Connect(function() v = math.min(mx, v + stp); upd() end)
end

_G.JH = {
	Gui = gui,
	Main = main,
	addTab = addTab,
	addSection = addSection,
	addToggle = addToggle,
	addStep = addStep,
	openTab = openTab,
	ready = function()
		if order[1] then openTab(order[1]) end
	end
}
