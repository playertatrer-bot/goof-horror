local SOURCE_URL = "https://raw.githubusercontent.com/playertatrer-bot/goof-horror/main/goof.lua"
local SOURCE_FILE = "PhantomGoofHub.lua"
local SAVE_FILE = "PhantomGoofHub.json"
if not game:IsLoaded() then game.Loaded:Wait() end
local genv = (getgenv and getgenv()) or _G
if genv.PhantomGoof and genv.PhantomGoof.Unload then pcall(genv.PhantomGoof.Unload) end
local RESUME = genv.PhantomGoofResume == true
genv.PhantomGoofResume = nil
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local LP = Players.LocalPlayer
local GAME = {
	lobby = 115294138309655,
	main = 124370608654419,
	two = 122257432108029,
	ladder = Vector3.new(600, -1.4, 384),
	trap = Vector3.new(600, 45.5, 824),
	swing = 1.1,
	drawer = 3.2,
	land = 0.25,
	sure = "Room129",
	shot = {{30, 50}, {18, 30}},
	stun = 36,
	shotGap = 0.25,
	breath = {0.9, 0.75},
	sees = 78,
}
local MAIN = game.PlaceId == GAME.main
local LOBBY = game.PlaceId == GAME.lobby
local TWO = game.PlaceId == GAME.two
local INGAME = MAIN or TWO
local HIM = TWO and "Quacker" or "Gofan"
GAME.low = TWO and -1 or 0
local THEMES = {
	{name = "Inferno", a = Color3.fromRGB(255, 72, 24), b = Color3.fromRGB(255, 196, 64)},
	{name = "Phantom", a = Color3.fromRGB(150, 88, 255), b = Color3.fromRGB(255, 92, 214)},
	{name = "Frost", a = Color3.fromRGB(56, 132, 255), b = Color3.fromRGB(110, 246, 255)},
	{name = "Toxic", a = Color3.fromRGB(48, 206, 104), b = Color3.fromRGB(216, 255, 92)},
}
local CATS = {
	{id = "Goof", key = "EspGoof", name = HIM, col = Color3.fromRGB(255, 62, 62)},
	{id = "Part", key = TWO and "EspFuse" or "EspPart", name = TWO and "Fuses, hammer" or "Gun parts", col = Color3.fromRGB(255, 214, 80)},
	{id = "Goal", key = TWO and "EspPlace" or "EspGoal", name = TWO and "Box, bench, wall" or "Bench, safe, lift", col = Color3.fromRGB(90, 226, 255)},
	{id = "Code", key = "EspCode", hotel = true, name = "Safe code", col = Color3.fromRGB(255, 130, 220)},
	{id = "Player", key = "EspPlayer", name = "Players", col = Color3.fromRGB(110, 170, 255)},
	{id = "Drawer", key = "EspSpots", hotel = true, name = "Drawers to check", col = Color3.fromRGB(255, 160, 90)},
	{id = "Hide", key = "EspHide", name = "Hiding spots", col = Color3.fromRGB(120, 236, 150)},
}
local CAT = {}
for _, c in ipairs(CATS) do CAT[c.id] = c end
local DEFAULTS = {
	AutoWin = false, AutoParts = false, AutoSafe = false, AutoBench = false, AutoShoot = false, AutoEscape = false,
	Chapter = 1,
	After = 1, Join = 1, CGoofs = 1, CSpeed = 1, CHear = 1, CHide = true,
	Guard = true, GuardDist = 55, GuardNear = false, AutoTaser = true, AutoBreath = true,
	Alerts = true, AlertSound = true, AlertEdge = true, AlertBuzz = true,
	Esp = true, EspGoof = true, EspPart = true, EspGoal = true, EspCode = true, EspPlayer = true, EspSpots = true, EspHide = false, EspFuse = true, EspPlace = true,
	EspGlow = true, EspLine = false, EspRange = 400, EspText = 13,
	Mini = true, MiniX = 14, MiniY = 64,
	Stamina = true, Speed = false, SpeedAmt = 30, Noclip = false, Fly = false, FlyAmt = 45, Jump = false, Third = false, ThirdAmt = 10, Instant = false,
	Bright = false, NoShake = false, NoGrain = false, Fov = false, FovAmt = 90,
	AntiAfk = true, Reload = true, UiScale = 100, Theme = 1, Language = "auto", Wins = 0, Slot = 0, People = 0, End1 = "", End2 = "",
}
local KEEP = {Wins = true, Slot = true, People = true, End1 = true, End2 = true}
local ONLY_RESUME = {AutoWin = true, AutoParts = true, AutoSafe = true, AutoBench = true, AutoShoot = true, AutoEscape = true, Join = true, Fly = true, Noclip = true}
local S = {}
for k, v in pairs(DEFAULTS) do S[k] = v end
pcall(function()
	if isfile and isfile(SAVE_FILE) then
		for k, v in pairs(HttpService:JSONDecode(readfile(SAVE_FILE))) do
			if type(DEFAULTS[k]) == type(v) and (RESUME or not ONLY_RESUME[k]) then S[k] = v end
		end
	end
end)
local Hub = {}
genv.PhantomGoof = Hub
local alive = true
local conns, steps, undo = {}, {}, {}
local born = os.clock()
local function bind(sig, fn)
	local c = sig:Connect(function(...)
		pcall(fn, ...)
	end)
	conns[#conns + 1] = c
	return c
end
local function every(dt, fn)
	task.spawn(function()
		while alive do
			pcall(fn)
			task.wait(dt)
		end
	end)
end
local function renderStep(name, pri, fn)
	RunService:BindToRenderStep(name, pri, function(dt)
		pcall(fn, dt)
	end)
	steps[#steps + 1] = name
end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function root() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function isHidden() return LP:GetAttribute("Hiding") == true end
local function isAlive()
	local h = hum()
	return h ~= nil and h.Health > 0 and root() ~= nil and not LP:GetAttribute("Spectating")
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function worldPos(i)
	if i:IsA("Attachment") then return i.WorldPosition end
	if i:IsA("BasePart") then return i.Position end
	if i:IsA("Model") then return i:GetPivot().Position end
end
local function find(from, ...)
	for _, n in ipairs({...}) do
		if not from then return nil end
		from = from:FindFirstChild(n)
	end
	return from
end
local function waitFor(fn, secs)
	local t = os.clock()
	while alive and os.clock() - t < secs do
		if fn() then return true end
		task.wait(0.03)
	end
	return fn() and true or false
end
local function settle() return math.clamp(LP:GetNetworkPing() * 2 + 0.15, 0.28, 0.6) end
local ctl, hooks, saveAt = {}, {}, nil
local function setS(key, v)
	if S[key] == v then return end
	S[key] = v
	for _, f in ipairs(ctl[key] or {}) do task.spawn(f, v) end
	if hooks[key] then
		pcall(hooks[key], v)
	end
	saveAt = os.clock() + 0.6
end
local function onSetting(key, fn)
	ctl[key] = ctl[key] or {}
	table.insert(ctl[key], fn)
	fn(S[key])
end
local function save() if writefile then pcall(function() writefile(SAVE_FILE, HttpService:JSONEncode(S)) end) end end
every(0.4, function()
	if saveAt and os.clock() > saveAt then
		saveAt = nil
		save()
	end
end)
local Lang = {now = "en", words = {}, forms = {}, memo = {}, kept = 0, shown = {}, count = 0, file = "PhantomGoofWords.json", id = "5edda61828", names = {
	{"en", "English"}, {"es", "Español"}, {"pt", "Português (Brasil)"}, {"fr", "Français"}, {"de", "Deutsch"}, {"it", "Italiano"}, {"nl", "Nederlands"},
	{"pl", "Polski"}, {"tr", "Türkçe"}, {"ru", "Русский"}, {"uk", "Українська"}, {"ar", "العربية"}, {"hi", "हिन्दी"}, {"id", "Bahasa Indonesia"},
	{"fil", "Filipino"}, {"vi", "Tiếng Việt"}, {"th", "ไทย"}, {"ja", "日本語"}, {"ko", "한국어"}, {"zh", "简体中文"}, {"tw", "繁體中文"}}}
local function T(s)
	if Lang.now == "en" then return s end
	if Lang.memo[s] then return Lang.memo[s] end
	local got, nums, i = Lang.words[s], {}, 0
	if not got then
		local form = Lang.words[(s:gsub("%d+%.?%d*", function(n) nums[#nums + 1] = n return "#" end))]
		if form then got = form:gsub("#", function() i = i + 1 return nums[i] end) end
	end
	for _, f in ipairs(got and {} or Lang.forms) do
		local parts = {s:match(f.find)}
		if parts[1] then
			got = f.show:gsub("[#{]}?", function(m)
				i = i + 1
				if m == "#" then return parts[i] end
				return (parts[i]:gsub("[^,]+", function(w) local gap, word = w:match("^(%s*)(.*)$") return gap .. T(word) end))
			end)
			break
		end
	end
	Lang.kept = Lang.kept + 1
	if Lang.kept > 500 then Lang.memo, Lang.kept = {}, 0 end
	Lang.memo[s] = got or s
	return got or s
end
local function put(o, text)
	if Lang.shown[o] == text then return end
	if not Lang.shown[o] then
		Lang.count = Lang.count + 1
		if Lang.count % 200 == 0 then for x in pairs(Lang.shown) do if not x.Parent then Lang.shown[x] = nil end end end
	end
	Lang.shown[o] = text
	o.Text = T(text)
end
function Lang.use(code, words)
	Lang.now, Lang.words, Lang.forms, Lang.memo, Lang.kept = code, words, {}, {}, 0
	for text, show in pairs(words) do
		if text:find("{}", 1, true) then
			local find = text:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%0"):gsub("{}", "(.-)"):gsub("#", "(%%d+%%.?%%d*)")
			table.insert(Lang.forms, {find = "^" .. find .. "$", show = show, len = #text})
		end
	end
	table.sort(Lang.forms, function(a, b) return a.len > b.len end)
	for o, text in pairs(Lang.shown) do o.Text = T(text) end
end
function Lang.wanted()
	if S.Language ~= "auto" then return S.Language end
	local id = game:GetService("LocalizationService").RobloxLocaleId:lower()
	if id:find("^zh") then return (id:find("tw") or id:find("hk") or id:find("hant")) and "tw" or "zh" end
	id = id:match("^%a+")
	if id == "tl" then id = "fil" end
	for _, n in ipairs(Lang.names) do if n[1] == id then return id end end
	return "en"
end
function Lang.load()
	if Lang.all then return Lang.all end
	local ok, data = pcall(function()
		local url = SOURCE_URL:gsub("[^/]+$", "languages.json")
		return HttpService:JSONDecode(url ~= "" and game:HttpGet(url) or readfile("PhantomGoofLanguages.json"))
	end)
	if ok and type(data) == "table" and data.texts then
		Lang.all = data
		return data
	end
end
pcall(function()
	local code = Lang.wanted()
	if code == "en" or not isfile(Lang.file) then return end
	local d = HttpService:JSONDecode(readfile(Lang.file))
	if d.code ~= code then return end
	Lang.use(code, d.words)
	Lang.fresh = d.id == Lang.id
end)
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local RED, GREEN, GOLD = Color3.fromRGB(255, 62, 62), Color3.fromRGB(110, 232, 150), Color3.fromRGB(255, 214, 80)
local C, tinted = {}, {}
local function applyTheme(i)
	local t = THEMES[i] or THEMES[1]
	C.a, C.b = t.a, t.b
	C.bg = BLACK:Lerp(t.a, 0.05)
	C.bg2 = BLACK:Lerp(t.a, 0.17)
	C.card = BLACK:Lerp(t.a:Lerp(WHITE, 0.2), 0.21)
	C.line = BLACK:Lerp(t.a:Lerp(WHITE, 0.2), 0.62)
	C.off = BLACK:Lerp(t.a:Lerp(WHITE, 0.2), 0.33)
	C.text = WHITE:Lerp(t.b, 0.07)
	C.sub = WHITE:Lerp(t.a, 0.26):Lerp(BLACK, 0.2)
	C.seq = ColorSequence.new(t.a, t.b)
	for _, f in ipairs(tinted) do f() end
end
applyTheme(S.Theme)
local function tint(o, prop, key)
	local function f() o[prop] = C[key] end
	f()
	tinted[#tinted + 1] = f
	return o
end
local F = {black = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold, med = Enum.Font.GothamMedium}
local CENTER = Enum.TextXAlignment.Center
local function new(class, props, kids)
	local o, parent = Instance.new(class), nil
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v
		elseif type(v) == "string" and C[v] and k:find("Color") then tint(o, k, v)
		else o[k] = v end
	end
	for _, k in ipairs(kids or {}) do k.Parent = o end
	if parent then o.Parent = parent end
	return o
end
local function corner(r) return new("UICorner", {CornerRadius = UDim.new(0, r)}) end
local function stroke(col, th, tr)
	return new("UIStroke", {Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function accent(rot) return new("UIGradient", {Rotation = rot or 0, Color = "seq"}) end
local function label(parent, props)
	local o = new("TextLabel", {
		BackgroundTransparency = 1, Font = F.med, TextSize = 13, Text = "",
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
	})
	if props.TextColor3 == nil then props.TextColor3 = "text" end
	for k, v in pairs(props) do
		if k == "TextColor3" and type(v) == "string" then tint(o, k, v) elseif k == "Text" then put(o, v) else o[k] = v end
	end
	o.Parent = parent
	return o
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
local host = (gethui and gethui()) or game:GetService("CoreGui")
for _, n in ipairs({"PhantomGoofUI", "PhantomGoofFx", "PhantomGoofEsp"}) do
	local o = host:FindFirstChild(n)
	if o then o:Destroy() end
end
local gui = new("ScreenGui", {Name = "PhantomGoofUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = host})
local fxGui = new("ScreenGui", {Name = "PhantomGoofFx", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 900, Parent = host})
local espBox = new("Folder", {Name = "PhantomGoofEsp", Parent = host})
local scales = {}
local function fit()
	local vp = workspace.CurrentCamera.ViewportSize
	return math.clamp(math.min(vp.X / 832, vp.Y / 440), 0.65, 1.5) * S.UiScale / 100
end
local function scaled(parent)
	local s = new("UIScale", {Scale = fit(), Parent = parent})
	scales[#scales + 1] = s
	return s
end
local sounds = {}
local function play(name, vol, pitch)
	local s = sounds[name]
	if not s then
		s = new("Sound", {SoundId = "rbxasset://sounds/" .. name, Parent = gui})
		s:SetAttribute("IgnoreMute", true)
		sounds[name] = s
	end
	s.Volume, s.PlaybackSpeed = vol or 0.4, pitch or 1
	SoundService:PlayLocalSound(s)
end
local buzzer
local function buzz()
	if not S.AlertBuzz then return end
	pcall(function()
		buzzer = buzzer or new("HapticEffect", {Type = Enum.HapticEffectType.GameplayExplosion, Parent = workspace})
		buzzer:Play()
	end)
end
local function draggable(handle, target, onTap, onDrop)
	bind(handle.InputBegan, function(i)
		if not isPress(i) then return end
		local from, start, moved, c1, c2 = i.Position, target.Position, false, nil, nil
		local function same(j) return j == i or (i.UserInputType == Enum.UserInputType.MouseButton1 and (j.UserInputType == Enum.UserInputType.MouseMovement or j.UserInputType == Enum.UserInputType.MouseButton1)) end
		c1 = UIS.InputChanged:Connect(function(j)
			if not same(j) then return end
			local d = j.Position - from
			if d.Magnitude > 7 then moved = true end
			if moved then
				local vp, sz, an = gui.AbsoluteSize, target.AbsoluteSize, target.AnchorPoint
				local x = math.clamp(start.X.Scale * vp.X + start.X.Offset + d.X, sz.X * an.X - sz.X * 0.5, vp.X - sz.X * (1 - an.X) + sz.X * 0.5)
				local y = math.clamp(start.Y.Scale * vp.Y + start.Y.Offset + d.Y, sz.Y * an.Y, vp.Y - sz.Y * (1 - an.Y) + sz.Y * 0.6)
				tween(target, 0.09, {Position = UDim2.fromOffset(x, y)}, Enum.EasingStyle.Quad)
			end
		end)
		c2 = UIS.InputEnded:Connect(function(j)
			if not same(j) then return end
			c1:Disconnect()
			c2:Disconnect()
			if not moved and onTap then onTap() end
			if moved and onDrop then task.delay(0.1, onDrop) end
		end)
	end)
end
local stack = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(344, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 50, Parent = gui,
}, {new("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder})})
scaled(stack)
local toasts, toastN = {}, 0
local function toast(msg, col)
	if not alive then return end
	toastN = toastN + 1
	local hold = new("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = 100 + toastN, Parent = stack})
	local pill = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.bg2, BackgroundTransparency = 0.08, Parent = hold,
	}, {corner(14), stroke(col or C.a, 1.2, 0.25), new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14)}),
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8)})})
	new("Frame", {Size = UDim2.fromOffset(7, 7), BackgroundColor3 = col or C.a, Parent = pill}, {corner(4)})
	label(pill, {Text = msg, TextSize = 12, Font = F.bold, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), TextColor3 = C.text})
	local sc = new("UIScale", {Scale = 0.6, Parent = pill})
	tween(hold, 0.25, {Size = UDim2.new(1, 0, 0, 28)})
	tween(sc, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
	local function close()
		if not hold.Parent or hold:GetAttribute("bye") then return end
		hold:SetAttribute("bye", true)
		tween(sc, 0.18, {Scale = 0}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(hold, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
		task.delay(0.26, function() hold:Destroy() end)
	end
	table.insert(toasts, close)
	if #toasts > 3 then table.remove(toasts, 1)() end
	task.delay(2.8, close)
end
local Banner = {on = false}
do
	local hold = new("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = 1, Visible = false, Parent = stack})
	local box = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 52), BackgroundColor3 = WHITE, Parent = hold},
		{corner(16), new("UIGradient", {Rotation = 20, Color = ColorSequence.new(Color3.fromRGB(110, 14, 14), Color3.fromRGB(24, 6, 8))})})
	local edge = stroke(RED, 2, 0.1)
	edge.Parent = box
	local sc = new("UIScale", {Scale = 0.6, Parent = box})
	local disc = new("Frame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = RED, BackgroundTransparency = 0.7, Parent = box}, {corner(18)})
	label(disc, {Size = UDim2.fromScale(1, 1), TextSize = 20, Text = "👹", TextXAlignment = CENTER})
	Banner.title = label(box, {Position = UDim2.fromOffset(53, 7), Size = UDim2.fromOffset(222, 20), Font = F.black, TextSize = 15, TextColor3 = WHITE})
	Banner.sub = label(box, {Position = UDim2.fromOffset(53, 27), Size = UDim2.fromOffset(222, 15), TextSize = 12, TextColor3 = Color3.fromRGB(255, 214, 206)})
	local arrow = label(box, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -25, 0.5, 0), Size = UDim2.fromOffset(26, 26), Text = "▲", TextSize = 19, TextColor3 = RED, TextXAlignment = CENTER})
	Banner.edge = edge
	function Banner.show(title, sub, pos)
		put(Banner.title, title)
		put(Banner.sub, sub)
		local rel = workspace.CurrentCamera.CFrame:PointToObjectSpace(pos)
		arrow.Rotation = math.deg(math.atan2(rel.X, -rel.Z))
		if Banner.on then return end
		Banner.on = true
		hold.Visible = true
		sc.Scale = 0.6
		tween(hold, 0.25, {Size = UDim2.new(1, 0, 0, 52)})
		tween(sc, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
	end
	function Banner.hide()
		if not Banner.on then return end
		Banner.on = false
		tween(sc, 0.2, {Scale = 0.4}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(hold, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
		task.delay(0.21, function() if not Banner.on then hold.Visible = false end end)
	end
end
local Status = {}
do
	local hold = new("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 2, Visible = false, Parent = stack})
	local pill = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = "bg2", BackgroundTransparency = 0.05, Parent = hold},
		{corner(16), stroke("a", 1.5, 0.1), new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 5)}),
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)})})
	label(pill, {Text = "🔥", TextSize = 14, Size = UDim2.fromOffset(18, 32), LayoutOrder = 1})
	local text = label(pill, {TextSize = 12, Font = F.bold, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2})
	local stop = new("TextButton", {Size = UDim2.fromOffset(52, 24), BackgroundColor3 = RED, Font = F.bold, TextSize = 11, TextColor3 = WHITE, LayoutOrder = 3, Parent = pill}, {corner(12)})
	put(stop, "STOP")
	bind(stop.Activated, function() if Status.cancel then Status.cancel() end end)
	function Status.set(msg, cancel)
		hold.Visible = msg ~= nil
		if not msg then return end
		Status.cancel = cancel
		put(text, msg)
	end
end
local edges = {}
for i, e in ipairs({{0, 0, 1, 0.24, 90}, {0, 0.76, 1, 0.24, 270}, {0, 0, 0.16, 1, 0}, {0.84, 0, 0.16, 1, 180}}) do
	edges[i] = new("Frame", {Position = UDim2.fromScale(e[1], e[2]), Size = UDim2.fromScale(e[3], e[4]), BackgroundColor3 = RED, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = fxGui},
		{new("UIGradient", {Rotation = e[5], Transparency = NumberSequence.new(0, 1)})})
end
local Goofs = {}
local CALM = {Dance = true, Cower = true, Jumpscare = true}
local function readGoofs()
	table.clear(Goofs)
	local folder = workspace:FindFirstChild("Monster")
	if not folder then return end
	local me = root()
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("Model") and m.Name:sub(1, 5) == "Gofan" then
			local r, st = m:FindFirstChild("HumanoidRootPart"), m:GetAttribute("State")
			if r and st ~= "Dead" then
				Goofs[#Goofs + 1] = {
					m = m, root = r, pos = r.Position, state = st, awake = m:GetAttribute("AIReady") == true,
					mine = m:GetAttribute("ChaseTarget") == LP.UserId, stunned = m:GetAttribute("Stunned") == true,
					dist = me and (r.Position - me.Position).Magnitude or 9999,
				}
			end
		end
	end
	table.sort(Goofs, function(a, b) return a.dist < b.dist end)
end
local function clearOf(pos, except, all)
	local best = 9999
	for _, g in ipairs(Goofs) do
		if (g.awake or all) and g.m ~= except then best = math.min(best, (g.pos - pos).Magnitude) end
	end
	return best
end
local WORDS = {Patrol = "patrolling", Investigate = "heard something", Search = "searching", Chase = "chasing", Stunned = "stunned", Dance = "dancing", Jumpscare = "got someone", Enraged = "enraged", Cower = "scared", Grab = "grabbing", Loom = "standing over you", ArmSend = "sending his arm"}
local function solid(...)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide = true
	rp.FilterDescendantsInstances = {LP.Character, workspace:FindFirstChild("ClimbBlockers"), workspace:FindFirstChild("Monster"), ...}
	return rp
end
local function floorAt(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -12, 0), solid())
	return hit and hit.Position.Y
end
local function lift()
	local h, r = hum(), root()
	return h.HipHeight + r.Size.Y / 2
end
local function fits(p)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = {LP.Character}
	op.RespectCanCollide = true
	return #workspace:GetPartBoundsInBox(CFrame.new(p.X, 6, p.Z), Vector3.new(2.2, 4, 2.2), op) == 0
end
local Stay = {}
function Stay.on(p, look)
	local r = root()
	if not r then return false end
	local at = Vector3.new(p.X, 1 + lift(), p.Z)
	local to = look and Vector3.new(look.X, at.Y, look.Z)
	Stay.cf = to and (to - at).Magnitude > 0.1 and CFrame.lookAt(at, to) or CFrame.new(at) * r.CFrame.Rotation
	r.CFrame = Stay.cf
	r.AssemblyLinearVelocity = Vector3.zero
	return true
end
function Stay.put(v)
	Stay.cf = CFrame.new(v)
	local r = root()
	if r then r.CFrame, r.AssemblyLinearVelocity = Stay.cf, Vector3.zero end
end
function Stay.off() Stay.cf = nil end
if INGAME then
	bind(RunService.Heartbeat, function()
		local r = Stay.cf and root()
		if not r then return end
		r.CFrame = Stay.cf
		r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	end)
end
local function go(p, look)
	local r = root()
	if not r then return false end
	Stay.off()
	local at = Vector3.new(p.X, (floorAt(p.X, p.Z) or 1) + lift(), p.Z)
	local to = look and Vector3.new(look.X, at.Y, look.Z)
	r.CFrame = to and (to - at).Magnitude > 0.1 and CFrame.lookAt(at, to) or CFrame.new(at) * r.CFrame.Rotation
	r.AssemblyLinearVelocity = Vector3.zero
	return true
end
local function face(pos)
	local cam = workspace.CurrentCamera
	cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos)
end
local function standNear(target, radii)
	local best, bs
	for _, rad in ipairs(radii or {3, 4, 5, 6}) do
		for a = 0, 345, 15 do
			local p = target + Vector3.new(math.cos(math.rad(a)) * rad, 0, math.sin(math.rad(a)) * rad)
			local y = fits(p) and floorAt(p.X, p.Z)
			if y and y > GAME.low and y < 3 then
				local eye = Vector3.new(p.X, 7, p.Z)
				local hit = workspace:Raycast(eye, target - eye, solid())
				local s = rad + ((not hit or (hit.Position - target).Magnitude < 1.6) and 0 or 20)
				if not bs or s < bs then best, bs = p, s end
			end
		end
		if bs and bs < 20 then break end
	end
	return best, bs
end
local World = {drawers = {}, spots = {}, hides = {}, rooms = 0}
local Fire = {}
if INGAME then
	Fire.gofan = ReplicatedStorage:WaitForChild("GofanRemotes", 30)
	Fire.gun = ReplicatedStorage:WaitForChild("GunRemotes", 30)
	Fire.taser = ReplicatedStorage:WaitForChild("TaserRemotes", 30)
	Fire.lives = ReplicatedStorage:WaitForChild("LivesRemotes", 30)
end
local function above(i, stop)
	while i and i.Parent and i.Parent ~= stop do i = i.Parent end
	return i
end
function World.scan()
	local halls = workspace:FindFirstChild("HotelHallways")
	local rooms, doors = find(halls, "Rooms"), find(halls, "Doors")
	if not rooms or not doors then return end
	local drawers, hides, spots, seen, old = {}, {}, {}, {}, {}
	for _, d in ipairs(World.drawers) do old[d.p] = d end
	for _, room in ipairs(rooms:GetChildren()) do
		for _, p in ipairs(room:GetDescendants()) do
			if p:IsA("ProximityPrompt") and p.Parent then
				if p:GetAttribute("SearchSpot") or p.Parent.Name == "Clicker" then
					drawers[#drawers + 1] = old[p] or {p = p, room = room, pos = worldPos(p.Parent), furn = above(p, room), fails = 0}
				elseif p.Name == "HidePrompt" then
					local at = worldPos(p.Parent)
					local key = ("%d %d"):format(at.X, at.Z)
					if not seen[key] then
						seen[key] = true
						hides[#hides + 1] = {p = p, where = (room.Name:gsub("Room", "Room ")), pos = at, kind = p.ObjectText}
					end
				end
			end
		end
	end
	for _, d in ipairs(doors:GetChildren()) do
		local an = d:FindFirstChild("PromptAnchors", true)
		local hall, inside = find(an, "HallSide"), find(an, "RoomSide")
		if hall and inside then
			local out = flat(hall.Position - inside.Position)
			local p = hall.Position + out.Unit * 3
			if fits(p) then spots[#spots + 1] = p end
		end
	end
	World.drawers, World.hides, World.spots, World.rooms = drawers, hides, spots, #rooms:GetChildren()
end
if MAIN then
	every(0.4, function()
		local rooms, age = find(workspace, "HotelHallways", "Rooms"), os.clock() - born
		if not rooms or not root() or os.clock() < (World.again or 0) then return end
		if age < 15 or World.rooms ~= #rooms:GetChildren() or #World.drawers == 0 or #World.spots < 10 then
			World.again = os.clock() + (age < 5 and 0.3 or 1.3)
			World.scan()
		end
	end)
end
function World.bench() return find(workspace, "HotelLobby", "CraftingBench") end
function World.benchPrompt() return find(World.bench(), "PromptHolder", "ProximityPrompt") end
function World.safePrompt() return find(workspace, "HotelLobby", "Reception", "FrontDeskSafe", "Body", "SafePromptAttachment", "SafePrompt") end
function World.lift()
	if not World.zone or not World.zone.Parent then
		local e = find(workspace, "HotelLobby", "Elevators")
		World.zone = e and e:FindFirstChild("EscapeZone", true)
	end
	return World.zone
end
function World.wall()
	if World.codeWall and World.codeWall.Parent then return World.codeWall end
	World.codeWall = workspace:FindFirstChild("SafeCodeWriting")
	if not World.codeWall and os.clock() - (World.lookedAt or -9) > 4 then
		World.lookedAt = os.clock()
		World.codeWall = workspace:FindFirstChild("SafeCodeWriting", true)
	end
	return World.codeWall
end
function World.code()
	local known = workspace:GetAttribute("SafeCode")
	if known then return tostring(known) end
	local g = find(World.wall(), "SurfaceGui")
	if not g then return nil end
	local t = {}
	for _, l in ipairs(g:GetDescendants()) do if l:IsA("TextLabel") then t[#t + 1] = l end end
	table.sort(t, function(x, y) return x.Position.X.Scale < y.Position.X.Scale end)
	local s = ""
	for _, l in ipairs(t) do s = s .. l.Text end
	return s ~= "" and s or nil
end
function World.glows(d)
	local i = d.p.Parent
	while i and i ~= d.room do
		if i:FindFirstChild("PartHint") then return true end
		i = i.Parent
	end
	return false
end
function World.loose()
	local t = {}
	for _, m in ipairs(workspace:GetChildren()) do
		local name = m:GetAttribute("GunPart")
		local p = name and m:FindFirstChildWhichIsA("ProximityPrompt", true)
		if p and p.Enabled then t[#t + 1] = {name = name, p = p, pos = worldPos(p.Parent)} end
	end
	return t
end
function World.gunDrop()
	local g = workspace:FindFirstChild("DroppedGun")
	local p = g and g:FindFirstChildWhichIsA("ProximityPrompt", true)
	if p and p.Enabled then return {name = "gun", p = p, pos = worldPos(p.Parent)} end
end
function World.stand(d)
	if d.stand then return d.stand end
	local c = d.p.Parent
	local dir = flat(c.Position - d.furn:GetBoundingBox().Position)
	local best, bs
	for _, v in ipairs({c.CFrame.LookVector, -c.CFrame.LookVector, c.CFrame.RightVector, -c.CFrame.RightVector}) do
		v = flat(v)
		if v.Magnitude > 0.5 then
			v = v.Unit
			local hit = workspace:Raycast(Vector3.new(c.Position.X, 5, c.Position.Z), v * 6, solid(d.furn))
			local s = (hit and hit.Distance or 6) * 0.5 + (dir.Magnitude > 0.05 and v:Dot(dir.Unit) * 4 or 0)
			if not bs or s > bs then best, bs = v, s end
		end
	end
	d.stand = c.Position + best * GAME.drawer
	return d.stand
end
local PARTS = {"Barrel", "Slide", "Grip", "Trigger", "Bullets"}
if Fire.gun and Fire.gun:GetAttribute("Parts") then PARTS = string.split(Fire.gun:GetAttribute("Parts"), ",") end
function World.parts()
	local bench = World.bench()
	local o = {have = {}, mine = 0, missing = {}, onBench = 0, gunOut = bench ~= nil and bench:GetAttribute("GunOut") == true}
	for _, pl in ipairs(Players:GetPlayers()) do
		for part in (pl:GetAttribute("Carrying") or ""):gmatch("[^,]+") do
			o.have[part] = pl
			if pl == LP then o.mine = o.mine + 1 end
		end
	end
	for _, part in ipairs(PARTS) do
		if bench and bench:GetAttribute("Has_" .. part) then
			o.have[part] = true
			o.onBench = o.onBench + 1
		end
		if not o.have[part] then o.missing[#o.missing + 1] = part end
	end
	o.found = o.gunOut and #PARTS or #PARTS - #o.missing
	return o
end
local function isOpen(d) return d.p.Parent ~= nil and d.p.Enabled end
function World.hidden()
	local p = World.parts()
	if p.gunOut then return 0 end
	local n = 0
	for _, name in ipairs(p.missing) do if name ~= "Bullets" then n = n + 1 end end
	for _, l in ipairs(World.loose()) do if l.name ~= "Bullets" then n = n - 1 end end
	return n
end
function World.sure()
	if workspace:GetAttribute("Difficulty") == "Hard" then return nil end
	local run = workspace:GetAttribute("RunStartedAt")
	if World.sureRun and run ~= World.sureRun then World.sureGone, World.sureOpen = nil, nil end
	World.sureRun = run
	local open, all, first = 0, 0, nil
	for _, d in ipairs(World.drawers) do
		if d.room.Name == GAME.sure then
			all = all + 1
			if isOpen(d) then open, first = open + 1, first or d end
		end
	end
	local hidden = World.hidden()
	if World.sureOpen then
		if open < World.sureOpen and hidden < World.sureHidden then World.sureGone = true end
	elseif open < all and hidden < #PARTS - 1 then
		World.sureGone = true
	end
	World.sureOpen, World.sureHidden = open, hidden
	return not World.sureGone and hidden > 0 and first or nil
end
if MAIN then every(0.4, function() World.sureSpot = World.sure() end) end
local function tool(name)
	for _, box in ipairs({LP.Character, LP:FindFirstChildOfClass("Backpack")}) do
		for _, t in ipairs(box:GetChildren()) do
			if t:IsA("Tool") and (t.Name == name or t:GetAttribute(name) == true) then return t end
		end
	end
end
local function press(p)
	p.HoldDuration = 0
	fireproximityprompt(p)
end
local Two = {areas = {}, list = {}, names = {Fuse = "fuse", HammerHead = "hammer head", HammerHandle = "hammer handle", CageKey = "cell key"}}
function Two.is(k) return workspace:GetAttribute(k) end
function Two.need(k, n) return Fire.gun and Fire.gun:GetAttribute(k) or n end
function Two.prop(name, action)
	local prop = find(workspace, "Basement", "Props", name)
	for _, p in ipairs(prop and prop:GetDescendants() or {}) do
		if p:IsA("ProximityPrompt") and (not action or p.ActionText:find(action)) then return p, worldPos(p.Parent) end
	end
end
function Two.items()
	local t = {}
	for _, m in ipairs(game:GetService("CollectionService"):GetTagged("Ch2Item")) do
		local p = m:IsDescendantOf(workspace) and m:FindFirstChildWhichIsA("ProximityPrompt", true)
		if p and p.Enabled then t[#t + 1] = {name = m:GetAttribute("Item") or m.Name, m = m, p = p, pos = worldPos(p.Parent)} end
	end
	return t
end
function Two.carried(pl)
	local n = {}
	for name in (pl:GetAttribute("Carry") or ""):gmatch("[^,]+") do n[name] = (n[name] or 0) + 1 end
	return n
end
function Two.have()
	local all = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		for name, n in pairs(Two.carried(pl)) do all[name] = (all[name] or 0) + n end
	end
	return all
end
function Two.where(p)
	for _, a in ipairs(Two.areas) do
		if p.X > a.x0 and p.X < a.x1 and p.Z > a.z0 and p.Z < a.z1 then return "the " .. a.name:lower() end
	end
	return "the basement"
end
function Two.scan()
	local props, areas = find(workspace, "Basement", "Props"), find(workspace, "Basement", "AreaBounds")
	if not props or not areas then return end
	local hides, spots, list = {}, {}, {}
	for _, a in ipairs(areas:GetChildren()) do
		if a:IsA("BasePart") then
			local c, z = a.Position, a.Size / 2
			list[#list + 1] = {name = a.Name:gsub("(%l)(%u)", "%1 %2"), room = z.X * z.Z > 400, x0 = c.X - z.X, x1 = c.X + z.X, z0 = c.Z - z.Z, z1 = c.Z + z.Z}
			local p = flat(c)
			if not fits(p) or not floorAt(p.X, p.Z) then p = standNear(p, {3, 6, 10}) end
			if p then spots[#spots + 1] = p end
		end
	end
	Two.areas = list
	for _, p in ipairs(props:GetDescendants()) do
		if p:IsA("ProximityPrompt") and p.Name == "HidePrompt" and p.Parent then
			local at = worldPos(p.Parent)
			hides[#hides + 1] = {p = p, where = Two.where(at), pos = at, kind = p.ObjectText}
		end
	end
	World.hides, World.spots = hides, spots
end
if TWO then
	every(1.3, function() if root() and (os.clock() - born < 15 or #Two.areas < 30 or #World.spots < 20) then Two.scan() end end)
	every(0.3, function() Two.list = Two.items() end)
end
local Guard = {at = -9, low = 0}
function Guard.best()
	local best, bd
	for _, p in ipairs(World.spots) do
		local d = clearOf(p)
		if not bd or d > bd then best, bd = p, d end
	end
	return best, bd
end
function Guard.run(g)
	local p, d = Guard.best()
	if not p or (g and d < g.dist + 20) then return false end
	Guard.at = os.clock()
	go(p)
	return true
end
local function autoOn()
	if TWO then return S.AutoWin end
	return S.AutoWin or S.AutoParts or S.AutoSafe or S.AutoBench or S.AutoShoot or S.AutoEscape
end
if INGAME then
	bind(RunService.Heartbeat, function()
		readGoofs()
		if not S.Guard or not isAlive() or isHidden() or LP:GetAttribute("InCutscene") or LP:GetAttribute("EndScreen") then return end
		if TWO and (Two.is("WallBroken") or LP:GetAttribute("PlayingDead") or LP:GetAttribute("QuackerGrabs")) then return end
		local now = os.clock()
		if now - Guard.at < 0.4 then return end
		for _, g in ipairs(Goofs) do
			if g.awake and not g.stunned and not CALM[g.state] then
				local limit = g.mine and S.GuardDist or ((S.GuardNear or autoOn()) and 40 or 14)
				if now < Guard.low then limit = 15 end
				if g.dist < limit and Guard.run(g) then
					if now - (Guard.told or -9) > 4 then
						Guard.told = now
						toast(HIM .. (g.mine and " was after you, moved you away" or " came close, moved you away"), RED)
					end
					return
				end
			end
		end
	end)
end
local Start = {}
function Start.window()
	local ui = LP.PlayerGui:FindFirstChild("Tutorial")
	for _, b in ipairs(ui and ui:GetDescendants() or {}) do
		if b:IsA("TextButton") and b.Text == "X" then return b, ui end
	end
end
function Start.close()
	local x, ui = Start.window()
	if not x or Start.shut then return false end
	Start.shut = true
	if firesignal then
		firesignal(x.Activated)
	else
		ReplicatedStorage.TutorialRemotes.Done:FireServer()
		game:GetService("ContextActionService"):UnbindAction("TutorialNoMove")
		RunService:UnbindFromRenderStep("TutorialMouse")
		ui:Destroy()
		LP:SetAttribute("TutorialPending", false)
	end
	return true
end
if INGAME then every(0.5, function() if autoOn() then Start.close() end end) end
local Breath = {off = {}, id = 0}
function Breath.take()
	if not INGAME or not getconnections or #Breath.off > 0 then return end
	for _, k in ipairs(getconnections(Fire.gofan.BreathStart.OnClientEvent)) do
		local f = k.Function
		if f and (debug.info(f, "s") or ""):find("GofanClient") then
			k:Disable()
			Breath.off[#Breath.off + 1] = k
		end
	end
end
function Breath.give()
	for _, k in ipairs(Breath.off) do pcall(function() k:Enable() end) end
	Breath.off = {}
end
undo.breath = Breath.give
hooks.AutoBreath = function(v) if v then Breath.take() else Breath.give() end end
if INGAME then
	every(1, function() if S.AutoBreath then Breath.take() end end)
	bind(Fire.gofan.BreathStart.OnClientEvent, function(rounds, secs)
		Breath.id = Breath.id + 1
		local id = Breath.id
		if not S.AutoBreath or #Breath.off == 0 or not rounds or rounds <= 0 then return end
		toast("Holding your breath for you", C.b)
		task.wait(rounds * (GAME.breath[1] + GAME.breath[2] * (secs or 1)))
		if id == Breath.id and alive then
			Fire.gofan.BreathResult:FireServer(true)
			toast("He didn't notice you", GREEN)
		end
	end)
end
local Hide = {}
function Hide.now()
	if isHidden() then return end
	local best, bd
	for _, h in ipairs(World.hides) do
		if h.p.Parent and h.p.Enabled then
			local d = clearOf(h.pos)
			if not bd or d > bd then best, bd = h, d end
		end
	end
	if not best then return toast("No free hiding spot found", RED) end
	local p = standNear(best.pos)
	if not p then return toast("Couldn't reach a hiding spot", RED) end
	go(p, best.pos)
	task.wait(settle())
	press(best.p)
	local ok = waitFor(isHidden, 1.5)
	toast(ok and ("Hiding in " .. best.where .. ", " .. best.kind:lower()) or "The game refused that spot", ok and GREEN or RED)
end
function Hide.leave() if isHidden() then Fire.gofan.HideAction:FireServer("Leave") end end
local Auto = {lured = -99, stuck = nil, land = GAME.land}
local function wants(k) return S.AutoWin or S[k] end
function Auto.stop()
	for _, k in ipairs({"AutoWin", "AutoParts", "AutoSafe", "AutoBench", "AutoShoot", "AutoEscape"}) do
		if S[k] then setS(k, false) end
	end
	setS("Join", 1)
	Status.set(nil)
	Auto.setDown()
end
function Auto.setDown()
	Auto.spot = nil
	local at = Stay.cf and Stay.cf.Position
	if not at then return end
	Stay.off()
	if isAlive() then go(standNear(at, {0, 2, 4, 6, 8}) or at) end
end
undo.auto = Auto.setDown
function Auto.say(msg)
	Auto.msg = msg
	Status.set(msg, Auto.stop)
end
local SAFE_GAP = 60
local QUICK_GAP = 40
local function use(p, at, look, done, secs)
	local t = os.clock()
	local was = Stay.cf
	Guard.low = t + (secs or 2)
	Stay.on(at, look)
	if not was or (was.Position - Stay.cf.Position).Magnitude > 1 then task.wait(Auto.land) end
	while alive and p.Parent and Guard.at < t and os.clock() - t < (secs or 2) do
		press(p)
		if waitFor(done, 0.3) then break end
	end
	Guard.low = 0
	return done() and true or false
end
function Auto.lure(target)
	if os.clock() - Auto.lured < 14 then return false end
	local best, bs
	for _, p in ipairs(World.spots) do
		local far, d = (p - target).Magnitude, clearOf(p)
		if far > 110 and d > GAME.sees and d < 190 then
			local s = far - math.abs(d - 110) * 0.5
			if not bs or s > bs then best, bs = p, s end
		end
	end
	if not best then return false end
	Auto.lured = os.clock()
	Auto.say("Luring " .. HIM .. " away with a whistle")
	go(best)
	task.wait(settle())
	Fire.gofan.Whistle:FireServer()
	task.wait(1.2)
	return true
end
function Auto.clear(pos, what, gap)
	if clearOf(pos) > (gap or SAFE_GAP) then return true end
	Auto.blocked = {pos = pos, what = what}
	return false
end
function Auto.wait()
	local b = Auto.blocked
	if not b then return false end
	Auto.stuck = Auto.stuck or os.clock()
	Auto.say(HIM .. " is near " .. b.what .. ", waiting")
	if os.clock() - Auto.stuck > 5 then Auto.lure(b.pos) end
	return true
end
function Auto.search(found)
	local r = root().Position
	local best, bs, left, any, given = nil, nil, 0, nil, {}
	for _, d in ipairs(World.drawers) do
		if isOpen(d) and d.fails >= 4 then
			given[#given + 1] = d
		elseif isOpen(d) then
			left, any = left + 1, d
			if os.clock() > (d.again or 0) and clearOf(d.pos) > SAFE_GAP then
				local s = (d.pos - r).Magnitude - (World.glows(d) and 9999 or (World.sureSpot and d.room.Name == GAME.sure and 5000 or 0))
				if not bs or s < bs then best, bs = d, s end
			end
		end
	end
	if left == 0 then
		for _, d in ipairs(given) do d.fails, d.again, d.stand = 0, os.clock() + 2, nil end
		return false
	end
	if not best then
		Auto.blocked = {pos = any.pos, what = left == 1 and "the last drawer" or ("the last %d drawers"):format(left)}
		return nil
	end
	Auto.say(("Searching %s, %d/%d parts"):format(best.room.Name:gsub("Room", "Room "), found, #PARTS))
	local t = os.clock()
	go(World.stand(best), best.pos)
	task.wait(math.clamp(LP:GetNetworkPing() * 2 + 0.12, Auto.land, 0.6))
	if isOpen(best) then press(best.p) end
	if waitFor(function() return not isOpen(best) end, 0.9) then return true end
	best.again = os.clock() + 1.5
	if Guard.at < t then best.fails = best.fails + 1 end
	return true
end
function Auto.take(l)
	if os.clock() < (Auto.skip or 0) or not Auto.clear(l.pos, "the dropped " .. l.name, QUICK_GAP) then return false end
	Auto.say("Picking up the dropped " .. l.name)
	local st = standNear(l.pos, {3, 4, 5, 2})
	if st and use(l.p, st, l.pos, function() return not l.p.Parent or not l.p.Enabled end, 1.2) then return true end
	Auto.skip = os.clock() + 1.5
	return false
end
function Auto.pickUp()
	for _, l in ipairs(World.loose()) do if Auto.take(l) then return true end end
	return false
end
function Auto.readCode()
	local wall = World.wall()
	if not wall then return false end
	if not Auto.clear(wall.Position, "the code") then return nil end
	Auto.say("Reading the safe code")
	local out, side = flat(wall.CFrame.LookVector).Unit, flat(wall.CFrame.RightVector).Unit
	for _, d in ipairs({8, 6, 10, 5, 12}) do
		for _, x in ipairs({0, 3, -3, 6, -6}) do
			local p = wall.Position + out * d + side * x
			if fits(p) and floorAt(p.X, p.Z) then
				Stay.on(p, wall.Position)
				local t = os.clock()
				while alive and os.clock() - t < 1.2 and Guard.at < t and not workspace:GetAttribute("SafeCodeFound") do
					face(wall.Position)
					RunService.RenderStepped:Wait()
				end
				if workspace:GetAttribute("SafeCodeFound") then return true end
				if Guard.at > t then return nil end
			end
		end
	end
	return nil
end
function Auto.safe()
	local p = World.safePrompt()
	if not p then return false end
	local at = worldPos(p.Parent)
	if not Auto.clear(at, "the safe", QUICK_GAP) then return nil end
	Auto.say("Opening the safe")
	local st = standNear(at)
	return st ~= nil and use(p, st, at, function() return workspace:GetAttribute("SafeOpened") end)
end
function Auto.useBench(msg, done)
	local p = World.benchPrompt()
	if not p then return false end
	local at = worldPos(p.Parent)
	if not Auto.clear(at, "the workbench", QUICK_GAP) then return nil end
	Auto.say(msg)
	World.benchSpot = World.benchSpot or standNear(at)
	return World.benchSpot ~= nil and use(p, World.benchSpot, at, done)
end
local function sight(from, m)
	local t = m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {LP.Character, m, workspace:FindFirstChild("ClimbBlockers")}
	return workspace:Raycast(from, t.Position - from, rp) == nil, t.Position
end
function Auto.lineUp(g, ranges)
	local back = -flat(g.root.CFrame.LookVector)
	back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
	for _, range in ipairs(ranges) do
		local best, bs
		for a = 0, 345, 15 do
			local dir = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(back)
			for d = range[1], range[2], 5 do
				local p = g.pos + dir * d
				if clearOf(p, g.m, true) > (g.awake and 45 or 18) and fits(p) then
					local y = floorAt(p.X, p.Z)
					if y and y > 0 and y < 3 and sight(Vector3.new(p.X, 7, p.Z), g.m) then
						local s = dir:Dot(back) * 30 - math.abs(d - (range[1] + range[2]) / 2) * 0.3
						if not bs or s > bs then best, bs = p, s end
					end
				end
			end
		end
		if best then return best end
	end
end
local function equip(t)
	local h = hum()
	if t.Parent ~= LP.Character then h:EquipTool(t) end
	waitFor(function() return t.Parent == LP.Character end, 0.5)
end
local function fireAt(remote, m)
	local head = LP.Character.Head.Position
	local ok, at = sight(head, m)
	if not ok then return false end
	at = at + m.HumanoidRootPart.AssemblyLinearVelocity * LP:GetNetworkPing()
	face(at)
	remote:FireServer(head, (at - head).Unit)
	return true
end
function Auto.fire(gun, g, secs)
	local t = os.clock()
	local function ammo() return gun:GetAttribute("Ammo") or 0 end
	local function dead() return not g.m.Parent or g.m:GetAttribute("State") == "Dead" end
	while os.clock() - t < secs and not dead() and isAlive() and ammo() > 0 and Guard.at < t do
		equip(gun)
		local before, shot = ammo(), fireAt(Fire.gun.Shoot, g.m)
		if not shot then break end
		waitFor(function() return dead() or ammo() ~= before end, 0.15)
		if ammo() ~= before then waitFor(dead, GAME.shotGap) end
	end
	return dead()
end
function Auto.shoot()
	local gun = tool("Gun")
	if (gun:GetAttribute("Ammo") or 0) <= 0 then
		Auto.blocked = nil
		if Auto.useBench("Getting more bullets", function() return (gun:GetAttribute("Ammo") or 0) > 0 end) then Auto.stuck = nil return true end
		Auto.wait()
		return nil
	end
	local g, spot
	for _, x in ipairs(Goofs) do
		if x.awake then
			spot = Auto.lineUp(x, GAME.shot)
			if spot then g = x break end
		end
	end
	if not g then
		Auto.say(#Goofs > 1 and ("Waiting for a clean shot, %d Gofans left"):format(#Goofs) or "Waiting for a clean shot")
		return nil
	end
	Auto.say(#Goofs > 1 and ("Shooting, %d Gofans left"):format(#Goofs) or "Shooting Gofan")
	equip(gun)
	Guard.low = os.clock() + 3.5
	Stay.on(spot, g.root.Position)
	task.wait(Auto.land)
	local dead = Auto.fire(gun, g, 2.2)
	Guard.low = 0
	Stay.off()
	if dead then
		toast(#Goofs > 1 and "One Gofan down" or "Gofan is down", GREEN)
	elseif isAlive() and g.m.Parent and (g.m:GetAttribute("ChaseTarget") == LP.UserId or (g.root.Position - root().Position).Magnitude < 40) then
		Guard.run()
	end
	return true
end
if MAIN then
	every(0.1, function()
		local g = Goofs[1]
		if wants("AutoShoot") and tool("Gun") then return end
		if not S.AutoTaser or S.Guard or not g or not g.mine or g.stunned or g.dist > GAME.stun or not isAlive() or isHidden() then return end
		local t = tool("Taser")
		if not t or not sight(LP.Character.Head.Position, g.m) then return end
		equip(t)
		task.wait(0.1)
		local shot = fireAt(Fire.taser.Fire, g.m)
		local hit = shot and waitFor(function() return g.m:GetAttribute("Stunned") == true end, 0.7)
		if hit then toast("Gofan is stunned, run!", GREEN) end
	end)
end
function Auto.inLift()
	local zone, r = World.lift(), root()
	if not zone or not r then return false end
	local rel = zone.CFrame:PointToObjectSpace(r.Position)
	return math.abs(rel.X) < zone.Size.X / 2 - 1 and math.abs(rel.Z) < zone.Size.Z / 2 - 1
end
function Auto.escape()
	local zone = World.lift()
	if not zone then return false end
	if Auto.inLift() then
		Auto.say(workspace:GetAttribute("ElevatorOpen") and "In the elevator, going up" or "In the elevator, waiting for the doors")
		return nil
	end
	Auto.say("Taking the elevator")
	go(zone.Position)
	task.wait(0.3)
	return true
end
local function toLobby()
	pcall(function() Fire.lives.LeavingToLobby:FireServer() end)
	game:GetService("TeleportService"):Teleport(GAME.lobby, LP, {returning = true})
end
if INGAME then
	bind(Fire.gun:WaitForChild("Victory", 30).OnClientEvent, function(_, _, ok)
		local from = workspace:GetAttribute("RunStartedAt")
		Auto.time = from and workspace:GetServerTimeNow() - from
		Auto.lost = ok == false
	end)
end
function Auto.finish()
	if not Auto.counted then
		Auto.counted = true
		waitFor(function() return Auto.lost ~= nil end, 0.5)
		if not Auto.lost and (LP:GetAttribute("Escaped") or workspace:GetAttribute("GofanDefeated") and Auto.inLift()) then
			setS("Wins", S.Wins + 1)
			toast((Auto.time and ("Escaped in %.1f seconds! Win number "):format(Auto.time) or "Escaped! Win number ") .. S.Wins, GREEN)
		end
	end
	Auto.say(({"Run finished", "Run finished, starting the next one", "Run finished, back to the lobby"})[S.After])
	if S.After == 1 or Auto.left then return nil end
	Auto.left = true
	save()
	task.wait(1.5)
	if S.After == 2 then Fire.gun.EndPlayAgain:FireServer() else toLobby() end
	return nil
end
function Auto.dead()
	Stay.off()
	Auto.spot = nil
	if not Auto.run then
		Auto.say("Waiting for the match to start")
		return nil
	end
	Auto.say((LP:GetAttribute("Lives") or 0) > 0 and "Caught, waiting for the next life" or "Out of lives")
	if (LP:GetAttribute("Lives") or 0) > 0 or S.After == 1 or Auto.left then return nil end
	if S.After == 2 and Fire.lives:GetAttribute("PlayAgainOpen") then
		Auto.left = true
		save()
		Fire.lives.PlayAgain:FireServer()
	elseif S.After == 3 then
		Auto.left = true
		save()
		task.wait(2)
		toLobby()
	end
	return nil
end
function Auto.stale()
	local p = World.parts()
	local now = ("%d %d %s %s %d %s %s"):format(p.found, p.onBench, tostring(p.gunOut), tostring(LP:GetAttribute("Lives")), #Goofs, tostring(workspace:GetAttribute("RunStartedAt")), tostring(workspace:GetAttribute("FunnelStage")))
	if now ~= Auto.state then Auto.state, Auto.since = now, os.clock() end
	if not S.AutoWin or S.After == 1 or os.clock() - Auto.since < 180 then return false end
	Auto.say("This run is stuck, going back to the lobby")
	Auto.since = os.clock()
	save()
	toLobby()
	return true
end
function Auto.step()
	if not autoOn() then
		if Auto.msg then Auto.say(nil) end
		Auto.setDown()
		return nil
	end
	if LP:GetAttribute("EndScreen") then return Auto.finish() end
	if Auto.stale() then return nil end
	if Auto.left and workspace:GetAttribute("RunStartedAt") ~= Auto.run then Auto.left, Auto.counted, Auto.lost = nil, nil, nil end
	Auto.run = workspace:GetAttribute("RunStartedAt")
	if not isAlive() then return Auto.dead() end
	if LP:GetAttribute("IntroPlaying") or LP:GetAttribute("TutorialPending") or not Auto.run or #World.drawers == 0 then
		Auto.say("Waiting for the match to start")
		return nil
	end
	if isHidden() then
		Auto.say("Hiding")
		return nil
	end
	if workspace:GetAttribute("GofanDefeated") then
		if wants("AutoEscape") then return Auto.escape() end
		return nil
	end
	local p = World.parts()
	if p.gunOut then
		if tool("Gun") and wants("AutoShoot") then
			return Auto.shoot()
		end
		local drop = not tool("Gun") and World.gunDrop()
		if drop and wants("AutoShoot") then
			Auto.blocked = nil
			if Auto.take(drop) then Auto.stuck = nil return true end
			Auto.wait()
			return nil
		end
		Auto.say(tool("Gun") and "The gun is ready" or "Someone else has the gun")
		return nil
	end
	if p.onBench >= #PARTS and wants("AutoBench") then
		Auto.blocked = nil
		if Auto.useBench("Crafting the gun", function() return World.bench():GetAttribute("GunOut") end) then Auto.stuck = nil return true end
		Auto.wait()
		return nil
	end
	local need, drawers = {}, 0
	for _, n in ipairs(p.missing) do
		need[n] = true
		if n ~= "Bullets" then drawers = drawers + 1 end
	end
	Auto.blocked = nil
	if wants("AutoParts") and Auto.pickUp() then
		Auto.stuck = nil
		return true
	end
	if need.Bullets and wants("AutoSafe") and not workspace:GetAttribute("SafeOpened") then
		local did
		if workspace:GetAttribute("SafeCodeFound") then did = Auto.safe() else did = Auto.readCode() end
		if did then Auto.stuck = nil return true end
	end
	if drawers > 0 and wants("AutoParts") and Auto.search(p.found) then
		Auto.stuck = nil
		return true
	end
	if Auto.wait() then return nil end
	if p.mine > 0 and wants("AutoBench") then
		if Auto.useBench("Bringing the parts to the workbench", function() return (LP:GetAttribute("Carrying") or "") == "" end) then Auto.stuck = nil return true end
		Auto.wait()
		return nil
	end
	Auto.say(#p.missing > 0 and "Still missing: " .. table.concat(p.missing, ", ") or "Waiting for the others to bring their parts")
	return nil
end
Two.tries = {}
function Two.collect()
	local best, bs, blocked
	local r = root().Position
	for _, i in ipairs(Two.items()) do
		if i.name ~= "CageKey" and (i.name ~= "Fuse" or not Two.is("PowerOn")) then
			local d = (i.pos - r).Magnitude + (Two.tries[i.m] or 0) * 1000
			if clearOf(i.pos) <= SAFE_GAP then
				blocked = i
			elseif not bs or d < bs then
				best, bs = i, d
			end
		end
	end
	if not best then
		if blocked then Auto.blocked = {pos = blocked.pos, what = "the last pieces"} end
		return false
	end
	Auto.say("Picking up the " .. (Two.names[best.name] or "piece"))
	local tries = Two.tries[best.m] or 0
	if tries > 0 then Stay.on(best.pos) else go(standNear(best.pos, {2, 3, 4, 5}) or best.pos, best.pos) end
	task.wait(settle() + 0.3)
	if best.p.Parent and best.p.Enabled then press(best.p) end
	if not waitFor(function() return not best.p.Parent or not best.p.Enabled end, 1) then
		Two.tries[best.m] = tries + 1
	end
	return true
end
function Two.hand(name, action, what, msg, off, done)
	local p, at = Two.prop(name, action)
	if not p then return false end
	if not Auto.clear(at, what, QUICK_GAP) then return nil end
	Auto.say(msg)
	p.MaxActivationDistance = math.max(p.MaxActivationDistance, 10)
	return use(p, at + off, at, done)
end
function Two.atWall()
	local p, at = Two.prop("BreakableWall")
	if p and not (Stay.cf and (flat(Stay.cf.Position) - flat(at)).Magnitude < 7) then Stay.on(at - Vector3.new(0, 0, 5), at) end
	return p, at
end
function Two.smash()
	local p, at = Two.prop("BreakableWall")
	if not p or not Two.carried(LP).Sledgehammer then
		Auto.say("Waiting for the sledgehammer")
		return nil
	end
	Auto.blocked = nil
	if not Auto.clear(at, "the wall", QUICK_GAP) then
		Auto.wait()
		return nil
	end
	Auto.stuck = nil
	local hits = Two.is("WallHits") or 0
	Auto.say(("Smashing the wall, %d/%d"):format(hits, Two.need("WallHits", 9)))
	Two.atWall()
	if hits ~= Two.hits then Two.hits, Two.hitAt = hits, os.clock() end
	if hits == 0 or os.clock() - Two.hitAt > GAME.swing then
		p.MaxActivationDistance = math.max(p.MaxActivationDistance, 10)
		press(p)
	end
	waitFor(function() return Two.is("WallHits") ~= hits or Two.is("WallBroken") end, 0.06)
	return true
end
function Two.ladder()
	local cut = Two.is("SewerCutAt")
	if not cut or LP:GetAttribute("InCutscene") or workspace:GetServerTimeNow() - cut < 15 then
		Auto.say("Waiting for the chase to start")
		Stay.put(Vector3.new(304, 120, 160))
		return nil
	end
	Auto.say("Running from Quacker")
	Stay.put(GAME.ladder)
	if not waitFor(function() return LP:GetAttribute("Escaped") end, 1.5) then return nil end
	Stay.off()
	return true
end
function Two.forest()
	Stay.off()
	if LP:GetAttribute("InCutscene") or not Two.is("ForestGo") then
		Auto.say(LP:GetAttribute("InCutscene") and "Climbing out of the sewer" or "Waiting for the others")
		return nil
	end
	Auto.say("To the end of the forest")
	local r = root()
	r.CFrame, r.AssemblyLinearVelocity = CFrame.new(GAME.trap), Vector3.zero
	waitFor(function() return LP:GetAttribute("FallAt") or Two.is("TrapSprung") end, 2)
	return true
end
function Two.step()
	if not autoOn() then
		if Auto.msg then Auto.say(nil) end
		Auto.setDown()
		return nil
	end
	if LP:GetAttribute("EndScreen") then return Auto.finish() end
	if Auto.stale() then return nil end
	if Auto.left and Two.is("RunStartedAt") ~= Auto.run then Auto.left, Auto.counted, Auto.lost = nil, nil, nil end
	Auto.run = Two.is("RunStartedAt")
	if not isAlive() then return Auto.dead() end
	if not Auto.run or LP:GetAttribute("IntroPlaying") then
		Auto.say("Waiting for the match to start")
		return nil
	end
	if LP:GetAttribute("PlayingDead") or LP:GetAttribute("QuackerGrabs") then
		Stay.off()
		Auto.say("He got you, tap to break free")
		return nil
	end
	if isHidden() then
		Auto.say("Hiding")
		return nil
	end
	local fell = LP:GetAttribute("FallAt")
	if fell or Two.is("RunOver") then
		Stay.off()
		Auto.say("Falling into the pit, that ends the run")
		return nil
	end
	if LP:GetAttribute("Escaped") then return Two.forest() end
	if Two.is("WallBroken") then return Two.ladder() end
	if Two.is("HammerBuilt") then return Two.smash() end
	if Two.is("HammerCutscene") then
		Auto.say("Building the sledgehammer")
		Two.atWall()
		return nil
	end
	Auto.blocked = nil
	if Two.collect() then
		Auto.stuck = nil
		return true
	end
	local mine = Two.carried(LP)
	do
		local did
		if mine.Fuse and not Two.is("PowerOn") then
			did = Two.hand("BreakerBox", "Insert", "the breaker box", "Putting the fuses in", Vector3.new(0, 0, 4), function() return not Two.carried(LP).Fuse end)
		elseif mine.HammerHead or mine.HammerHandle then
			did = Two.hand("HammerBench", "Put", "the workbench", "Bringing the hammer pieces", Vector3.zero, function() local c = Two.carried(LP) return not c.HammerHead and not c.HammerHandle end)
		elseif Two.is("BenchHammerHead") and Two.is("BenchHammerHandle") then
			did = Two.hand("HammerBench", "Build", "the workbench", "Building the sledgehammer", Vector3.zero, function() return Two.is("HammerCutscene") or Two.is("HammerBuilt") end)
		end
		if did then
			Auto.stuck = nil
			return true
		end
	end
	if Auto.wait() then return nil end
	Auto.say("Waiting for the others")
	return nil
end
local Queue = {}
function Queue.chapter() return S.Chapter end
function Queue.pick()
	local all, r = find(workspace, "Lobby", "Elevators"), root()
	local best, bd
	for _, e in ipairs(all and all:GetChildren() or {}) do
		local zone = e:FindFirstChild("Zone")
		if zone and e:GetAttribute("State") == "Waiting" and (e:GetAttribute("Count") or 0) == 0 then
			local kind = e:GetAttribute("Custom") and 3 or (e:GetAttribute("HardMode") and 4 or (e:GetAttribute("Capacity") == 1 and 2 or 0))
			local d = (zone.Position - r.Position).Magnitude
			if kind == S.Join and (not bd or d < bd) then best, bd = e, d end
		end
	end
	return best
end
function Queue.custom(e)
	local remotes = ReplicatedStorage.LobbyRemotes
	local set = {{"players", 1, "C_Players"}, {"friends", true, "C_Friends"}, {"goofs", S.CGoofs, "C_Goofs"}, {"speed", S.CSpeed, "C_Speed"}, {"hearing", S.CHear, "C_Hearing"}, {"hiding", S.CHide, "C_Hiding"}}
	for _ = 1, 8 do
		local bad = 0
		for _, w in ipairs(set) do
			local now = e:GetAttribute(w[3])
			if now ~= w[2] and not (type(now) == "number" and math.abs(now - w[2]) < 0.01) then
				bad = bad + 1
				remotes.CustomSettings:FireServer(w[1], w[2])
				task.wait(0.2)
			end
		end
		if bad == 0 then
			remotes.CustomStart:FireServer()
			return true
		end
		task.wait(0.2)
	end
	return false
end
function Queue.walk(e)
	local want, zone = S.Join, e.Zone
	local goal = (zone.CFrame * CFrame.new((math.random() - 0.5) * zone.Size.X * 0.4, 0, (math.random() - 0.5) * zone.Size.Z * 0.4)).Position
	local low, front = zone.Position - Vector3.new(0, zone.Size.Y / 2 - 2.5, 0), nil
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = {e}
	for _, d in ipairs({zone.CFrame.LookVector, -zone.CFrame.LookVector, zone.CFrame.RightVector, -zone.CFrame.RightVector}) do
		local out = d * (math.max(zone.Size.X, zone.Size.Z) / 2 + 4.5)
		if not workspace:Raycast(low, out, rp) then front = low + out break end
	end
	if not front then return nil end
	local path = game:GetService("PathfindingService"):CreatePath({AgentRadius = 1.8, AgentHeight = 5, AgentCanJump = true})
	local function check()
		if LP:GetAttribute("LobbyElevator") then return "in" end
		if not alive or S.Join ~= want or e:GetAttribute("State") ~= "Waiting" or (e:GetAttribute("Count") or 0) > 0 or not isAlive() then return "off" end
	end
	local function follow(way)
		for i = 2, #way do
			local t, jump = os.clock(), way[i].Action == Enum.PathWaypointAction.Jump
			while true do
				local done = check()
				if done then return done end
				local h, to = hum(), way[i].Position
				if h.Sit or jump then h.Sit, h.Jump, jump = false, true, nil end
				h:MoveTo(to)
				if flat(to - root().Position).Magnitude < 2.5 then break end
				if os.clock() - t > 2.5 then
					h.Jump = true
					return nil
				end
				task.wait(0.08)
			end
		end
	end
	Queue.walking = true
	local done
	for _ = 1, 6 do
		done = check()
		if done then break end
		if (flat(front) - flat(root().Position)).Magnitude > 5 then
			local ok = pcall(function() path:ComputeAsync(root().Position, front) end)
			done = check()
			if done then break end
			if ok and path.Status == Enum.PathStatus.Success then
				done = follow(path:GetWaypoints())
			else
				hum():MoveTo(front)
				task.wait(1)
			end
			done = done or check()
			if done then break end
		end
		if (flat(front) - flat(root().Position)).Magnitude <= 5 then
			done = follow({front, {Position = goal}})
			if not done then waitFor(check, 0.6) done = check() end
			if done then break end
		end
	end
	Queue.walking = nil
	if done == "off" and isAlive() then hum():MoveTo(root().Position) end
	return done
end
function Queue.step()
	if S.Join == 1 then
		if Auto.msg then Auto.say(nil) end
		return nil
	end
	if not isAlive() then return nil end
	local name = LP:GetAttribute("LobbyElevator")
	local e = name and find(workspace, "Lobby", "Elevators", name)
	if e then
		if Queue.went and Queue.went ~= S.Join and e:GetAttribute("State") ~= "Departing" then
			Queue.went = nil
			Auto.say("Changing the elevator")
			ReplicatedStorage.LobbyRemotes.LeaveElevator:FireServer()
			waitFor(function() return LP:GetAttribute("LobbyElevator") == nil end, 3)
			task.wait(0.5)
			return nil
		end
		Queue.since = Queue.since or os.clock()
		local chapter = Queue.chapter()
		if e:GetAttribute("ChapterHost") == LP.UserId and e:GetAttribute("Chapter") ~= chapter and e:GetAttribute("State") ~= "Departing" then
			Auto.say("Picking chapter " .. chapter)
			ReplicatedStorage.LobbyRemotes.PickChapter:FireServer(chapter)
			waitFor(function() return e:GetAttribute("Chapter") == chapter end, 1)
			return nil
		end
		if e:GetAttribute("State") == "Departing" then
			Auto.say("Going down")
		elseif e:GetAttribute("Custom") and (e:GetAttribute("TimeLeft") or -1) < 0 then
			if e:GetAttribute("Host") ~= LP.UserId then
				Auto.say("Somebody else hosts this elevator")
				ReplicatedStorage.LobbyRemotes.LeaveElevator:FireServer()
				task.wait(2)
			else
				Auto.say("Setting up the custom game")
				Queue.custom(e)
				task.wait(1)
			end
		else
			Auto.say("Elevator leaves in " .. math.max(e:GetAttribute("TimeLeft") or 0, 0))
		end
		if os.clock() - Queue.since > 45 then
			Queue.since = nil
			ReplicatedStorage.LobbyRemotes.LeaveElevator:FireServer()
			task.wait(2)
		end
		return nil
	end
	Queue.since = nil
	local pick = Queue.pick()
	if not pick then
		Auto.say("Waiting for a free elevator")
		task.wait(0.5)
		return nil
	end
	Auto.say("Walking to the elevator")
	Queue.went = S.Join
	if Queue.walk(pick) then return nil end
	Auto.say("Getting in the elevator")
	local r, z = root(), pick.Zone.Position
	r.CFrame = CFrame.new(z.X, r.Position.Y, z.Z)
	r.AssemblyLinearVelocity = Vector3.zero
	waitFor(function() return LP:GetAttribute("LobbyElevator") ~= nil end, 3)
	return nil
end
if LOBBY then
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("LobbyRemotes", 30)
		if not remotes then return end
		bind(remotes:WaitForChild("Notice").OnClientEvent, function(msg)
			if S.Join == 4 and tostring(msg):lower():find("unlock") then
				setS("Join", 1)
				toast(msg, RED)
			end
		end)
	end)
end
Auto.play = MAIN and Auto.step or TWO and Two.step or Queue.step
task.spawn(function()
	while alive do
		local ok, did = pcall(Auto.play)
		if not ok then
			task.wait(0.5)
		end
		task.wait(ok and did and 0 or 0.12)
	end
end)
local Alert = {heat = 0}
if INGAME then
	every(0.1, function()
		local g = Goofs[1]
		for _, x in ipairs(Goofs) do if x.mine then g = x break end end
		local show = S.Alerts and g and g.awake and isAlive() and not LP:GetAttribute("EndScreen") and not CALM[g.state] and (g.mine or (g.dist < 60 and not isHidden()))
		if show then
			Alert.heat = g.mine and math.clamp(1.25 - g.dist / 90, 0.45, 1) or math.clamp(1 - g.dist / 60, 0.05, 0.5)
			Banner.show(g.stunned and HIM:upper() .. " IS STUNNED" or (g.mine and HIM:upper() .. " IS CHASING YOU" or HIM .. " is close"), ("%d studs away, %s"):format(g.dist, WORDS[g.state] or tostring(g.state):lower()), g.pos)
			if g.mine and not Alert.was then
				if S.AlertSound then play("electronicpingshort.wav", 1, 0.6) end
				buzz()
			end
			Alert.was = g.mine
		else
			Alert.heat, Alert.was = 0, false
			Banner.hide()
		end
	end)
end
local Esp = {want = {}, tags = {}, glows = {}}
function Esp.scan()
	local want = {}
	local function add(key, cat, text, part, model, glow)
		if S[CAT[cat].key] then want[key] = {cat = CAT[cat], text = cat == "Player" and text or T(text), part = part, model = model, glow = model or glow} end
	end
	if S.Esp and MAIN then
		local me = root()
		for i, g in ipairs(Goofs) do add(g.m, "Goof", #Goofs > 1 and "GOFAN " .. i or "GOFAN", g.root, g.m) end
		local gone = workspace:GetAttribute("GofanDefeated")
		if not gone then
			local sure, rooms, near = World.sureSpot and World.sureSpot.room, {}, {}
			if me and World.hidden() > 0 then
				for _, d in ipairs(World.drawers) do
					if isOpen(d) then
						if World.glows(d) then
							add(d.p, "Part", "GUN PART", d.p.Parent)
							if d.room == sure then sure = nil end
						else
							local r = rooms[d.room]
							if not r then
								r = {room = d.room, list = {}, dist = 9999}
								rooms[d.room] = r
								near[#near + 1] = r
							end
							r.list[#r.list + 1] = d
							r.dist = math.min(r.dist, (d.pos - me.Position).Magnitude)
						end
					end
				end
			end
			table.sort(near, function(a, b) return a.dist < b.dist end)
			for i, r in ipairs(near) do
				local gold = r.room == sure
				local cat = gold and "Part" or "Drawer"
				if r.dist > 40 then
					if gold or i <= 6 then add(r.room, cat, gold and "GUN PART in " .. r.room.Name:gsub("Room", "Room ") or (#r.list > 1 and #r.list .. " drawers" or "Drawer"), r.list[1].p.Parent) end
				else
					local count, first = {}, {}
					for _, d in ipairs(r.list) do count[d.furn], first[d.furn] = (count[d.furn] or 0) + 1, first[d.furn] or d end
					for furn, d in pairs(first) do add(furn, cat, gold and "Part in here?" or (count[furn] > 1 and count[furn] .. " drawers" or "Drawer"), d.p.Parent) end
				end
			end
			for _, l in ipairs(World.loose()) do add(l.p, "Part", l.name:upper() .. " (dropped)", l.p.Parent) end
			local drop = World.gunDrop()
			if drop then add(drop.p, "Part", "GUN (dropped)", drop.p.Parent) end
			local b, s = World.benchPrompt(), World.safePrompt()
			if b then add(b, "Goal", "Workbench", b.Parent) end
			if s and not workspace:GetAttribute("SafeOpened") then add(s, "Goal", "Safe " .. (World.code() or ""), s.Parent) end
			local w = World.wall()
			if w and not workspace:GetAttribute("SafeCodeFound") then add(w, "Code", "Code " .. (World.code() or ""), w) end
		end
		local z = World.lift()
		if z and (gone or workspace:GetAttribute("ElevatorOpen")) then add(z, "Goal", "ELEVATOR", z) end
	end
	if S.Esp and TWO then
		for i, g in ipairs(Goofs) do add(g.m, "Goof", #Goofs > 1 and "MR. QUACKER " .. i or "MR. QUACKER", g.root, g.m) end
		local out, open = LP:GetAttribute("Escaped"), Two.is("WallBroken")
		if not open then
			local cell = not Two.is("CageOpen") and "Hammer" .. tostring(Two.is("CagedPiece"))
			for _, i in ipairs(Two.list) do if i.p.Parent then add(i.p, "Part", (Two.names[i.name] or i.name):upper() .. (i.name == cell and " (in the cell)" or ""), i.p.Parent, nil, i.m) end end
			local box, bench, wall = Two.prop("BreakerBox"), Two.prop("HammerBench"), Two.prop("BreakableWall")
			if box and not Two.is("PowerOn") then add(box, "Goal", ("Breaker box %d/%d"):format(Two.is("FusesIn") or 0, Two.need("Fuses", 5)), box.Parent) end
			if bench and not Two.is("HammerBuilt") then add(bench, "Goal", "Workbench", bench.Parent) end
			if wall then add(wall, "Goal", ("Cracked wall %d/%d"):format(Two.is("WallHits") or 0, Two.need("WallHits", 9)), wall.Parent) end
		else
			if not Two.sign then
				Two.sign = new("Part", {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, Parent = workspace.CurrentCamera})
				undo.sign = function() Two.sign:Destroy() end
			end
			Two.sign.Position = out and Vector3.new(600, 43, 826) or Vector3.new(600, 0, 389)
			add(Two.sign, "Goal", out and "END OF THE PATH" or "LADDER OUT", Two.sign)
		end
	end
	if S.Esp and INGAME then
		local me = root()
		if S.EspHide and me then
			local near = {}
			for _, h in ipairs(World.hides) do if h.p.Parent and h.p.Enabled then near[#near + 1] = {h, (h.pos - me.Position).Magnitude} end end
			table.sort(near, function(a, b) return a[2] < b[2] end)
			for i = 1, math.min(#near, 10) do add(near[i][1].p, "Hide", near[i][1].kind, near[i][1].p.Parent) end
		end
	end
	if S.Esp then
		for _, pl in ipairs(Players:GetPlayers()) do
			local c = pl ~= LP and pl.Character
			local h = c and c:FindFirstChild("Head")
			if h then
				local carry = pl:GetAttribute(TWO and "Carry" or "Carrying") or ""
				add(pl, "Player", pl.DisplayName .. (carry ~= "" and "  [" .. carry:gsub(",", ", ") .. "]" or ""), h, c)
			end
		end
	end
	for key, tag in pairs(Esp.tags) do
		if not want[key] then
			tag.gui:Destroy()
			Esp.tags[key] = nil
		end
	end
	for key, hl in pairs(Esp.glows) do
		if not want[key] or not S.EspGlow then
			hl:Destroy()
			Esp.glows[key] = nil
		end
	end
	for key, w in pairs(want) do
		local tag = Esp.tags[key]
		if not tag then
			local bb = new("BillboardGui", {AlwaysOnTop = true, Size = UDim2.fromOffset(220, 34), StudsOffsetWorldSpace = Vector3.new(0, w.model and 4 or 1.4, 0), LightInfluence = 0, Adornee = w.part, Parent = espBox})
			local dot = new("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = w.cat.col, Parent = bb}, {corner(3), stroke(BLACK, 1, 0.4)})
			local text = label(bb, {Size = UDim2.new(1, 0, 1, -8), Font = F.bold, TextColor3 = w.cat.col, TextStrokeTransparency = 0.35, TextXAlignment = CENTER, TextYAlignment = Enum.TextYAlignment.Bottom})
			tag = {gui = bb, text = text, dot = dot}
			Esp.tags[key] = tag
		end
		if tag.gui.Adornee ~= w.part then tag.gui.Adornee = w.part end
		if tag.w and tag.w.cat ~= w.cat then tag.text.TextColor3, tag.dot.BackgroundColor3 = w.cat.col, w.cat.col end
		tag.w = w
		if w.glow and S.EspGlow then
			local hl = Esp.glows[key]
			if not hl then
				hl = new("Highlight", {FillColor = w.cat.col, OutlineColor = WHITE, FillTransparency = 0.55, OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = espBox})
				Esp.glows[key] = hl
			end
			if hl.Adornee ~= w.glow then hl.Adornee = w.glow end
		end
	end
end
local line = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = RED, BorderSizePixel = 0, Visible = false, Parent = fxGui})
function Esp.draw()
	local me = root()
	for _, tag in pairs(Esp.tags) do
		local pos = tag.w.part.Parent and worldPos(tag.w.part)
		local d = pos and me and (pos - me.Position).Magnitude or 0
		local on = pos ~= nil and (d <= S.EspRange or tag.w.cat.id == "Goof")
		tag.gui.Enabled = on
		if on then
			tag.text.TextSize = S.EspText
			tag.text.Text = ("%s  %dm"):format(tag.w.text, d)
		end
	end
	local g = Goofs[1]
	local on = false
	if S.Esp and S.EspLine and g then
		local cam = workspace.CurrentCamera
		local p, seen = cam:WorldToViewportPoint(g.pos)
		if seen then
			local from, to = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y), Vector2.new(p.X, p.Y)
			local mid, d = (from + to) / 2, to - from
			line.Position, line.Size, line.Rotation = UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(d.Magnitude, 1.6), math.deg(math.atan2(d.Y, d.X))
			on = true
		end
	end
	line.Visible = on
end
every(0.4, Esp.scan)
every(0.08, Esp.draw)
local Map = {rects = {}, views = {}}
function Map.read()
	local rects = {}
	local function add(part, kind, name)
		if not (part and part:IsA("BasePart")) then return end
		local r, l, s = part.CFrame.RightVector, part.CFrame.LookVector, part.Size
		local hx, hz = (math.abs(r.X) * s.X + math.abs(l.X) * s.Z) / 2, (math.abs(r.Z) * s.X + math.abs(l.Z) * s.Z) / 2
		rects[#rects + 1] = {x0 = part.Position.X - hx, x1 = part.Position.X + hx, z0 = part.Position.Z - hz, z1 = part.Position.Z + hz, kind = kind, name = name}
	end
	for _, a in ipairs(Two.areas) do rects[#rects + 1] = {x0 = a.x0, x1 = a.x1, z0 = a.z0, z1 = a.z1, kind = a.room and "room" or "hall", name = a.room and a.name} end
	for _, p in ipairs(TWO and {} or find(workspace, "HotelHallways", "Floors"):GetChildren()) do add(p, "hall") end
	for _, r in ipairs(TWO and {} or find(workspace, "HotelHallways", "Rooms"):GetChildren()) do add(find(r, "Shell", "Floor"), "room", tostring(r:GetAttribute("RoomNumber") or "")) end
	add(find(workspace, "HotelLobby", "Shell", "Floor", "MarbleFloor"), "lobby", "LOBBY")
	local wing = find(workspace, "HotelLobby", "BreakfastWing")
	if wing then
		for _, p in ipairs(wing:GetDescendants()) do if p:IsA("BasePart") and p.Name == "Floor" and p.Size.X * p.Size.Z > 600 then add(p, "lobby") end end
	end
	add(World.lift(), "lift")
	if #rects == 0 then return end
	local b = {x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9}
	for _, r in ipairs(rects) do
		b.x0, b.x1, b.z0, b.z1 = math.min(b.x0, r.x0), math.max(b.x1, r.x1), math.min(b.z0, r.z0), math.max(b.z1, r.z1)
	end
	Map.rects, Map.box = rects, b
end
function Map.view(parent, w, h, big)
	local b = Map.box
	local k = math.min(w / (b.x1 - b.x0), h / (b.z1 - b.z0))
	local v = {k = k, pins = {}, big = big}
	v.frame = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset((b.x1 - b.x0) * k, (b.z1 - b.z0) * k), BackgroundTransparency = 1, Parent = parent})
	for _, r in ipairs(Map.rects) do
		local f = new("Frame", {
			Position = UDim2.fromOffset((r.x0 - b.x0) * k, (r.z0 - b.z0) * k), Size = UDim2.fromOffset((r.x1 - r.x0) * k, (r.z1 - r.z0) * k),
			BackgroundColor3 = r.kind == "hall" and "line" or (r.kind == "room" and "off" or "card"), BackgroundTransparency = r.kind == "hall" and 0.35 or 0.1, BorderSizePixel = 0, ZIndex = r.kind == "hall" and 1 or 2, Parent = v.frame,
		}, {corner(big and 3 or 2)})
		if r.kind ~= "hall" then stroke("line", 1, 0.45).Parent = f end
		if big and r.name then label(f, {Size = UDim2.fromScale(1, 1), Text = r.name, TextSize = r.kind == "room" and 8 or 10, Font = F.bold, TextColor3 = "sub", TextXAlignment = CENTER, TextWrapped = TWO, ZIndex = 3}) end
	end
	v.me = label(v.frame, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), Text = "▲", TextSize = big and 14 or 11, TextColor3 = WHITE, TextStrokeTransparency = 0.2, TextXAlignment = CENTER, ZIndex = 9})
	Map.views[#Map.views + 1] = v
	return v
end
function Map.pin(v, i, pos, col, size, text)
	local p = v.pins[i]
	if not p then
		p = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Parent = v.frame}, {corner(20), stroke(BLACK, 1, 0.3)})
		label(p, {Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 7})
		v.pins[i] = p
	end
	p.Visible = true
	p.Position = UDim2.fromOffset((pos.X - Map.box.x0) * v.k, (pos.Z - Map.box.z0) * v.k)
	p.Size, p.BackgroundColor3 = UDim2.fromOffset(size, size), col
	local t = p:FindFirstChildOfClass("TextLabel")
	t.Text, t.TextSize = text or "", size * 0.8
end
function Map.update()
	local me, cam = root(), workspace.CurrentCamera
	if not Map.box or not me then return end
	local look = cam.CFrame.LookVector
	local pulse = 0.5 + 0.5 * math.sin(os.clock() * 7)
	for _, v in ipairs(Map.views) do
		if v.holder.Visible and (not v.big or Hub.isOpen) then
			v.me.Position = UDim2.fromOffset((me.Position.X - Map.box.x0) * v.k, (me.Position.Z - Map.box.z0) * v.k)
			v.me.Rotation = math.deg(math.atan2(look.X, -look.Z))
			v.me.Visible = MAIN or me.Position.X < Map.box.x1 + 8 and me.Position.Y > -5
			local n, s = 0, v.big and 1.5 or 1
			local function pin(...) n = n + 1 Map.pin(v, n, ...) end
			local gone = workspace:GetAttribute("GofanDefeated")
			if TWO then
				if not Two.is("WallBroken") then
					for _, i in ipairs(Two.list) do pin(i.pos, GOLD, (7 + pulse * 3) * s) end
					for name, icon in pairs({BreakerBox = "⚡", HammerBench = "🔨", BreakableWall = "🧱"}) do
						local p, at = Two.prop(name)
						if p then pin(at, CAT.Goal.col, 8 * s, v.big and icon or "") end
					end
				end
			elseif not gone then
				for _, d in ipairs(World.drawers) do
					if d.p.Parent and d.p.Enabled and World.glows(d) then pin(d.pos, GOLD, (7 + pulse * 3) * s) end
				end
				for _, l in ipairs(World.loose()) do pin(l.pos, GOLD, (7 + pulse * 3) * s) end
				local sure = World.sureSpot
				if sure and not World.glows(sure) then pin(sure.pos, GOLD, (7 + pulse * 3) * s) end
				local b, f, w = World.benchPrompt(), World.safePrompt(), World.wall()
				if b then pin(worldPos(b.Parent), CAT.Goal.col, 8 * s, v.big and "🔨" or "") end
				if f and not workspace:GetAttribute("SafeOpened") then pin(worldPos(f.Parent), CAT.Goal.col, 8 * s, v.big and "🔒" or "") end
				if w and not workspace:GetAttribute("SafeCodeFound") then pin(w.Position, CAT.Code.col, 8 * s, v.big and "#" or "") end
			elseif World.lift() then
				pin(World.lift().Position, GREEN, (9 + pulse * 4) * s)
			end
			for _, pl in ipairs(Players:GetPlayers()) do
				local r = pl ~= LP and find(pl.Character, "HumanoidRootPart")
				if r then pin(r.Position, CAT.Player.col, 7 * s) end
			end
			for _, g in ipairs(Goofs) do pin(g.pos, g.stunned and GOLD or RED, (g.mine and 10 + pulse * 5 or 9) * s, v.big and "👹" or "") end
			for i = n + 1, #v.pins do v.pins[i].Visible = false end
		end
	end
end
function Map.tap(x, z)
	if not isAlive() then return end
	if isHidden() then return toast("Leave the hiding spot first", RED) end
	local at = Vector3.new(x, 1, z)
	if clearOf(at) < 30 then return toast(HIM .. " is right there", RED) end
	for _, rad in ipairs({0, 2, 4, 6, 8, 11, 14}) do
		for a = 0, 330, 30 do
			local p = at + Vector3.new(math.cos(math.rad(a)) * rad, 0, math.sin(math.rad(a)) * rad)
			for _, r in ipairs(Map.rects) do
				if p.X > r.x0 + 1 and p.X < r.x1 - 1 and p.Z > r.z0 + 1 and p.Z < r.z1 - 1 and fits(p) then
					local y = floorAt(p.X, p.Z)
					if y and y > GAME.low and y < 3 then
						go(p)
						return true
					end
				end
			end
			if rad == 0 then break end
		end
	end
	toast("No free place there", RED)
end
local Move = {}
function Move.stamina()
	if not (Move.fn and Move.char == LP.Character) then
		Move.fn, Move.char = nil, LP.Character
		if not getconnections then return end
		for _, k in ipairs(getconnections(RunService.Heartbeat)) do
			local f = k.Function
			if f and (debug.info(f, "s") or ""):find("PlayerController") then
				local up = debug.getupvalues(f)
				local n, cam = TWO and 9 or 11, up[TWO and 17 or 16]
				if type(up[n]) == "boolean" and type(up[n + 1]) == "number" and typeof(cam) == "Instance" and cam:IsA("Camera") then Move.fn, Move.slot = f, n end
			end
		end
		if not Move.fn then Move.char = nil end
	end
	if Move.fn then
		debug.setupvalue(Move.fn, Move.slot + 1, 100)
		debug.setupvalue(Move.fn, Move.slot, false)
	end
end
if INGAME then every(0.4, function() if S.Stamina and isAlive() then Move.stamina() end end) end
function Move.speed()
	local h = hum()
	if not h then return end
	if INGAME then
		local now = h:GetAttribute("BaseWalkSpeed")
		if Move.hum ~= h then Move.hum, Move.base = h, now end
		if now ~= Move.set then Move.base = now end
		if S.Speed then
			Move.set = S.SpeedAmt
			if now ~= S.SpeedAmt then h:SetAttribute("BaseWalkSpeed", S.SpeedAmt) end
		elseif Move.set then
			Move.set = nil
			h:SetAttribute("BaseWalkSpeed", Move.base)
		end
	else
		Move.base = Move.base or h.WalkSpeed
		local fast = S.Speed and not Queue.walking
		if fast then h.WalkSpeed = S.SpeedAmt elseif Move.set then h.WalkSpeed = Move.base end
		Move.set = fast or nil
	end
end
every(0.25, Move.speed)
hooks.Speed, hooks.SpeedAmt = Move.speed, Move.speed
local ghost = {}
local function solidAgain()
	for p in pairs(ghost) do p.CanCollide = true end
	table.clear(ghost)
end
undo.ghost = solidAgain
bind(RunService.Stepped, function()
	if not (S.Noclip or S.Fly or Stay.cf) or not LP.Character or isHidden() then
		if next(ghost) then solidAgain() end
		return
	end
	for _, p in ipairs(LP.Character:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then
			p.CanCollide = false
			ghost[p] = true
		end
	end
end)
function Move.land()
	if Move.lv then
		Move.lv:Destroy()
		Move.at:Destroy()
		Move.lv, Move.at = nil, nil
	end
end
renderStep("PhantomGoofFly", Enum.RenderPriority.Character.Value + 1, function()
	local r, h = root(), hum()
	if not S.Fly or not r or not isAlive() or isHidden() then return Move.land() end
	if not Move.lv or Move.lv.Parent ~= r then
		Move.land()
		Move.at = new("Attachment", {Parent = r})
		Move.lv = new("LinearVelocity", {Attachment0 = Move.at, MaxForce = 1e6, RelativeTo = Enum.ActuatorRelativeTo.World, Parent = r})
	end
	local cam, dir = workspace.CurrentCamera.CFrame, h.MoveDirection
	local f, s = flat(cam.LookVector), flat(cam.RightVector)
	local v = Vector3.zero
	if dir.Magnitude > 0.05 and f.Magnitude > 0.01 then v = cam.LookVector * dir:Dot(f.Unit) + cam.RightVector * dir:Dot(s.Unit) end
	Move.lv.VectorVelocity = v * S.FlyAmt
end)
function Move.jump()
	local h = hum()
	if not h or not INGAME then return end
	if S.Jump then
		h.UseJumpPower = false
		if h.JumpHeight ~= 7.2 then h.JumpHeight = 7.2 end
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		Move.jumps = true
	elseif Move.jumps then
		Move.jumps = nil
		h.JumpHeight = 0
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end
end
function Move.third()
	if S.Third and isAlive() then
		if not Move.cam then Move.cam = {LP.CameraMode, LP.CameraMaxZoomDistance, LP.CameraMinZoomDistance} end
		LP.CameraMode = Enum.CameraMode.Classic
		LP.CameraMaxZoomDistance = math.max(S.ThirdAmt, LP.CameraMinZoomDistance)
		LP.CameraMinZoomDistance = S.ThirdAmt
		LP.CameraMaxZoomDistance = S.ThirdAmt
	elseif Move.cam then
		LP.CameraMinZoomDistance, LP.CameraMaxZoomDistance, LP.CameraMode = Move.cam[3], Move.cam[2], Move.cam[1]
		Move.cam = nil
	end
end
every(0.5, function()
	Move.jump()
	Move.third()
end)
hooks.Jump, hooks.Third, hooks.ThirdAmt = Move.jump, Move.third, Move.third
function Move.options()
	if not MAIN then return end
	local raw = LP:GetAttribute("GameSettings")
	if raw ~= Move.mine then Move.opts = raw end
	local ok, t = pcall(function() return HttpService:JSONDecode(Move.opts or "{}") end)
	if not ok or type(t) ~= "table" then t = {} end
	if not (S.NoShake or S.NoGrain or S.Fov) then
		if Move.mine and raw ~= Move.opts then LP:SetAttribute("GameSettings", Move.opts) end
		Move.mine = nil
		return
	end
	local o = {}
	for k, v in pairs(t) do if type(k) == "string" then o[k] = v end end
	if S.NoShake then o.shake = false end
	if S.NoGrain then o.grain = 0 end
	if S.Fov then o.fov = S.FovAmt end
	Move.mine = HttpService:JSONEncode(o)
	if raw ~= Move.mine then LP:SetAttribute("GameSettings", Move.mine) end
end
every(1, Move.options)
hooks.NoShake, hooks.NoGrain, hooks.Fov, hooks.FovAmt = Move.options, Move.options, Move.options, Move.options
local Light = {was = {}, want = {Brightness = 2, ClockTime = 14, GlobalShadows = false, Ambient = Color3.fromRGB(190, 190, 190), OutdoorAmbient = Color3.fromRGB(190, 190, 190), ExposureCompensation = 0.2}}
function Light.update()
	if S.Bright then
		for k, v in pairs(Light.want) do
			if Lighting[k] ~= v and not (type(v) == "number" and math.abs(Lighting[k] - v) < 0.01) then
				Light.was[k] = Lighting[k]
				Lighting[k] = v
			end
		end
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("PostEffect") and e.Name ~= "SettingsBrightness" and e.Enabled then
				Light.was[e] = true
				e.Enabled = false
			elseif e:IsA("Atmosphere") and e.Density > 0 then
				Light.was[e] = e.Density
				e.Density = 0
			end
		end
	elseif next(Light.was) then
		for k, v in pairs(Light.was) do
			if type(k) == "string" then Lighting[k] = v
			elseif k:IsA("Atmosphere") then k.Density = v
			else k.Enabled = true end
		end
		Light.was = {}
	end
end
every(0.4, Light.update)
hooks.Bright = Light.update
bind(game:GetService("ProximityPromptService").PromptShown, function(p)
	if S.Instant and p.Name ~= "BuyRadar" and p.Name ~= "ShopPrompt" then p.HoldDuration = 0 end
end)
bind(LP.Idled, function()
	if not S.AntiAfk then return end
	local vu = game:GetService("VirtualUser")
	vu:CaptureController()
	vu:ClickButton2(Vector2.new())
end)
undo.move = function()
	S.Speed, S.Fly, S.Jump, S.Third, S.NoShake, S.NoGrain, S.Fov, S.Bright = false, false, false, false, false, false, false, false
	Move.speed()
	Move.land()
	Move.jump()
	Move.third()
	Move.options()
	Light.update()
end
local W, H = 588, 352
local UI = {pages = {}, tabs = 0, order = 0, live = {}}
local wrap = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 8), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false, ZIndex = 10, Parent = gui})
local wrapScale = scaled(wrap)
UI.halo = {}
for i, g in ipairs({{30, 0.95}, {14, 0.89}}) do
	UI.halo[i] = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, g[1], 1, g[1]), BackgroundColor3 = "a", BackgroundTransparency = g[2], ZIndex = i, Parent = wrap}, {corner(20 + g[1] / 2)})
end
local win = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = "bg", BackgroundTransparency = 0.02, Active = true, ZIndex = 3, Parent = wrap}, {corner(20)})
do
	local s = stroke(WHITE, 1.6, 0.05)
	UI.edge = accent(0)
	UI.edge.Parent = s
	s.Parent = win
end
UI.flames, UI.embers = {}, {}
do
	local fire = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = win}, {corner(20)})
	new("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.75, 0), BackgroundColor3 = "a", BorderSizePixel = 0, Parent = fire},
		{new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0.78)})})
	for i = 1, 14 do
		UI.flames[i] = new("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new((i - 0.5) / 14, 0, 1, 26), Size = UDim2.fromOffset(120, 60), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = fire},
			{corner(60), new("UIGradient", {Rotation = 270, Color = "seq", Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.74), NumberSequenceKeypoint.new(0.6, 0.93), NumberSequenceKeypoint.new(1, 1)})})})
	end
	for i = 1, 16 do
		local z = math.random(2, 4)
		local f = new("Frame", {Size = UDim2.fromOffset(z, z), BackgroundColor3 = i % 3 == 0 and "a" or "b", BorderSizePixel = 0, Parent = fire}, {corner(2)})
		UI.embers[i] = {f = f, x = math.random(10, W - 10), y = math.random(0, H), v = math.random(18, 46), w = math.random() * 6}
	end
end
local head = new("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true, ZIndex = 4, Parent = win})
do
	local logo = new("Frame", {Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = WHITE, Parent = head}, {corner(12), accent(60)})
	UI.flame = label(logo, {Position = UDim2.fromOffset(0, -3), Size = UDim2.fromScale(1, 1), Text = "🔥", TextSize = 29, TextTransparency = 0.35, TextXAlignment = CENTER})
	UI.ghost = label(logo, {Size = UDim2.fromScale(1, 1), Text = "👻", TextSize = 21, TextXAlignment = CENTER, ZIndex = 2})
	local row = new("Frame", {Position = UDim2.fromOffset(58, 8), Size = UDim2.fromOffset(400, 21), BackgroundTransparency = 1, Parent = head},
		{new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9)})})
	local t = label(row, {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Text = "Phantom Goof Hub", Font = F.black, TextSize = 19, TextColor3 = WHITE, LayoutOrder = 1})
	local badge = new("Frame", {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundColor3 = WHITE, LayoutOrder = 2, Parent = row},
		{corner(9), new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})})
	tint(badge, "BackgroundColor3", "card")
	stroke("line", 1, 0.3).Parent = badge
	label(badge, {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Text = "FREE VERSION", Font = F.black, TextSize = 10, TextColor3 = "b"})
	UI.shine = new("UIGradient", {Parent = t})
	local function f() UI.shine.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.35, C.b), ColorSequenceKeypoint.new(0.6, C.a), ColorSequenceKeypoint.new(1, WHITE)}) end
	f()
	tinted[#tinted + 1] = f
	UI.sub = label(head, {Position = UDim2.fromOffset(58, 29), Size = UDim2.fromOffset(330, 14), Text = "GOOF", TextSize = 11, TextColor3 = "sub"})
	local chip = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -54, 0, 15), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = "card", BackgroundTransparency = 0.3, Parent = head}, {corner(12), stroke("line", 1, 0.6)})
	UI.fps = label(chip, {Size = UDim2.fromScale(1, 1), TextSize = 11, Font = F.bold, TextXAlignment = CENTER, Text = "60 fps"})
	UI.people = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -120, 0, 15), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = "card", BackgroundTransparency = 0.3, Visible = false, Parent = head},
		{corner(12), stroke("line", 1, 0.6), new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)})})
	UI.peopleDot = new("Frame", {Size = UDim2.fromOffset(7, 7), BackgroundColor3 = GREEN, LayoutOrder = 1, Parent = UI.people}, {corner(4)})
	UI.peopleText = label(UI.people, {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), TextSize = 11, Font = F.bold, LayoutOrder = 2})
	UI.min = new("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -13, 0, 11), Size = UDim2.fromOffset(33, 31), BackgroundColor3 = "card", BackgroundTransparency = 0.2, Text = "–", Font = F.black, TextSize = 18, TextColor3 = "text", AutoButtonColor = false, ZIndex = 6, Parent = head}, {corner(11), stroke("line", 1, 0.5)})
end
draggable(head, wrap)
local side = new("Frame", {Position = UDim2.fromOffset(10, 58), Size = UDim2.fromOffset(116, H - 86), BackgroundTransparency = 1, ZIndex = 4, Parent = win})
local marker = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = WHITE, ZIndex = 1, Parent = side}, {corner(11), accent(20)})
local body = new("Frame", {Position = UDim2.fromOffset(134, 58), Size = UDim2.fromOffset(W - 144, H - 86), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4, Parent = win})
do
	local link = "https://discord.gg/N3phTc7mke"
	local foot = new("TextButton", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -7), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 4, Parent = win},
		{new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)})})
	label(foot, {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), RichText = true, Text = "<u>" .. link .. "</u>", Font = F.bold, TextSize = 11, TextColor3 = "b", LayoutOrder = 1})
	label(foot, {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Text = "Join for more!", Font = F.bold, TextSize = 11, TextColor3 = "text", LayoutOrder = 2})
	function UI.invite(yes, no, col)
		local copy = setclipboard or toclipboard
		local ok = copy ~= nil and pcall(copy, link)
		toast(ok and yes or no, col or (ok and GREEN or RED))
	end
	bind(foot.Activated, function()
		play("clickfast.wav", 0.3)
		UI.invite("Invite copied, paste it in your browser", "Your executor can't copy, type it in by hand")
	end)
