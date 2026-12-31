-- TAG PANEL | by erkinov
-- LocalScript: StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local nick, subText = player.DisplayName, "EXCLUSIVE"
local tagWidth, tagHeight = 170, 1.1
local hideDistance = 70 -- shu masofadan uzoqda tag yo'qoladi
local tagOn = true
local PX_PER_STUD = 35 -- kichraytirsangiz tag kattalashadi

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local DARK = Color3.fromRGB(10, 4, 30)
local rgb = Color3.fromRGB

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function newSkin() return {strokes = {}, solids = {}, pills = {}} end
local ui = newSkin() -- panel ranglari

local function paint(skin, a, b)
	for _, g in ipairs(skin.strokes) do g.Color = ColorSequence.new(a, b) end
	for _, f in ipairs(skin.solids) do f.BackgroundColor3 = a end
	for _, g in ipairs(skin.pills) do
		g.Color = ColorSequence.new(a:Lerp(BLACK, 0.4), b:Lerp(BLACK, 0.55))
	end
end

local function corner(p, r) new("UICorner", {CornerRadius = UDim.new(0, r)}, p) end

local function neon(p, thickness, skin)
	local s = new("UIStroke", {Thickness = thickness, Color = WHITE,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
	local g = new("UIGradient", {}, s)
	table.insert((skin or ui).strokes, g)
	return g
end

local function box(parent, x, y, w, h, color, r, z)
	local f = new("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 1}, parent)
	corner(f, r or 0)
	return f
end

local function label(parent, x, y, w, h, text, size, font, z)
	local l = new("TextLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, Text = text, TextScaled = true, TextColor3 = WHITE,
		Font = font or Enum.Font.GothamBold, ZIndex = z or 1}, parent)
	new("UITextSizeConstraint", {MaxTextSize = size}, l)
	return l
end

-- markazi (x, y) bo'lgan qiya shakl
local function shape(parent, x, y, w, h, rot, color, z)
	local f = box(parent, x, y, w, h, color, 2, z)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = rot
	return f
end

local function canvas(parent, h)
	local root = new("Frame", {Size = UDim2.fromOffset(492, h or 136), BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, parent)
	return root, new("UIScale", {}, root)
end

---------------- 1-titul: EXCLUSIVE ----------------
local function buildFani(root, skin)
	neon(box(root, 4, 4, 484, 128, DARK, 30), 7, skin)
	neon(box(root, 12, 12, 468, 112, DARK, 22), 2.5, skin)
	for _, v in ipairs({{16, 27, 4, 79}, {472, 41, 3, 37}, {217, 8, 74, 4}}) do
		table.insert(skin.solids, box(root, v[1], v[2], v[3], v[4], WHITE, 2))
	end
	for _, x in ipairs({262, 271, 280}) do table.insert(skin.solids, shape(root, x, 10, 7, 7, 45, WHITE)) end
	for _, x in ipairs({395, 404, 413}) do table.insert(skin.solids, shape(root, x, 122, 7, 7, 45, WHITE)) end
	skin.nick = label(root, 30, 19, 432, 52, nick, 44)
	local pill = box(root, 54, 76, 400, 39, WHITE, 11)
	local pg = new("UIGradient", {}, pill)
	table.insert(skin.pills, pg)
	neon(pill, 3, skin)
	skin.sub = label(root, 62, 78, 384, 35, subText, 26)
end

---------------- 2-titul: SHADOW ----------------
-- {nuqtalar x,y}, yuqori rang, pastki rang, shaffoflik, ikki tomonga
local SHADOW_SHAPES = {
	{{70,105,240,115,285,66,1325,66,1370,115,1540,105,1400,455,210,455}, rgb(255,0,20), rgb(255,0,20), 0.7, false},
	{{90,122,230,126,285,72,1325,72,1380,126,1520,122,1385,442,225,442}, rgb(120,8,15), rgb(70,0,8), 0, false},
	{{20,138,72,142,170,330,128,318}, rgb(60,30,35), rgb(120,10,20), 0, true},
	{{66,135,104,146,188,335,150,318,96,235}, rgb(255,30,40), rgb(150,0,15), 0, true},
	{{108,140,215,150,330,432,232,432,175,330}, rgb(35,8,10), rgb(15,3,5), 0, true},
	{{280,73,1330,73,1428,182,1350,432,260,432,182,182}, rgb(75,60,62), rgb(45,20,24), 0, false},
	{{283,81,1327,81,1416,183,1342,424,268,424,194,183}, rgb(8,6,8), rgb(14,5,7), 0, false},
	{{132,155,232,208,322,418,268,412,190,300}, rgb(230,35,45), rgb(255,20,30), 0, true},
	{{152,188,220,222,292,388,260,382}, rgb(55,40,42), rgb(25,8,10), 0, true},
	{{168,436,300,428,292,446,200,450}, rgb(255,25,35), rgb(255,25,35), 0, true},
}

-- ko'pburchakni yupqa qatorlar bilan to'ldiradi
local function polygon(root, pts, top, bottom, alpha, mirror)
	local xs, ys = {}, {}
	for i = 1, #pts, 2 do
		local x = mirror and 1610 - pts[i] or pts[i]
		table.insert(xs, (x - 20) * 492 / 1570)
		table.insert(ys, (pts[i + 1] - 60) * 136 / 400)
	end
	local minY, maxY = math.min(table.unpack(ys)), math.max(table.unpack(ys))
	local y = minY
	while y < maxY do
		local mid, cuts = y + 1, {}
		local j = #xs
		for i = 1, #xs do
			if (ys[i] > mid) ~= (ys[j] > mid) then
				table.insert(cuts, xs[i] + (mid - ys[i]) / (ys[j] - ys[i]) * (xs[j] - xs[i]))
			end
			j = i
		end
		table.sort(cuts)
		for i = 1, #cuts - 1, 2 do
			local row = box(root, 0, 0, 0, 0, top:Lerp(bottom, (y - minY) / (maxY - minY)))
			row.Position = UDim2.fromOffset(cuts[i], y)
			-- shaffof shakllarda qatorlar ustma-ust tushmasin
			row.Size = UDim2.fromOffset(cuts[i + 1] - cuts[i], alpha > 0 and 2 or 3)
			row.BackgroundTransparency = alpha
		end
		y += 2
	end
end

local function buildShadow(root, skin)
	for _, v in ipairs(SHADOW_SHAPES) do
		polygon(root, v[1], v[2], v[3], v[4], false)
		if v[5] then polygon(root, v[1], v[2], v[3], v[4], true) end
	end
	box(root, 85, 80, 323, 2, rgb(75, 70, 75))
	label(root, 110, 33, 276, 48, "SHADOW", 52, Enum.Font.GothamBlack, 3)
	skin.nick = label(root, 90, 86, 316, 32, nick, 31, Enum.Font.GothamBold, 3)
end

---------------- 3-titul: MOST PLAYTIME ----------------
local function buildPlaytime(root, skin)
	local navy = rgb(8, 12, 26)
	neon(box(root, 4, 4, 484, 128, navy, 22), 6, skin)
	for _, x in ipairs({17, 471}) do
		table.insert(skin.solids, box(root, x, 30, 5, 76, WHITE, 3, 2))
	end
	skin.nick = label(root, 90, 12, 312, 46, nick, 40, Enum.Font.GothamBlack, 3)
	label(root, 90, 56, 312, 22, "@" .. player.Name, 19, Enum.Font.GothamMedium, 3).TextColor3 = rgb(130, 140, 165)
	-- vaqt: 31.12.2026 17:29 da 86d 14h, keyin o'zi oshib boradi
	local timeText = label(root, 392, 14, 84, 20, "", 18, Enum.Font.GothamBold, 3)
	timeText.TextColor3 = rgb(90, 200, 255)
	local rank = 1
	local function showTime()
		local sec = (86 - 10 * (rank - 1)) * 86400 + 14 * 3600 + math.max(0, os.time() - 1798720140)
		timeText.Text = string.format("%dd %dh", sec // 86400, (sec % 86400) // 3600)
	end
	showTime()
	task.spawn(function()
		while timeText.Parent do
			task.wait(30)
			showTime()
		end
	end)
	table.insert(skin.solids, box(root, 42, 84, 408, 40, WHITE, 10, 2))
	local badge = box(root, 52, 90, 56, 28, WHITE, 7, 3)
	local place = label(badge, 6, 3, 44, 22, "#1", 22, Enum.Font.GothamBlack, 4)
	place.TextColor3 = navy
	label(root, 116, 89, 322, 30, "MOST PLAYTIME", 28, Enum.Font.GothamBlack, 4)
	skin.update = function(r)
		rank = r
		place.Text = "#" .. r
		showTime()
	end
end

---------------- 4-titul: CONTENT CREATOR ----------------
local function buildCreator(root, skin)
	-- orqa fonsiz, faqat aylanib turadigan chetlar
	local frame = box(root, 5, 5, 482, 126, BLACK, 26)
	frame.BackgroundTransparency = 1
	local edge = neon(frame, 6, skin)
	skin.anim = function(t)
		edge.Rotation = (t * 150) % 360
	end
	skin.nick = label(root, 40, 14, 412, 60, nick, 56, Enum.Font.GothamBlack, 3)
	new("UIStroke", {Thickness = 2, Color = BLACK}, skin.nick)
	local pill = box(root, 50, 84, 392, 40, WHITE, 20, 2)
	new("UIGradient", {Color = ColorSequence.new(rgb(35, 20, 235), rgb(175, 35, 230))}, pill)
	local play = box(root, 69, 90, 28, 28, rgb(60, 80, 255), 14, 3)
	label(play, 8, 7, 14, 14, "▶", 14, Enum.Font.GothamBold, 4)
	label(root, 130, 89, 300, 30, "CONTENT CREATOR", 28, Enum.Font.GothamBlack, 4)
	-- yulduzchalar
	for _, v in ipairs({{57,21,4}, {56,41,4}, {159,18,9}, {255,21,6}, {268,77,7},
		{442,26,3}, {470,31,4}, {463,93,11}}) do
		box(root, v[1], v[2], v[3], v[3], WHITE, v[3], 4)
	end
end

---------------- 5-titul: RVR FAMILY ----------------
local function buildRvr(root, skin)
	local dark = rgb(12, 3, 24)
	neon(box(root, 4, 4, 484, 128, dark, 24), 6, skin)
	neon(box(root, 13, 12, 466, 112, dark, 17), 2, skin)

	-- yon chiziqlar va romblar
	for _, x in ipairs({18, 471}) do
		table.insert(skin.solids, box(root, x, 34, 3, 56, WHITE, 2, 2))
	end
	for _, x in ipairs({255, 264, 273}) do table.insert(skin.solids, shape(root, x, 9, 7, 7, 45, WHITE, 3)) end
	for _, x in ipairs({390, 399, 408}) do table.insert(skin.solids, shape(root, x, 126, 7, 7, 45, WHITE, 3)) end

	-- ikki yondagi o'tkir bezaklar
	for _, v in ipairs({{52,34,54,7,-35}, {66,52,62,5,-18}, {48,70,44,6,28},
		{440,34,54,7,35}, {426,52,62,5,18}, {444,70,44,6,-28}}) do
		table.insert(skin.solids, shape(root, v[1], v[2], v[3], v[4], v[5], WHITE, 2))
	end

	-- kesishgan qilichlar (markaz: x=120, y=54)
	local silver = rgb(225, 225, 240)
	for _, d in ipairs({1, -1}) do
		shape(root, 120, 54, 7, 66, 40 * d, silver, 3)                  -- tig'
		shape(root, 120 + 21 * d, 29, 6, 6, 40 * d + 45, silver, 3)     -- uchi
		local guard = shape(root, 120 - 13 * d, 69, 22, 5, 40 * d, WHITE, 4) -- dastasi
		table.insert(skin.solids, guard)
	end

	-- o'rtadagi qizil tosh
	neon(shape(root, 120, 54, 20, 20, 45, rgb(200, 0, 35), 5), 2, skin)

	-- toj
	table.insert(skin.solids, box(root, 106, 25, 28, 5, WHITE, 1, 4))
	for _, v in ipairs({{109, 22, 7}, {120, 19, 10}, {131, 22, 7}}) do
		table.insert(skin.solids, shape(root, v[1], v[2], v[3], v[3], 45, WHITE, 4))
	end

	local function title(y, h, text, size)
		local l = label(root, 165, y, 285, h, text, size, Enum.Font.Bangers, 3)
		l.TextColor3 = rgb(235, 215, 255)
		local s = new("UIStroke", {Thickness = 3, Color = WHITE}, l)
		table.insert(skin.strokes, new("UIGradient", {}, s))
	end
	title(14, 52, "RVR", 60)
	title(61, 26, "FAMILY", 30)

	-- pastki panel: nik
	local pill = box(root, 40, 90, 412, 32, WHITE, 10, 2)
	table.insert(skin.pills, new("UIGradient", {}, pill))
	neon(pill, 2.5, skin)
	skin.nick = label(root, 48, 93, 396, 26, nick, 26, Enum.Font.GothamBlack, 3)
end

---------------- 6-titul: TOP DONATOR ----------------
local function buildDonator(root, skin)
	local yellow, orange, red = rgb(255, 205, 80), rgb(255, 140, 30), rgb(255, 50, 10)
	-- ranglari rasmdagidek qat'iy, shuning uchun skin ro'yxatiga qo'shilmaydi
	neon(box(root, 4, 3, 484, 130, rgb(10, 8, 8), 24), 4.5, newSkin()).Color = ColorSequence.new(yellow, red)

	local side = box(root, 23, 26, 8, 86, WHITE, 4, 2)
	new("UIGradient", {Color = ColorSequence.new(yellow, red), Rotation = 90}, side)

	skin.nick = label(root, 56, 13, 360, 44, nick, 42, Enum.Font.GothamBlack, 3)
	label(root, 56, 52, 376, 21, "@" .. player.Name, 19, Enum.Font.GothamMedium, 3)

	local amount = label(root, 418, 16, 56, 22, "80k", 21, Enum.Font.GothamBlack, 3)
	amount.TextColor3 = rgb(255, 228, 120)

	local bar = box(root, 55, 76, 391, 42, WHITE, 13, 2)
	new("UIGradient", {Color = ColorSequence.new(orange, red)}, bar)
	new("UIStroke", {Thickness = 2, Color = rgb(150, 135, 125)}, bar)

	local badge = box(root, 67, 84, 73, 26, WHITE, 9, 3)
	local place = label(badge, 4, 2, 65, 22, "#1", 22, Enum.Font.GothamBlack, 4)
	place.TextColor3 = rgb(50, 18, 10)

	local title = label(root, 156, 82, 274, 30, "TOP DONATOR", 28, Enum.Font.GothamBlack, 4)
	new("UIStroke", {Thickness = 1.2, Color = rgb(90, 35, 10)}, title)

	skin.update = function(r)
		place.Text = "#" .. r
		amount.Text = (80 - 10 * (r - 1)) .. "k"
	end
end

---------------- 7-titul: RIG & mittivoy (rasm) ----------------
local RIG_IMAGE = "rbxthumb://type=Asset&id=129499875579569&w=420&h=420"

local function buildRig(root, skin)
	local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, root)
	local pulse = new("UIScale", {}, holder)
	new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Image = RIG_IMAGE, ScaleType = Enum.ScaleType.Stretch}, holder)

	-- miltillovchi yulduzlar
	local stars = {}
	for i, v in ipairs({{0.05, 0.2}, {0.2, 0.04}, {0.5, -0.04}, {0.82, 0.06},
		{0.96, 0.3}, {0.9, 0.95}, {0.5, 1.03}, {0.08, 0.86}}) do
		local star = label(holder, 0, 0, 30, 30, "✦", 30, Enum.Font.GothamBlack, 5)
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Position = UDim2.fromScale(v[1], v[2])
		stars[i] = star
	end

	skin.anim = function(t)
		pulse.Scale = 1 + math.sin(t * 3) * 0.035
		holder.Position = UDim2.new(0.5, 0, 0.5, math.sin(t * 2) * 5)
		for i, star in ipairs(stars) do
			local k = math.abs(math.sin(t * 2.5 + i * 1.3))
			star.TextTransparency = 1 - k
			star.Rotation = (t * 60 + i * 45) % 360
			star.TextColor3 = Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(190, 80, 255), k)
		end
	end