end
function UI.show(id)
	if UI.open == id then return end
	UI.open = id
	for k, p in pairs(UI.pages) do
		local on = k == id
		p.frame.Visible = on
		tween(p.text, 0.2, {TextColor3 = on and WHITE or C.sub})
		if on then
			tween(marker, 0.38, {Position = UDim2.fromOffset(0, p.y)}, Enum.EasingStyle.Back)
			p.frame.Position = UDim2.fromOffset(0, 26)
			tween(p.frame, 0.38, {Position = UDim2.fromOffset(0, 0)})
		end
	end
end
local function nextOrder() UI.order = UI.order + 1 return UI.order end
function UI.page(id, icon, text)
	local y = UI.tabs * 29.5
	UI.tabs = UI.tabs + 1
	local b = new("TextButton", {Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2, Parent = side})
	label(b, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 20, 1, 0), Text = icon, TextSize = 14, TextXAlignment = CENTER})
	local t = label(b, {Position = UDim2.fromOffset(37, 0), Size = UDim2.new(1, -38, 1, 0), Text = text, TextSize = 13, Font = F.bold, TextColor3 = C.sub})
	tinted[#tinted + 1] = function() t.TextColor3 = UI.open == id and WHITE or C.sub end
	local f = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.4, ScrollBarImageColor3 = "b",
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = body,
	}, {new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}), new("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingLeft = UDim.new(0, 1), PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 10)})})
	UI.pages[id] = {frame = f, text = t, y = y}
	bind(b.Activated, function()
		play("clickfast.wav", 0.25)
		UI.show(id)
	end)
	return f
end
function UI.card(pg, h, button)
	return new(button and "TextButton" or "Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = "card", BackgroundTransparency = 0.28, LayoutOrder = nextOrder(), Parent = pg}, {corner(12), stroke("line", 1, 0.72)})
end
function UI.heading(pg, text)
	return label(pg, {Size = UDim2.new(1, 0, 0, 18), Text = text:upper(), TextSize = 10, Font = F.black, TextColor3 = "b", LayoutOrder = nextOrder()})
end
function UI.squish(b)
	local s = new("UIScale", {Parent = b})
	bind(b.InputBegan, function(i) if isPress(i) then tween(s, 0.1, {Scale = 0.96}) end end)
	bind(b.InputEnded, function(i) if isPress(i) then tween(s, 0.3, {Scale = 1}, Enum.EasingStyle.Back) end end)
end
function UI.toggle(pg, title, desc, key)
	local r = UI.card(pg, desc and 44 or 36, true)
	r.Text, r.AutoButtonColor = "", false
	UI.squish(r)
	label(r, {Position = UDim2.fromOffset(13, desc and 6 or 0), Size = UDim2.new(1, -72, 0, desc and 17 or 36), Text = title, Font = F.bold})
	if desc then label(r, {Position = UDim2.fromOffset(13, 23), Size = UDim2.new(1, -72, 0, 14), Text = desc, TextSize = 11, TextColor3 = "sub", TextTruncate = Enum.TextTruncate.AtEnd}) end
	local tr = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 23), BackgroundColor3 = "off", Parent = r}, {corner(12)})
	local fill = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = tr}, {corner(12), accent(0)})
	local knob = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(17, 17), BackgroundColor3 = WHITE, ZIndex = 2, Parent = tr}, {corner(9)})
	onSetting(key, function(v)
		tween(fill, 0.2, {BackgroundTransparency = v and 0 or 1})
		tween(knob, 0.3, {Position = UDim2.new(0, v and 30 or 12, 0.5, 0)}, Enum.EasingStyle.Back)
	end)
	bind(r.Activated, function()
		setS(key, not S[key])
		play("switch.wav", 0.3, S[key] and 1.15 or 0.9)
	end)
	return r