end

---------------- 8-titul: 2027 ----------------
local function buildYear(root, skin)
	local gold, light, brown = rgb(255, 165, 25), rgb(255, 240, 160), rgb(70, 35, 5)
	local function grad(f, colors, rot)
		local keys = {}
		for i, c in ipairs(colors) do keys[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c) end
		new("UIGradient", {Color = ColorSequence.new(keys), Rotation = rot}, f)
	end

	grad(box(root, 5, 0, 476, 102, WHITE, 36), {gold, light, gold}, 0)
	grad(box(root, 12, 7, 462, 88, WHITE, 30, 2),
		{rgb(28, 30, 92), rgb(85, 33, 140), rgb(28, 30, 92)}, 0)

	for _, v in ipairs({{48,25,40}, {106,72,34}, {349,17,28}, {402,67,38}, {444,23,32}}) do
		local flake = label(root, v[1] - v[3] / 2, v[2] - v[3] / 2, v[3], v[3], "❄", v[3], nil, 3)
		flake.TextColor3 = rgb(110, 160, 230)
	end
	label(root, 0, 24, 34, 34, "🎄", 34, nil, 4)
	label(root, 454, 24, 38, 38, "🎁", 36, nil, 4)

	skin.nick = label(root, 80, 13, 326, 52, nick, 44, Enum.Font.GothamBlack, 4)

	box(root, 121, 71, 243, 65, brown, 32, 5)
	grad(box(root, 126, 76, 233, 55, WHITE, 27, 6), {light, gold}, 90)
	label(root, 134, 80, 217, 47, "★ 2027 ★", 42, Enum.Font.GothamBlack, 7).TextColor3 = brown
end

-- Yangi titul qo'shish: shu ro'yxatga bitta qator yozing
local styles = {
	{build = buildFani, a = rgb(222, 30, 255), b = rgb(125, 30, 255)},
	{build = buildShadow, a = rgb(255, 35, 45), b = rgb(130, 0, 15)},
	{build = buildPlaytime, a = rgb(35, 110, 255), b = rgb(20, 60, 190), rank = 1},
	{build = buildCreator, a = rgb(110, 220, 255), b = rgb(240, 50, 200)},
	{build = buildRvr, a = rgb(150, 50, 255), b = rgb(90, 20, 180)},
	{build = buildDonator, a = rgb(255, 160, 40), b = rgb(255, 50, 10), rank = 1},
	{build = buildYear, a = rgb(255, 215, 80), b = rgb(255, 140, 20)},
	{build = buildRig, a = rgb(175, 45, 255), b = rgb(105, 15, 210), h = 164},
}
local current = 1

---------------- Bosh ustidagi tag ----------------
for _, name in ipairs({"TagPanelGui", "MyTag"}) do
	local old = playerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

local billboard = new("BillboardGui", {Name = "MyTag", AlwaysOnTop = true, ResetOnSpawn = false,
	LightInfluence = 0, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	SizeOffset = Vector2.new(0, 0.5)}, playerGui)