end
function UI.slider(pg, title, key, lo, hi, stepBy, unit)
	local r = UI.card(pg, 50)
	label(r, {Position = UDim2.fromOffset(13, 7), Size = UDim2.new(1, -110, 0, 16), Text = title, Font = F.bold})
	local val = label(r, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -13, 0, 7), Size = UDim2.fromOffset(90, 16), Font = F.bold, TextSize = 12, TextColor3 = "b", TextXAlignment = Enum.TextXAlignment.Right})
	local bar = new("Frame", {Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -32, 0, 6), BackgroundColor3 = "off", Parent = r}, {corner(3)})
	local fill = new("Frame", {BackgroundColor3 = WHITE, Parent = bar}, {corner(3), accent(0)})
	local knob = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(17, 17), BackgroundColor3 = WHITE, ZIndex = 2, Parent = bar}, {corner(9)})
	local hit = new("TextButton", {Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = r})
	onSetting(key, function(v)
		local a = math.clamp((v - lo) / (hi - lo), 0, 1)
		val.Text = (stepBy < 1 and ("%.2f"):format(v) or tostring(v)) .. (unit or "")
		tween(fill, 0.12, {Size = UDim2.fromScale(a, 1)}, Enum.EasingStyle.Quad)
		tween(knob, 0.12, {Position = UDim2.fromScale(a, 0.5)}, Enum.EasingStyle.Quad)
	end)
	bind(hit.InputBegan, function(i)
		if not isPress(i) then return end
		pg.ScrollingEnabled = false
		tween(knob, 0.15, {Size = UDim2.fromOffset(22, 22)})
		local function move(x)
			local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			setS(key, math.clamp(math.floor((lo + (hi - lo) * a) / stepBy + 0.5) * stepBy, lo, hi))
		end
		move(i.Position.X)
		local c1, c2
		c1 = UIS.InputChanged:Connect(function(j) if j == i or (j.UserInputType == Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch) then move(j.Position.X) end end)
		c2 = UIS.InputEnded:Connect(function(j)
			if j == i or (isPress(j) and i.UserInputType ~= Enum.UserInputType.Touch) then
				c1:Disconnect()
				c2:Disconnect()
				pg.ScrollingEnabled = true
				tween(knob, 0.25, {Size = UDim2.fromOffset(17, 17)}, Enum.EasingStyle.Back)
			end
		end)
	end)
	return r