local live, liveRoot, liveScale
local humanoid

local function colorize(a, b)
	paint(live, a, b)
	paint(ui, a, b)
end

local function refresh()
	billboard.StudsOffsetWorldSpace = Vector3.new(0, tagHeight, 0)
	billboard.Enabled = tagOn
	if humanoid then
		humanoid.DisplayDistanceType = tagOn and Enum.HumanoidDisplayDistanceType.None
			or Enum.HumanoidDisplayDistanceType.Viewer
	end
end

local function onCharacter(char)
	humanoid = char:WaitForChild("Humanoid", 10)
	billboard.Adornee = char:WaitForChild("Head", 10)
	refresh()
end

---------------- Panel ----------------
local gui = new("ScreenGui", {Name = "TagPanelGui", ResetOnSpawn = false, DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)

local icon = new("TextButton", {Size = UDim2.fromOffset(64, 64), Position = UDim2.new(0, 46, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = DARK, Text = "", AutoButtonColor = false}, gui)
corner(icon, 32)
local iconStroke = neon(icon, 4)
label(icon, 6, 15, 52, 18, "TAG", 17, Enum.Font.GothamBlack)
label(icon, 4, 33, 56, 13, "PANEL", 11)
for _, x in ipairs({23, 32, 41}) do table.insert(ui.solids, shape(icon, x, 54, 7, 7, 45, WHITE)) end
TweenService:Create(new("UIScale", {}, icon),
	TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Scale = 1.08}):Play()

local panel = box(gui, 0, 0, 300, 408, DARK, 20)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Visible, panel.Active = false, true
local panelStroke = neon(panel, 3)
local panelScale = new("UIScale", {}, panel)

local header = box(panel, 0, 0, 300, 46, DARK, 20)
header.Active = true
label(header, 40, 5, 220, 22, "TAG PANEL", 19, Enum.Font.GothamBlack)
label(header, 40, 28, 220, 13, "by erkinov", 11)

local function button(parent, x, y, w, h, text)
	local b = new("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = rgb(30, 16, 62), Text = text, TextColor3 = WHITE,
		TextSize = 14, Font = Enum.Font.GothamBold}, parent)
	corner(b, 10)
	neon(b, 1.5)
	return b
end

local close = button(header, 260, 9, 30, 30, "X")

-- Titul tanlash (ikkita rasm yonma-yon)
local thumbs, cards = {}, {}
local showPicker -- pastda yoziladi

local function select(i)
	current = i
	if liveRoot then liveRoot:Destroy() end
	live = newSkin()
	liveRoot, liveScale = canvas(billboard, styles[i].h)
	styles[i].build(liveRoot, live)
	if live.update then live.update(styles[i].rank) end
	liveScale.Scale = tagWidth / 492
	billboard.Size = UDim2.fromScale(tagWidth / PX_PER_STUD,
		tagWidth / PX_PER_STUD * (styles[i].h or 136) / 492)
	colorize(styles[i].a, styles[i].b)
	for n, card in ipairs(cards) do
		card.BackgroundTransparency = n == i and 0 or 0.85
	end
	showPicker()
end

for i, st in ipairs(styles) do
	-- 2 tadan ko'p bo'lsa yon tomonga suriladi
	if i == 1 then
		new("ScrollingFrame", {Name = "List", Position = UDim2.fromOffset(12, 52),
			Size = UDim2.fromOffset(276, 80), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.X,
			CanvasSize = UDim2.fromOffset(#styles * 141 - 6, 0)}, panel)
	end
	local card = new("TextButton", {Position = UDim2.fromOffset((i - 1) * 141 + 1, 4),
		Size = UDim2.fromOffset(133, 68), BackgroundColor3 = rgb(55, 40, 100),
		Text = "", AutoButtonColor = false}, panel.List)
	corner(card, 10)
	local skin = newSkin()
	local root, scale = canvas(card, st.h)
	st.build(root, skin)
	scale.Scale = 127 / 492
	paint(skin, st.a, st.b)
	cards[i], thumbs[i] = card, skin
	card.Activated:Connect(function() select(i) end)
end

local function input(y, placeholder, text, maxLen, key, onChange)
	local t = new("TextBox", {Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(276, 32),
		BackgroundColor3 = rgb(24, 12, 52), Text = text, PlaceholderText = placeholder,
		TextColor3 = WHITE, TextSize = 14, Font = Enum.Font.GothamMedium,
		ClearTextOnFocus = false}, panel)
	corner(t, 10)
	neon(t, 1.5)
	t:GetPropertyChangedSignal("Text"):Connect(function()
		local len = utf8.len(t.Text)
		if len and len > maxLen then
			t.Text = string.sub(t.Text, 1, utf8.offset(t.Text, maxLen + 1) - 1)
			return
		end
		onChange(t.Text)
		if live[key] then live[key].Text = t.Text end
		for _, s in ipairs(thumbs) do
			if s[key] then s[key].Text = t.Text end
		end
	end)
end

input(140, "Nik yozing...", nick, 20, "nick", function(v) nick = v end)
input(178, "Pastki yozuv (1-titul)...", subText, 18, "sub", function(v) subText = v end)

local pickTitle = label(panel, 12, 217, 276, 16, "O'rin tanlang", 13)
local rankButtons = {}

-- TOP 1..5 tugmalari
for r = 1, 5 do
	local b = button(panel, 17 + (r - 1) * 54, 240, 50, 28, "TOP " .. r)
	b.TextSize = 12
	rankButtons[r] = b
	b.Activated:Connect(function()
		styles[current].rank = r
		live.update(r)
		thumbs[current].update(r)
		showPicker()
	end)
end

local lower -- TOP tugmalaridan pastdagi elementlar
showPicker = function()
	local rank = styles[current].rank
	if not lower then
		lower = {}
		for _, o in ipairs(panel:GetChildren()) do
			if o:IsA("GuiObject") and o.Position.Y.Offset >= 278 then lower[o] = o.Position end
		end
	end
	-- TOP kerak bo'lmasa panel qisqaradi
	local shift = rank and 0 or -61
	for o, p in pairs(lower) do o.Position = p + UDim2.fromOffset(0, shift) end
	panel.Size = UDim2.fromOffset(300, 408 + shift)
	pickTitle.Visible = rank ~= nil
	for r, b in ipairs(rankButtons) do
		b.Visible = rank ~= nil
		b.BackgroundColor3 = r == rank and rgb(120, 70, 220) or rgb(30, 16, 62)
	end
end

local function stepper(y, title, onStep)
	label(panel, 66, y + 7, 168, 16, title, 14)
	button(panel, 12, y, 46, 30, "-").Activated:Connect(function() onStep(-1); refresh() end)
	button(panel, 242, y, 46, 30, "+").Activated:Connect(function() onStep(1); refresh() end)
end
stepper(278, "Balandlik", function(d) tagHeight = math.clamp(tagHeight + d * 0.2, 0.7, 4) end)
stepper(314, "Kattalik", function(d) tagWidth = math.clamp(tagWidth + d * 10, 110, 300) end)

local toggle = button(panel, 12, 352, 276, 32, "TAG: YOQILGAN")
toggle.Activated:Connect(function()
	tagOn = not tagOn
	toggle.Text = tagOn and "TAG: YOQILGAN" or "TAG: O'CHIRILGAN"
	refresh()
end)
label(panel, 40, 389, 220, 13, "by erkinov", 11)

---------------- Ochish / yopish / surish ----------------
local opened = false
local function setOpen(state)
	opened = state
	local fit = math.min(1, (workspace.CurrentCamera.ViewportSize.Y - 70) / 408)
	if state then
		panel.Visible = true
		panelScale.Scale = fit * 0.6
		TweenService:Create(panelScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = fit}):Play()
	else
		local t = TweenService:Create(panelScale, TweenInfo.new(0.18), {Scale = 0})
		t:Play()
		t.Completed:Once(function()
			if not opened then panel.Visible = false end
		end)
	end
end

local function draggable(handle, target, onClick)
	handle.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch
			and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local start, pos, moved = i.Position, target.Position, false
		local move, stop
		move = UIS.InputChanged:Connect(function(m)
			if m ~= i and m.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			local d = m.Position - start
			if d.Magnitude > 8 then moved = true end
			if moved then
				target.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
			end
		end)
		stop = UIS.InputEnded:Connect(function(e)
			if e ~= i and e.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			move:Disconnect()
			stop:Disconnect()
			if not moved and onClick then onClick() end
		end)
	end)
end
draggable(icon, icon, function() setOpen(not opened) end)
draggable(header, panel)
close.Activated:Connect(function() setOpen(false) end)

---------------- AURA yozuvini yashirish ----------------
local hidden = {}
local function hideNames()
	local char = player.Character
	if not tagOn then
		for o in pairs(hidden) do o.Enabled = true end
		table.clear(hidden)
		return
	end
	if not char then return end
	for _, place in ipairs({char, playerGui}) do
		for _, o in ipairs(place:GetDescendants()) do
			if o:IsA("BillboardGui") and o ~= billboard and o.Enabled then
				local a = o.Adornee or o.Parent
				if a and a:IsDescendantOf(char) then
					o.Enabled = false
					hidden[o] = true
				end
			end
		end
	end
end

---------------- Yangi yil: yozuv va qor ----------------
local banner = box(panel, 0, -38, 300, 32, DARK, 16)
neon(banner, 2)
label(banner, 10, 7, 280, 18, "❄ YANGI YILINGIZ BILAN ❄", 15, Enum.Font.GothamBlack).TextColor3 = rgb(180, 230, 255)

local sky = new("Frame", {Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12),
	BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 10}, panel)