end
function UI.button(parent, title, cb, plain, props)
	local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = plain and "card" or WHITE, BackgroundTransparency = plain and 0.2 or 0, Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(), Parent = parent}, {corner(12)})
	for k, v in pairs(props or {}) do b[k] = v end
	if plain then stroke("line", 1, 0.45).Parent = b else accent(15).Parent = b end
	local t = label(b, {Size = UDim2.fromScale(1, 1), Text = title, Font = F.bold, TextSize = plain and 12 or 13, TextColor3 = plain and "text" or WHITE, TextXAlignment = CENTER, ZIndex = 2})
	UI.squish(b)
	bind(b.Activated, function()
		play("clickfast.wav", 0.3)
		cb()
	end)
	return b, t
end
function UI.row(pg, list, h)
	local g = new("Frame", {Size = UDim2.new(1, 0, 0, h or 36), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = pg})
	for i, it in ipairs(list) do
		UI.button(g, it[1], it[2], it[3] ~= false, {Size = UDim2.new(1 / #list, -6 * (#list - 1) / #list, 1, 0), Position = UDim2.new((i - 1) / #list, (i - 1) * 6 / #list, 0, 0)})
	end
	return g
end
function UI.segments(pg, key, names)
	local r = new("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = "card", BackgroundTransparency = 0.25, LayoutOrder = nextOrder(), Parent = pg}, {corner(13), stroke("line", 1, 0.6)})
	local pill = new("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1 / #names, -8, 1, -8), BackgroundColor3 = WHITE, Parent = r}, {corner(10), accent(15)})
	local texts = {}
	for i, n in ipairs(names) do
		local b = new("TextButton", {Position = UDim2.fromScale((i - 1) / #names, 0), Size = UDim2.fromScale(1 / #names, 1), BackgroundTransparency = 1, Font = F.bold, TextSize = 12, TextColor3 = C.sub, ZIndex = 2, Parent = r})
		put(b, n)
		texts[i] = b
		bind(b.Activated, function()
			setS(key, i)
			play("switch.wav", 0.3, 0.9 + i * 0.1)
		end)
	end
	onSetting(key, function(v)
		tween(pill, 0.34, {Position = UDim2.new((v - 1) / #names, 4, 0, 4)}, Enum.EasingStyle.Back)
		for i, b in ipairs(texts) do tween(b, 0.2, {TextColor3 = i == v and WHITE or C.sub}) end
	end)
	return r
end
function UI.tiles(pg, list, perRow)
	local rows = math.ceil(#list / perRow)
	local g = new("Frame", {Size = UDim2.new(1, 0, 0, rows * 38 + (rows - 1) * 6), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = pg},
		{new("UIGridLayout", {CellSize = UDim2.new(1 / perRow, -6 * (perRow - 1) / perRow, 0, 38), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder})})
	for i, it in ipairs(list) do
		local b = new("TextButton", {BackgroundColor3 = it.col, BackgroundTransparency = 0.9, Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = g}, {corner(11)})
		local st = stroke(it.col, 1.3, 0.2)
		st.Parent = b
		local dot = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = it.col, Parent = b}, {corner(5)})
		local t = label(b, {Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -30, 1, 0), Text = it.name, TextSize = 12, Font = F.bold, TextColor3 = C.text, TextTruncate = Enum.TextTruncate.AtEnd})
		UI.squish(b)
		onSetting(it.key, function(v)
			tween(b, 0.2, {BackgroundTransparency = v and 0.78 or 0.95})
			tween(st, 0.2, {Transparency = v and 0.15 or 0.82})
			tween(dot, 0.2, {BackgroundTransparency = v and 0 or 0.7})
			tween(t, 0.2, {TextColor3 = v and C.text or C.sub})
		end)
		bind(b.Activated, function()
			setS(it.key, not S[it.key])
			play("switch.wav", 0.3, S[it.key] and 1.15 or 0.9)
		end)
	end
	return g
end
function UI.chips(pg, title, names)
	local c = UI.card(pg, 58)
	label(c, {Position = UDim2.fromOffset(13, 6), Size = UDim2.new(1, -26, 0, 14), Text = title, TextSize = 10, Font = F.black, TextColor3 = "b"})
	local chips = {}
	for i, n in ipairs(names) do
		local f = new("Frame", {Position = UDim2.new((i - 1) / #names, i == 1 and 11 or 11 - (i - 1) * 3, 0, 25), Size = UDim2.new(1 / #names, -9, 0, 25), BackgroundColor3 = "off", BackgroundTransparency = 0.35, Parent = c}, {corner(9)})
		local fill = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = f}, {corner(9), accent(20)})
		local t = label(f, {Size = UDim2.fromScale(1, 1), Text = n, TextSize = 11, Font = F.bold, TextXAlignment = CENTER, TextTransparency = 0.45, ZIndex = 2})
		chips[n] = {fill = fill, text = t}
	end
	return function(n, got, text)
		local x = chips[n]
		if text then put(x.text, text) end
		if x.got == got then return end
		x.got = got
		tween(x.fill, 0.3, {BackgroundTransparency = got and 0 or 1})
		tween(x.text, 0.3, {TextTransparency = got and 0 or 0.45})
	end
end
function UI.values(pg, names)
	local g = new("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = pg})
	local vals = {}
	for i, n in ipairs(names) do
		local f = new("Frame", {Position = UDim2.new(({0, 0.44, 0.74})[i], i > 1 and 6 or 0, 0, 0), Size = UDim2.new(({0.44, 0.3, 0.26})[i], i > 1 and -6 or 0, 1, 0), BackgroundColor3 = "card", BackgroundTransparency = 0.28, Parent = g}, {corner(12), stroke("line", 1, 0.72)})
		label(f, {Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -14, 0, 12), Text = n, TextSize = 10, Font = F.black, TextColor3 = "b"})
		vals[i] = label(f, {Position = UDim2.fromOffset(12, 21), Size = UDim2.new(1, -14, 0, 22), TextSize = 14, Font = F.bold, TextTruncate = Enum.TextTruncate.AtEnd})
	end
	return vals
end
function UI.big(pg, icon, title, get, press)
	local big = new("TextButton", {Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = "card", BackgroundTransparency = 0.15, Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = nextOrder(), Parent = pg}, {corner(16), stroke("line", 1.4, 0.35)})
	local glow = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = big}, {corner(16), accent(15)})
	label(big, {Position = UDim2.fromOffset(14, 0), Size = UDim2.new(0, 36, 1, 0), Text = icon, TextSize = 26, TextXAlignment = CENTER, ZIndex = 3})
	label(big, {Position = UDim2.fromOffset(60, 12), Size = UDim2.new(1, -140, 0, 20), Text = title, Font = F.black, TextSize = 17, TextColor3 = WHITE, ZIndex = 3})
	local t2 = label(big, {Position = UDim2.fromOffset(60, 32), Size = UDim2.new(1, -140, 0, 16), TextSize = 11, TextColor3 = WHITE, TextTransparency = 0.15, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3})
	local st = label(big, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0), Size = UDim2.new(0, 60, 1, 0), Font = F.black, TextSize = 16, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3})
	UI.squish(big)
	local was
	local function show()
		local on, sub, word = get()
		put(t2, sub)
		put(st, word or (on and "ON" or "OFF"))
		if on ~= was then
			was = on
			tween(glow, 0.3, {BackgroundTransparency = on and 0 or 1})
		end
	end
	onSetting("AutoWin", show)
	onSetting("Join", show)
	UI.live[#UI.live + 1] = show
	bind(big.Activated, function()
		local on = get()
		play("switch.wav", 0.4, on and 0.9 or 1.2)
		press(on and true or false)
		show()
	end)
end
function UI.chapter(pg, n, sub)
	local here = n == 1 and MAIN or n == 2 and TWO
	UI.big(pg, "🏆", LOBBY and "AUTO FARM CHAPTER " .. n or "AUTO WIN", function()
		local on = S.AutoWin and (here or LOBBY and S.Join > 1 and (S.Join == 3 and 1 or Queue.chapter()) == n) or false
		return on, on and Auto.msg or sub
	end, function(on)
		if here then return setS("AutoWin", not on) end
		if not LOBBY then return toast("This one is for chapter " .. n, RED) end
		if on then
			setS("Join", 1)
			setS("AutoWin", false)
			return
		end
		setS("Chapter", n)
		if S.Join == 1 or n == 2 then setS("Join", 2) end
		setS("AutoWin", true)
	end)
end
function UI.status(pg, n)
	local here = n == 1 and MAIN or n == 2 and TWO
	local c = UI.card(pg, 30)
	new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 13, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = here and GREEN or GOLD, Parent = c}, {corner(4)})
	label(c, {Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -40, 1, 0), TextSize = 11, Font = F.bold, TextTruncate = Enum.TextTruncate.AtEnd,
		Text = here and "You are in chapter " .. n .. ", everything here works right now" or (LOBBY and "Works in chapter " .. n .. ": take an elevator and pick it there" or "Works in chapter " .. n .. ", you are in the other one")})
end
function UI.kinds(pg, list)
	local t = {}
	for i, x in ipairs(list) do t[i] = {key = x[3] or CAT[x[1]].key, col = CAT[x[1]].col, name = x[2]} end
	UI.tiles(pg, t, 2)
end
function UI.jump(n, get)
	return function()
		if not (n == 1 and MAIN or n == 2 and TWO) then return toast("Only inside chapter " .. n, RED) end
		local at = isAlive() and get()
		if not at then return toast("Not available right now", RED) end
		if isHidden() then return toast("Leave the hiding spot first", RED) end
		if clearOf(at) < 30 then return toast(HIM .. " is right there", RED) end
		local p = standNear(at, {4, 5, 3, 6, 8})
		if p then go(p, at) end
	end
end
do
	local function goal(name) return function() local _, at = Two.prop(name) return at end end
	UI.places = {{
		{"Workbench", UI.jump(1, function() local p = World.benchPrompt() return p and worldPos(p.Parent) end)},
		{"Safe", UI.jump(1, function() local p = World.safePrompt() return p and worldPos(p.Parent) end)},
		{"Safe code", UI.jump(1, function() local w = World.wall() return w and w.Position + w.CFrame.LookVector * 4 end)},
		{"Gun part", UI.jump(1, function()
			for _, d in ipairs(World.drawers) do if isOpen(d) and World.glows(d) then return d.pos end end
			return World.sureSpot and World.sureSpot.pos
		end)},
		{"Elevator", UI.jump(1, function() local z = World.lift() return z and z.Position end)},
	}, {
		{"Breaker box", UI.jump(2, goal("BreakerBox"))},
		{"Workbench", UI.jump(2, goal("HammerBench"))},
		{"Cracked wall", UI.jump(2, goal("BreakableWall"))},
	}}
end
function UI.got(n)
	local k, now = "End" .. n, LP:GetAttribute(n == 1 and "Endings" or "Ch2Endings")
	if LOBBY and now and S[k] ~= LP.UserId .. "|" .. now then S[k], saveAt = LP.UserId .. "|" .. now, os.clock() + 0.6 end
	return S[k]:match("^" .. LP.UserId .. "|(.*)$") or ""
end
if LOBBY then every(2, function() UI.got(1) UI.got(2) end) end
function UI.ending(pg, n, key, icon, name, how)
	local c = UI.card(pg, 46)
	label(c, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 26, 1, 0), Text = icon, TextSize = 17, TextXAlignment = CENTER})
	local t = label(c, {Position = UDim2.fromOffset(44, 7), Size = UDim2.new(1, -140, 0, 17), Text = name, Font = F.bold})
	label(c, {Position = UDim2.fromOffset(44, 24), Size = UDim2.new(1, -140, 0, 14), Text = how, TextSize = 11, TextColor3 = "sub", TextTruncate = Enum.TextTruncate.AtEnd})
	local place = {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(82, 28)}
	UI.button(c, "👑 Premium", function() UI.invite("Get Premium in our Discord, the invite is copied", "Get Premium in our Discord: discord.gg/N3phTc7mke", GOLD) end, true, place)
	UI.live[#UI.live + 1] = function() put(t, name .. (("," .. UI.got(n) .. ","):find("," .. key .. ",", 1, true) and "  ✅" or "")) end
end
function UI.spots(pg, n)
	local row = {}
	for i, x in ipairs(UI.places[n]) do
		row[#row + 1] = x
		if #row == 3 or i == #UI.places[n] then
			UI.row(pg, row)
			row = {}
		end
	end
end
do
	local pg = UI.page("home", "🏠", "Home")
	UI.big(pg, "🏆", LOBBY and "AUTO FARM" or "AUTO WIN", function()
		return S.AutoWin and (INGAME or S.Join > 1) or false,
			Auto.msg or (MAIN and "Parts, safe, gun, Gofan and the elevator, all by itself" or (TWO and "Fuses, hammer, wall, sewer and forest, all by itself" or "Solo elevator, then wins the run by itself"))
	end, function(on)
		if INGAME then return setS("AutoWin", not on) end
		if on then
			setS("Join", 1)
			setS("AutoWin", false)
		else
			setS("AutoWin", true)
			if S.Join == 1 then setS("Join", 2) end
		end
	end)
	if INGAME then
		if MAIN then
			local chip = UI.chips(pg, "GUN PARTS", PARTS)
			UI.live[#UI.live + 1] = function()
				local p = World.parts()
				for _, n in ipairs(PARTS) do chip(n, p.gunOut or p.have[n] ~= nil) end
			end
		else
			local chip = UI.chips(pg, "BASEMENT", {"Fuses", "Head", "Handle", "Hammer", "Wall"})
			UI.live[#UI.live + 1] = function()
				local h, built = Two.have(), Two.is("HammerBuilt") == true
				local n, all, hits = (Two.is("FusesIn") or 0) + (h.Fuse or 0), Two.need("Fuses", 5), Two.is("WallHits") or 0
				chip("Fuses", n >= all, ("Fuses %d/%d"):format(n, all))
				chip("Head", built or Two.is("BenchHammerHead") == true or h.HammerHead ~= nil)
				chip("Handle", built or Two.is("BenchHammerHandle") == true or h.HammerHandle ~= nil)
				chip("Hammer", built)
				chip("Wall", Two.is("WallBroken") == true, ("Wall %d/%d"):format(hits, Two.need("WallHits", 9)))
			end
		end
		local vals = UI.values(pg, {HIM:upper(), TWO and "POWER" or "SAFE CODE", "LIVES"})
		UI.live[#UI.live + 1] = function()
			local x = Goofs[1]
			put(vals[1], x and ("%dm, %s"):format(x.dist, x.awake and (WORDS[x.state] or "awake") or "asleep") or (workspace:GetAttribute("GofanDefeated") and "defeated" or "not here"))
			put(vals[2], TWO and (Two.is("PowerOn") and "on" or "off") or World.code() or "?")
			vals[3].Text = string.rep("❤️", LP:GetAttribute("Lives") or 0)
		end
		UI.row(pg, {{"Escape now", function() if not Guard.run() then toast("No safer place right now", RED) end end}, {"Hide now", function() task.spawn(Hide.now) end}, {"Leave hiding", Hide.leave}})
	else
		UI.heading(pg, "Where to")
		UI.segments(pg, "Join", {"Off", "Solo", "Custom", "Hard"})
		UI.heading(pg, "Which chapter (custom games only have the first)")
		UI.segments(pg, "Chapter", {"Chapter 1", "Chapter 2"})
		UI.heading(pg, "When a run is over")
		UI.segments(pg, "After", {"Stay", "Play again", "Lobby"})
		local c = UI.card(pg, 40)
		local t = label(c, {Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -26, 1, 0), TextSize = 12, Font = F.bold})
		UI.live[#UI.live + 1] = function() put(t, ("Tokens %s   ·   Wins with this hub %d"):format(tostring(LP:GetAttribute("Tokens") or 0), S.Wins)) end
	end
end
do
	local pg = UI.page("one", "🏨", "Chapter 1")
	UI.chapter(pg, 1, "Parts, safe, gun, Gofan and the elevator, all by itself")
	UI.status(pg, 1)
	UI.heading(pg, "Unlock the 3 endings")
	UI.ending(pg, 1, "Escaped", "🚪", "Escaped", "Shoot Gofan and get out in time")
	UI.ending(pg, 1, "LeftBehind", "🔥", "Left Behind", "Shoot Gofan and let the elevator leave")
	UI.ending(pg, 1, "Betrayal", "💔", "Betrayal", "Shoot your teammate instead, needs 2 players")
	UI.heading(pg, "Show through walls")
	UI.kinds(pg, {{"Goof", "Gofan"}, {"Part", "Gun parts", "EspPart"}, {"Goal", "Bench, safe, lift", "EspGoal"}, {"Code", "Safe code"}, {"Drawer", "Drawers to check"}, {"Hide", "Hiding spots"}})
	UI.heading(pg, "Go there")
	UI.spots(pg, 1)
	UI.heading(pg, "Single steps, if you don't want the full auto win")
	UI.toggle(pg, "Find the gun parts", "Searches every drawer, the glowing one first", "AutoParts")
	UI.toggle(pg, "Open the safe", "Reads the code off the wall and takes the bullets", "AutoSafe")
	UI.toggle(pg, "Use the workbench", "Drops off the parts and crafts the gun", "AutoBench")
	UI.toggle(pg, "Shoot Gofan", "Gets behind him, shoots and refills the gun", "AutoShoot")
	UI.toggle(pg, "Take the elevator", "Gets in as soon as it opens", "AutoEscape")
	UI.heading(pg, "When a run is over")
	UI.segments(pg, "After", {"Stay", "Play again", "Lobby"})
	UI.heading(pg, "In the lobby, get in this elevator")
	UI.segments(pg, "Join", {"Off", "Solo", "Custom", "Hard"})
	UI.heading(pg, "Custom game (for fun, the game gives no tokens)")
	UI.slider(pg, "Gofans", "CGoofs", 1, 6, 1)
	UI.slider(pg, "Gofan speed", "CSpeed", 0.5, 2, 0.05, "x")
	UI.slider(pg, "His hearing", "CHear", 0.5, 3, 0.05, "x")
	UI.toggle(pg, "Hiding allowed", nil, "CHide")
end
do
	local pg = UI.page("two", "🦆", "Chapter 2")
	UI.chapter(pg, 2, "Fuses, hammer, wall, sewer and forest, all by itself")
	UI.status(pg, 2)
	UI.heading(pg, "Premium wins this chapter in 5 seconds")
	UI.heading(pg, "Unlock the 2 endings")
	UI.ending(pg, 2, "Escaped", "🚪", "Escaped", "Get out through the sewer")
	UI.ending(pg, 2, "LeftBehind", "🔥", "Left Behind", "Stay when a teammate gets out, needs 2 players")
	UI.heading(pg, "Show through walls")
	UI.kinds(pg, {{"Goof", "Mr. Quacker"}, {"Part", "Fuses, hammer", "EspFuse"}, {"Goal", "Box, bench, wall", "EspPlace"}, {"Hide", "Hiding spots"}})
	UI.heading(pg, "Go there")
	UI.spots(pg, 2)
	UI.heading(pg, "When a run is over")
	UI.segments(pg, "After", {"Stay", "Play again", "Lobby"})
	UI.heading(pg, "Works in chapter 2 too")
	for _, x in ipairs({{"🛡️", "Safety", "Escape from Quacker, holding your breath, warnings"}, {"🗺️", "Map", "All rooms and pieces, tap it to go there"}, {"🏃", "Player", "Speed, fly, walk through walls, endless stamina"}}) do
		local c = UI.card(pg, 40)
		label(c, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 24, 1, 0), Text = x[1], TextSize = 15, TextXAlignment = CENTER})
		label(c, {Position = UDim2.fromOffset(42, 5), Size = UDim2.new(1, -52, 0, 15), Text = x[2], TextSize = 12, Font = F.bold})
		label(c, {Position = UDim2.fromOffset(42, 20), Size = UDim2.new(1, -52, 0, 14), Text = x[3], TextSize = 11, TextColor3 = "sub"})
	end
end
do
	local pg = UI.page("safe", "🛡️", "Safety")
	UI.toggle(pg, "Escape from " .. HIM, "Moves you far away before he grabs you", "Guard")
	UI.slider(pg, "Escape when he chases you within", "GuardDist", 25, 110, 5, " studs")
	UI.toggle(pg, "Also when he only walks by", "Leaves at 40 studs, good for being away", "GuardNear")
	UI.toggle(pg, "Hold my breath", "Wins the breath minigame when he checks your spot", "AutoBreath")
	UI.toggle(pg, "Tase him when he chases me", "Needs a taser, and only when escaping above is off", "AutoTaser")
	UI.row(pg, {{"Escape now", function() if not Guard.run() then toast("No safer place right now", RED) end end}, {"Hide now", function() task.spawn(Hide.now) end}, {"Leave hiding", Hide.leave}})
	UI.heading(pg, "Warnings")
	UI.toggle(pg, "Warn me when he is close", nil, "Alerts")
	UI.toggle(pg, "Sound", nil, "AlertSound")
	UI.toggle(pg, "Red screen edges", nil, "AlertEdge")
	UI.toggle(pg, "Vibrate", nil, "AlertBuzz")
end
do
	local pg = UI.page("esp", "👁️", "ESP")
	UI.toggle(pg, "Show things through walls", nil, "Esp")
	local list = {}
	for _, c in ipairs(CATS) do if not (TWO and c.hotel) then list[#list + 1] = c end end
	UI.tiles(pg, list, 2)
	UI.heading(pg, TWO and "Gold: something to pick up.  Blue: where it goes" or "Gold: a part for sure.  Orange: nobody looked in there yet")
	UI.toggle(pg, "Outlines", TWO and "Glow around Quacker, pieces and players" or "Glow around Gofan and players", "EspGlow")
	UI.toggle(pg, "Line to " .. HIM, nil, "EspLine")
	UI.slider(pg, "Range", "EspRange", 50, 600, 25, " studs")
	UI.slider(pg, "Text size", "EspText", 9, 20, 1)
end
do
	local pg = UI.page("map", "🗺️", "Map")
	local c = UI.card(pg, 262)
	local area = new("TextButton", {Size = UDim2.new(1, -128, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = c})
	UI.mapArea = area
	local tip = label(area, {Size = UDim2.fromScale(1, 1), Text = INGAME and "Drawing the map" or "The map works inside the hotel", TextColor3 = "sub", TextXAlignment = CENTER})
	UI.mapTip = tip
	local right = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, 114, 1, -16), BackgroundTransparency = 1, Parent = c}, {new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder})})
	local size = {Size = UDim2.new(1, 0, 0, TWO and 27 or 30)}
	for _, x in ipairs(UI.places[TWO and 2 or 1]) do UI.button(right, x[1], x[2], true, size) end
	if #UI.places[TWO and 2 or 1] < 6 then
		UI.button(right, "Teammate", UI.jump(TWO and 2 or 1, function()
			for _, pl in ipairs(Players:GetPlayers()) do
				local r = pl ~= LP and find(pl.Character, "HumanoidRootPart")
				if r then return r.Position end
			end
		end), true, size)
	end
	label(right, {Size = UDim2.new(1, 0, 0, TWO and 22 or 30), Text = "Tap the map\nto go there", TextSize = 10, TextColor3 = "sub", TextXAlignment = CENTER, LayoutOrder = 999})
	UI.toggle(pg, "Small map on the screen", "Drag it wherever you like", "Mini")
end
do
	local pg = UI.page("player", "🏃", "Player")
	UI.toggle(pg, "Endless stamina", nil, "Stamina")
	UI.toggle(pg, "Walk speed", "Fast steps are loud, he hears them", "Speed")
	UI.slider(pg, "Speed", "SpeedAmt", 16, 80, 1)
	UI.toggle(pg, "Walk through walls", nil, "Noclip")
	UI.toggle(pg, "Fly", "Look up or down to climb and sink", "Fly")
	UI.slider(pg, "Fly speed", "FlyAmt", 15, 120, 5)
	UI.toggle(pg, "Jumping", "The game normally blocks it", "Jump")
	UI.toggle(pg, "Third person", nil, "Third")
	UI.slider(pg, "Camera distance", "ThirdAmt", 5, 25, 1, " studs")
	UI.toggle(pg, "No waiting on buttons", "Doors, drawers and beds react at once", "Instant")
	UI.heading(pg, "Picture")
	UI.toggle(pg, "Full brightness", "Works in the blackout too", "Bright")
	if not TWO then
		UI.toggle(pg, "No camera shake", nil, "NoShake")
		UI.toggle(pg, "No film grain", nil, "NoGrain")
		UI.toggle(pg, "Wide view", nil, "Fov")
		UI.slider(pg, "Field of view", "FovAmt", 70, 100, 1)
	end
end
do
	local pg = UI.page("set", "⚙️", "Settings")
	UI.heading(pg, "Colour")
	local names = {}
	for i, t in ipairs(THEMES) do names[i] = t.name end
	UI.segments(pg, "Theme", names)
	UI.slider(pg, "Window size", "UiScale", 70, 130, 5, "%")
	UI.toggle(pg, "Come back after a teleport", "Needed for farming run after run", "Reload")
	UI.toggle(pg, "Don't get kicked for being away", nil, "AntiAfk")
	UI.button(pg, "Reset all settings", function()
		for k, v in pairs(DEFAULTS) do if not KEEP[k] then setS(k, v) end end
		toast("Everything is back to normal", GREEN)
	end, true)
	UI.button(pg, "Close the hub completely", function() Hub.Unload() end, true)
end
function Lang.pick(quiet)
	local code = Lang.wanted()
	if code == Lang.now and (code == "en" or Lang.fresh) then return end
	if code == "en" then return Lang.use(code, {}) end
	task.spawn(function()
		local data = Lang.load()
		if not alive or Lang.wanted() ~= code then return end
		local i = data and table.find(data.langs, code)
		if not i then return quiet or toast("This language couldn't be loaded, try again in a moment", RED) end
		local words = {}
		for text, list in pairs(data.texts) do words[text] = list[i] end
		Lang.use(code, words)
		Lang.fresh = true
		pcall(function() writefile(Lang.file, HttpService:JSONEncode({id = data.id, code = code, words = words})) end)
	end)
end
do
	local pg = UI.page("lang", "🌐", "Language")
	local fills = {}
	local function choice(parent, code, name, props)
		local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = "card", BackgroundTransparency = 0.28, Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(), Parent = parent}, {corner(11), stroke("line", 1, 0.6)})
		for k, v in pairs(props or {}) do b[k] = v end
		fills[code] = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = b}, {corner(11), accent(15)})
		label(b, {Size = UDim2.fromScale(1, 1), Text = name, Font = F.bold, TextSize = 12, TextXAlignment = CENTER, ZIndex = 2})
		UI.squish(b)
		bind(b.Activated, function()
			play("switch.wav", 0.3, 1.1)
			setS("Language", code)
		end)
	end
	UI.heading(pg, "Language")
	choice(pg, "auto", "Same as my Roblox app")
	local rows = math.ceil(#Lang.names / 3)
	local g = new("Frame", {Size = UDim2.new(1, 0, 0, rows * 42 - 6), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = pg})
	for i, n in ipairs(Lang.names) do
		local x, y = (i - 1) % 3, math.floor((i - 1) / 3)
		choice(g, n[1], n[2], {Size = UDim2.new(1 / 3, -4, 0, 36), Position = UDim2.new(x / 3, x * 2, 0, y * 42)})
	end
	onSetting("Language", function(v)
		for code, f in pairs(fills) do tween(f, 0.2, {BackgroundTransparency = code == v and 0 or 1}) end
	end)
end
hooks.Language = function() Lang.pick() end
Lang.pick(true)
local mini = new("Frame", {Position = UDim2.fromOffset(S.MiniX, S.MiniY), Size = UDim2.fromOffset(152, 146), BackgroundColor3 = "bg", BackgroundTransparency = 0.25, Active = true, Visible = false, ZIndex = 5, Parent = gui}, {corner(14), stroke("line", 1.2, 0.35)})
scaled(mini)
draggable(mini, mini, nil, function()
	setS("MiniX", math.floor(mini.Position.X.Offset))
	setS("MiniY", math.floor(mini.Position.Y.Offset))
end)
if INGAME then
	task.spawn(function()
		local count = 0
		while alive do
			if (#World.drawers > 0 or #Two.areas > 0) and pcall(Map.read) and Map.box and #Map.rects ~= count then
				count = #Map.rects
				for _, v in ipairs(Map.views) do v.frame:Destroy() end
				Map.views = {}
				UI.mapTip.Visible = false
				Map.big = Map.view(UI.mapArea, 300, 246, true)
				Map.big.holder = UI.pages.map.frame
				Map.view(mini, 140, 134, false).holder = mini
			end
			task.wait(os.clock() - born < 30 and 1 or 10)
		end
	end)
	bind(UI.mapArea.InputBegan, function(i) if isPress(i) then UI.tapAt = i.Position end end)
	bind(UI.mapArea.Activated, function(i)
		if not Map.big then return end
		local p, f = UI.tapAt or i.Position, Map.big.frame
		local k = f.AbsoluteSize.X / (Map.box.x1 - Map.box.x0)
		Map.tap(Map.box.x0 + (p.X - f.AbsolutePosition.X) / k, Map.box.z0 + (p.Y - f.AbsolutePosition.Y) / k)
	end)
	every(0.07, function()
		mini.Visible = S.Mini and isAlive() and not LP:GetAttribute("EndScreen") and not Hub.isOpen
		Map.update()
	end)
end
hooks.Theme = applyTheme
hooks.UiScale = function() for _, s in ipairs(scales) do if s.Parent then s.Scale = fit() end end end
bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), hooks.UiScale)
local float = new("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(14 + 184 * fit(), 64 + 28 * fit()), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = "bg2", Text = "", AutoButtonColor = false, Visible = false, ZIndex = 20, Parent = gui}, {corner(26)})
local floatScale = scaled(float)
do
	local s = stroke(WHITE, 2.4)
	UI.ring = accent(0)
	UI.ring.Parent = s
	s.Parent = float
	UI.floatFlame = label(float, {Position = UDim2.fromOffset(0, -5), Size = UDim2.fromScale(1, 1), Text = "🔥", TextSize = 38, TextTransparency = 0.45, TextXAlignment = CENTER})
	UI.floatGhost = label(float, {Size = UDim2.fromScale(1, 1), Text = "👻", TextSize = 26, TextXAlignment = CENTER, ZIndex = 2})
	UI.floatDot = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -7, 0, 7), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = RED, Visible = false, ZIndex = 3, Parent = float}, {corner(6), stroke("bg", 2)})
end
function Hub.open(v)
	Hub.isOpen = v
	if v then
		wrap.Visible = true
		wrapScale.Scale = fit() * 0.78
		tween(wrapScale, 0.42, {Scale = fit()}, Enum.EasingStyle.Back)
		tween(floatScale, 0.2, {Scale = 0}, Enum.EasingStyle.Quad)
		task.delay(0.2, function() if Hub.isOpen then float.Visible = false end end)
	else
		tween(wrapScale, 0.2, {Scale = fit() * 0.7}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.19, function() if not Hub.isOpen then wrap.Visible = false end end)
		float.Visible = true
		floatScale.Scale = 0
		tween(floatScale, 0.42, {Scale = fit()}, Enum.EasingStyle.Back)
	end
end
draggable(float, float, function()
	play("clickfast.wav", 0.3)
	Hub.open(true)
end)
bind(UI.min.Activated, function()
	play("clickfast.wav", 0.3, 0.8)
	Hub.open(false)
end)
local fps, clock, slow = 60, 0, 1
bind(RunService.RenderStepped, function(dt)
	clock = clock + dt
	fps = fps + (1 / math.max(dt, 0.001) - fps) * 0.05
	if Alert.heat > 0 and S.AlertEdge then
		local a = 1 - Alert.heat * (0.35 + 0.25 * math.sin(clock * (5 + Alert.heat * 9)))
		for _, e in ipairs(edges) do e.BackgroundTransparency = a end
		Alert.lit = true
	elseif Alert.lit then
		Alert.lit = false
		for _, e in ipairs(edges) do tween(e, 0.4, {BackgroundTransparency = 1}) end
	end
	if Banner.on then Banner.edge.Transparency = 0.25 + 0.25 * math.sin(clock * 8) end
	if wrap.Visible then
		UI.edge.Rotation = (clock * 45) % 360
		UI.shine.Offset = Vector2.new(math.sin(clock * 0.9) * 0.6, 0)
		UI.ghost.Position = UDim2.fromOffset(0, math.sin(clock * 2.4) * 2)
		UI.flame.Rotation = math.sin(clock * 5) * 5
		UI.peopleDot.BackgroundTransparency = 0.3 + 0.3 * math.sin(clock * 3)
		UI.halo[2].BackgroundTransparency = 0.89 + 0.03 * math.sin(clock * 3)
		for i, f in ipairs(UI.flames) do
			f.Size = UDim2.fromOffset(120, 104 + 74 * math.noise(clock * 1.3, i * 0.63) + 30 * math.noise(clock * 3.1, i * 1.7))
		end
		for _, m in ipairs(UI.embers) do
			m.y = m.y - m.v * dt
			if m.y < -6 then m.y, m.x = H + 6, math.random(10, W - 10) end
			m.f.Position = UDim2.fromOffset(m.x + math.sin(clock * 1.4 + m.w) * 9, m.y)
			m.f.BackgroundTransparency = math.clamp(1 - m.y / H + 0.12 + 0.2 * math.sin(clock * 9 + m.w * 5), 0.1, 1)
		end
	elseif float.Visible then
		UI.ring.Rotation = (clock * 100) % 360
		UI.floatGhost.Position = UDim2.fromOffset(0, math.sin(clock * 2.4) * 2.5)
		UI.floatFlame.Rotation = math.sin(clock * 5) * 6
		UI.floatDot.Visible = Alert.heat > 0
	end
	slow = slow + dt
	if slow > 0.4 then
		slow = 0
		if wrap.Visible then
			UI.fps.Text = ("%d fps"):format(fps)
			put(UI.sub, MAIN and ("GOOF  ·  %s%s  ·  wins %d"):format(tostring(workspace:GetAttribute("Difficulty") or "?"), workspace:GetAttribute("CustomRun") and ", custom" or "", S.Wins) or ((TWO and "GOOF  ·  chapter 2  ·  wins " or "GOOF  ·  lobby  ·  wins ") .. S.Wins))
			for _, f in ipairs(UI.live) do
				pcall(f)
			end
		end
	end
end)
local Online = {url = "https://abacus.jasoncameron.dev/", box = "2ar2j2uh0agwnc", len = 120, phase = math.random() * 0.75, miss = 0, again = 0}
function Online.ask(what, slot)
	local _, body = pcall(function() return game:HttpGet(Online.url .. what .. "/" .. Online.box .. "/" .. slot) end)
	body = tostring(body)
	return tonumber(body:match('"value":%s*(%d+)')) or (body:find("HTTP 404") or body:find("not found")) and 0 or nil