local rng = Random.new()
local flakes = {}
for i = 1, 20 do
	local s = rng:NextInteger(3, 6)
	local f = box(sky, 0, 0, s, s, WHITE, s)
	f.BackgroundTransparency = 0.3
	flakes[i] = {ui = f, x = rng:NextNumber(), y = rng:NextNumber(), speed = 0.04 + s * 0.015}
end

---------------- Ishga tushirish ----------------
select(current)
refresh()
player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter, player.Character) end

local nameTimer = 0
local loop
loop = RunService.RenderStepped:Connect(function(dt)
	if not gui.Parent then loop:Disconnect() return end
	local t = os.clock()
	iconStroke.Rotation = (t * 120) % 360

	-- tag odamga yopishib turadi: o'lchami studda, uzoqlashsa o'zi kichrayadi
	local head = billboard.Adornee
	if tagOn and head then
		local dist = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
		billboard.Enabled = dist < hideDistance
		local w = tagWidth / PX_PER_STUD
		billboard.Size = UDim2.fromScale(w, w * (styles[current].h or 136) / 492)
		if billboard.AbsoluteSize.X > 0 then
			liveScale.Scale = billboard.AbsoluteSize.X / 492
		end
	end

	if live.anim then live.anim(t) end

	nameTimer += dt
	if nameTimer > 0.5 then
		nameTimer = 0
		hideNames()
	end

	if not panel.Visible then return end
	panelStroke.Rotation = (t * 60) % 360
	for _, f in ipairs(flakes) do
		f.y = (f.y + f.speed * dt) % 1
		f.ui.Position = UDim2.fromScale(f.x, f.y)
	end
end)