end
function Online.show(n)
	UI.people.Visible = n ~= nil
	if n then put(UI.peopleText, (n < 1000 and tostring(n) or ("%.1fk"):format(n / 1000)) .. " online") end
end
function Online.step()
	local now = workspace:GetServerTimeNow()
	local slot = math.floor(now / Online.len)
	if S.Slot == slot or os.clock() < Online.again then return end
	if Online.on and now / Online.len - slot < Online.phase then return end
	local count = Online.ask("hit", slot)
	if not count or count == 0 then
		Online.miss, Online.again = Online.miss + 1, os.clock() + 30
		if Online.miss > 4 then Online.show(nil) end
		return
	end
	local ago, last = slot - S.Slot, nil
	S.Slot, Online.on, Online.miss = slot, true, 0
	save()
	for i = 1, 3 do
		last = last or Online.ask("get", slot - 1)
		if not last and i < 3 then task.wait(5) end
	end
	S.People = math.max(count, last or (ago >= 0 and ago <= 2 and S.People or 0))
	save()
	Online.show(S.People)
end
do
	local ago = math.floor(workspace:GetServerTimeNow() / Online.len) - S.Slot
	if S.People > 0 and ago >= 0 and ago <= 2 then Online.show(S.People) end
end
every(1, Online.step)
function Hub.queue()
	local queue = queue_on_teleport or queueonteleport
	if not queue or genv.PhantomGoofQueued == game.JobId then return end
	if SOURCE_URL == "" and not (isfile and isfile(SOURCE_FILE)) then
		task.delay(3, function() toast("Can't come back after a teleport: no link or saved file", RED) end)
		return
	end
	genv.PhantomGoofQueued = game.JobId
	queue(([[
local ok, conf = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(%q)) end)
if ok and conf.Reload == false then return end
getgenv().PhantomGoofResume = true
local url = %q
loadstring(url ~= "" and game:HttpGet(url) or readfile(%q))()
]]):format(SAVE_FILE, SOURCE_URL, SOURCE_FILE))
end
if S.Reload then Hub.queue() end
hooks.Reload = function(v) if v then Hub.queue() end end
function Hub.Unload()
	if not alive then return end
	alive = false
	save()
	for _, f in pairs(undo) do pcall(f) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for _, n in ipairs(steps) do pcall(function() RunService:UnbindFromRenderStep(n) end) end
	if buzzer then buzzer:Destroy() end
	gui:Destroy()
	fxGui:Destroy()
	espBox:Destroy()
	if genv.PhantomGoof == Hub then genv.PhantomGoof = nil end
end
UI.show("home")
if not (INGAME or LOBBY) then toast("This hub is made for GOOF [HORROR]", RED) end
if RESUME then
	Hub.open(false)
	toast("Phantom Goof Hub is back", GREEN)
else
	task.spawn(function()
		local box = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(340, 130), BackgroundTransparency = 1, ZIndex = 60, Parent = gui})
		local s = new("UIScale", {Scale = 0.3, Parent = box})
		local fl = label(box, {Position = UDim2.fromOffset(0, -16), Size = UDim2.new(1, 0, 0, 90), Text = "🔥", TextSize = 100, TextTransparency = 1, TextXAlignment = CENTER, TextColor3 = WHITE})
		local g = label(box, {Size = UDim2.new(1, 0, 0, 82), Text = "👻", TextSize = 60, TextTransparency = 1, TextXAlignment = CENTER, TextColor3 = WHITE, ZIndex = 2})
		local t = label(box, {Position = UDim2.fromOffset(0, 88), Size = UDim2.new(1, 0, 0, 34), Text = "Phantom Goof Hub", Font = F.black, TextSize = 29, TextTransparency = 1, TextXAlignment = CENTER, TextColor3 = WHITE})
		accent(0).Parent = t
		tween(s, 0.6, {Scale = fit()}, Enum.EasingStyle.Back)
		tween(fl, 0.5, {TextTransparency = 0.25})
		tween(g, 0.4, {TextTransparency = 0})
		tween(t, 0.5, {TextTransparency = 0})
		play("swoosh.wav", 0.5, 0.8)
		task.wait(1.2)
		tween(s, 0.35, {Scale = fit() * 1.5}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, x in ipairs({fl, g, t}) do tween(x, 0.3, {TextTransparency = 1}) end
		task.wait(0.3)
		box:Destroy()
		if alive then Hub.open(true) end
	end)
end
