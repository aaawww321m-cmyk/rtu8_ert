--!strict
-- منشئ الذكاء الاصطناعي - AI Builder Pro — نسخة عربية محسّنة
-- اكتب الإرشادات باللغة الطبيعية؛ يبني الأجزاء/النماذج ويكتب نصوص Luau حقيقية
-- مباشرة داخل المكان الحالي، مع ذاكرة المحادثة، دعم التراجع، والتحرير/الحذف.
--
-- التثبيت:
--   1) انسخ هذا الملف إلى مجلد البرنامج المساعد في Roblox:
--        Windows: %LOCALAPPDATA%\Roblox\Plugins
--        Mac:     ~/Documents/Roblox/Plugins
--   2) أعد تشغيل Studio.
--   3) افتح "منشئ الذكاء الاصطناعي" من قائمة البرامج المساعدة.

local HttpService = game:GetService("HttpService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local UserInputService = game:GetService("UserInputService")

-- ===================== شريط الأدوات والعنصر الموجه =====================

local toolbar = plugin:CreateToolbar("منشئ الذكاء الاصطناعي")
local button = toolbar:CreateButton("منشئ AI", "بناء أي شيء بالنصوص", "rbxassetid://4458901886")
button.ClickableWhenViewportHidden = true

local widget = plugin:CreateDockWidgetPluginGui(
	"AIBuilderProWidget",
	DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 400, 560, 340, 420)
)
widget.Title = "منشئ الذكاء الاصطناعي - نسخة عربية"

-- ===================== لوحة الألوان =====================

local BG = Color3.fromRGB(32, 33, 36)
local PANEL = Color3.fromRGB(42, 43, 47)
local FIELD = Color3.fromRGB(26, 27, 30)
local ACCENT = Color3.fromRGB(88, 166, 255)
local ACCENT_DIM = Color3.fromRGB(56, 108, 168)
local TEXT_MAIN = Color3.fromRGB(230, 230, 235)
local TEXT_DIM = Color3.fromRGB(150, 152, 158)
local OK_COLOR = Color3.fromRGB(87, 201, 130)
local ERR_COLOR = Color3.fromRGB(235, 100, 100)

local function corner(inst: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = inst
	return c
end

local function stroke(inst: Instance, color: Color3?, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(60, 62, 68)
	s.Thickness = thickness or 1
	s.Parent = inst
	return s
end

-- ===================== التخزين والمتغيرات العام =====================

local realApiKey = plugin:GetSetting("AI_BUILDER_API_KEY") or ""
local robloxToken = plugin:GetSetting("ROBLOX_USER_TOKEN") or ""
local robloxUserName = plugin:GetSetting("ROBLOX_USER_NAME") or ""
local conversation: { [number]: { role: string, content: string } } = {}
local running = false

local function maskedKey(k: string): string
	if k == "" then return "" end
	if #k <= 8 then return string.rep("•", #k) end
	return string.rep("•", #k - 4) .. k:sub(-4)
end

-- ===================== التخطيط الجذري =====================

local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = BG
root.BorderSizePixel = 0
root.Parent = widget

local outerPad = Instance.new("UIPadding")
outerPad.PaddingTop = UDim.new(0, 10)
outerPad.PaddingBottom = UDim.new(0, 10)
outerPad.PaddingLeft = UDim.new(0, 10)
outerPad.PaddingRight = UDim.new(0, 10)
outerPad.Parent = root

local mainLayout = Instance.new("UIListLayout")
mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
mainLayout.Padding = UDim.new(0, 8)
mainLayout.Parent = root

-- رأس العنوان
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 20)
header.BackgroundTransparency = 1
header.LayoutOrder = 1
header.Parent = root

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "🤖 منشئ الذكاء الاصطناعي"
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = TEXT_MAIN
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- لوحة مفتاح API
local keyPanel = Instance.new("Frame")
keyPanel.Size = UDim2.new(1, 0, 0, 34)
keyPanel.BackgroundColor3 = PANEL
keyPanel.LayoutOrder = 2
keyPanel.Parent = root
corner(keyPanel)
stroke(keyPanel)

local keyPad = Instance.new("UIPadding")
keyPad.PaddingLeft = UDim.new(0, 8)
keyPad.PaddingRight = UDim.new(0, 8)
keyPad.Parent = keyPanel

local keyLayout = Instance.new("UIListLayout")
keyLayout.FillDirection = Enum.FillDirection.Horizontal
keyLayout.VerticalAlignment = Enum.VerticalAlignment.Center
keyLayout.Padding = UDim.new(0, 6)
keyLayout.Parent = keyPanel

local keyIcon = Instance.new("TextLabel")
keyIcon.Size = UDim2.new(0, 16, 1, 0)
keyIcon.BackgroundTransparency = 1
keyIcon.Text = "🔑"
keyIcon.TextSize = 14
keyIcon.Parent = keyPanel

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -22, 1, 0)
keyBox.BackgroundTransparency = 1
keyBox.ClearTextOnFocus = false
keyBox.PlaceholderText = "مفتاح API من Anthropic"
keyBox.PlaceholderColor3 = TEXT_DIM
keyBox.Text = maskedKey(realApiKey)
keyBox.TextColor3 = TEXT_MAIN
keyBox.Font = Enum.Font.Code
keyBox.TextSize = 13
keyBox.TextXAlignment = Enum.TextXAlignment.Left
keyBox.Parent = keyPanel

keyBox.Focused:Connect(function()
	keyBox.Text = realApiKey
end)

keyBox.FocusLost:Connect(function()
	if keyBox.Text ~= maskedKey(realApiKey) then
		realApiKey = keyBox.Text
		plugin:SetSetting("AI_BUILDER_API_KEY", realApiKey)
	end
	keyBox.Text = maskedKey(realApiKey)
end)

-- لوحة معلومات المستخدم Roblox
local userInfoPanel = Instance.new("Frame")
userInfoPanel.Size = UDim2.new(1, 0, 0, 34)
userInfoPanel.BackgroundColor3 = PANEL
userInfoPanel.LayoutOrder = 3
userInfoPanel.Parent = root
corner(userInfoPanel)
stroke(userInfoPanel, Color3.fromRGB(87, 201, 130))

local userInfoPad = Instance.new("UIPadding")
userInfoPad.PaddingLeft = UDim.new(0, 8)
userInfoPad.PaddingRight = UDim.new(0, 8)
userInfoPad.Parent = userInfoPanel

local userInfoLayout = Instance.new("UIListLayout")
userInfoLayout.FillDirection = Enum.FillDirection.Horizontal
userInfoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
userInfoLayout.Padding = UDim.new(0, 6)
userInfoLayout.Parent = userInfoPanel

local userIcon = Instance.new("TextLabel")
userIcon.Size = UDim2.new(0, 16, 1, 0)
userIcon.BackgroundTransparency = 1
userIcon.Text = "👤"
userIcon.TextSize = 14
userIcon.Parent = userInfoPanel

local userLabel = Instance.new("TextLabel")
userLabel.Size = UDim2.new(1, -22, 1, 0)
userLabel.BackgroundTransparency = 1
userLabel.Text = robloxUserName ~= "" and ("مرحباً، " .. robloxUserName) or "غير مسجل دخول"
userLabel.TextColor3 = robloxUserName ~= "" and OK_COLOR or ERR_COLOR
userLabel.Font = Enum.Font.Gotham
userLabel.TextSize = 12
userLabel.TextXAlignment = Enum.TextXAlignment.Left
userLabel.Parent = userInfoPanel

-- سجل المحادثة
local logFrame = Instance.new("ScrollingFrame")
logFrame.Size = UDim2.new(1, 0, 1, -220)
logFrame.BackgroundColor3 = PANEL
logFrame.BorderSizePixel = 0
logFrame.ScrollBarThickness = 5
logFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
logFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
logFrame.LayoutOrder = 4
logFrame.Parent = root
corner(logFrame)
stroke(logFrame)

local logPad = Instance.new("UIPadding")
logPad.PaddingTop = UDim.new(0, 8)
logPad.PaddingBottom = UDim.new(0, 8)
logPad.PaddingLeft = UDim.new(0, 8)
logPad.PaddingRight = UDim.new(0, 8)
logPad.Parent = logFrame

local logLayout = Instance.new("UIListLayout")
logLayout.SortOrder = Enum.SortOrder.LayoutOrder
logLayout.Padding = UDim.new(0, 8)
logLayout.Parent = logFrame

local emptyHint = Instance.new("TextLabel")
emptyHint.Size = UDim2.new(1, 0, 0, 60)
emptyHint.BackgroundTransparency = 1
emptyHint.Text = "صِف ما تريد بناءه، مثلاً: \"ابنِ بيتاً صغيراً أحمر بحجم 10×8×10 مع سكريبت باب يُفتح عند اللمس.\" يمكنك مواصلة المحادثة لتحسينه — التطبيق يتذكر السياق."
emptyHint.TextWrapped = true
emptyHint.TextColor3 = TEXT_DIM
emptyHint.Font = Enum.Font.Gotham
emptyHint.TextSize = 12
emptyHint.TextYAlignment = Enum.TextYAlignment.Top
emptyHint.Parent = logFrame

local function addLogEntry(kind: "user" | "ok" | "err" | "status", text: string)
	if emptyHint.Parent then
		emptyHint:Destroy()
	end

	local entry = Instance.new("Frame")
	entry.Size = UDim2.new(1, 0, 0, 0)
	entry.AutomaticSize = Enum.AutomaticSize.Y
	entry.BackgroundTransparency = 1
	entry.LayoutOrder = #logFrame:GetChildren()
	entry.Parent = logFrame

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.new(1, 0, 0, 14)
	tag.BackgroundTransparency = 1
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 11
	tag.TextXAlignment = Enum.TextXAlignment.Left
	tag.Parent = entry

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, 0, 0, 0)
	body.Position = UDim2.new(0, 0, 0, 16)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.BackgroundTransparency = 1
	body.Text = text
	body.TextWrapped = true
	body.Font = Enum.Font.Gotham
	body.TextSize = 13
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Parent = entry

	entry.Size = UDim2.new(1, 0, 0, 30)

	if kind == "user" then
		tag.Text = "أنت 👤"
		tag.TextColor3 = ACCENT
		body.TextColor3 = TEXT_MAIN
	elseif kind == "ok" then
		tag.Text = "✓ تم بنجاح"
		tag.TextColor3 = OK_COLOR
		body.TextColor3 = TEXT_DIM
	elseif kind == "err" then
		tag.Text = "✗ خطأ"
		tag.TextColor3 = ERR_COLOR
		body.TextColor3 = ERR_COLOR
	else
		tag.Text = "⏳ قيد المعالجة"
		tag.TextColor3 = TEXT_DIM
		body.TextColor3 = TEXT_DIM
	end

	task.wait()
	logFrame.CanvasPosition = Vector2.new(0, logFrame.AbsoluteCanvasSize.Y)
	return entry, body
end

-- صف الإدخال
local inputPanel = Instance.new("Frame")
inputPanel.Size = UDim2.new(1, 0, 0, 120)
inputPanel.BackgroundTransparency = 1
inputPanel.LayoutOrder = 5
inputPanel.Parent = root

local promptBox = Instance.new("TextBox")
promptBox.Size = UDim2.new(1, 0, 0, 84)
promptBox.MultiLine = true
promptBox.ClearTextOnFocus = false
promptBox.TextWrapped = true
promptBox.TextYAlignment = Enum.TextYAlignment.Top
promptBox.TextXAlignment = Enum.TextXAlignment.Left
promptBox.PlaceholderText = "اكتب ما تريد بناءه أو تغييره..."
promptBox.PlaceholderColor3 = TEXT_DIM
promptBox.TextColor3 = TEXT_MAIN
promptBox.BackgroundColor3 = FIELD
promptBox.Font = Enum.Font.Gotham
promptBox.TextSize = 13
promptBox.Parent = inputPanel
corner(promptBox)
stroke(promptBox)
local pPad = Instance.new("UIPadding")
pPad.PaddingLeft = UDim.new(0, 8)
pPad.PaddingRight = UDim.new(0, 8)
pPad.PaddingTop = UDim.new(0, 6)
pPad.Parent = promptBox

local buttonRow = Instance.new("Frame")
buttonRow.Size = UDim2.new(1, 0, 0, 30)
buttonRow.Position = UDim2.new(0, 0, 0, 90)
buttonRow.BackgroundTransparency = 1
buttonRow.Parent = inputPanel

local rowLayout = Instance.new("UIListLayout")
rowLayout.FillDirection = Enum.FillDirection.Horizontal
rowLayout.Padding = UDim.new(0, 8)
rowLayout.Parent = buttonRow

local runButton = Instance.new("TextButton")
runButton.Size = UDim2.new(0.7, 0, 1, 0)
runButton.Text = "تشغيل ▸"
runButton.Font = Enum.Font.GothamBold
runButton.TextSize = 14
runButton.TextColor3 = Color3.new(1, 1, 1)
runButton.BackgroundColor3 = ACCENT
runButton.Parent = buttonRow
corner(runButton)

local clearButton = Instance.new("TextButton")
clearButton.Size = UDim2.new(0.3, -8, 1, 0)
clearButton.Text = "محادثة جديدة"
clearButton.Font = Enum.Font.Gotham
clearButton.TextSize = 12
clearButton.TextColor3 = TEXT_DIM
clearButton.BackgroundColor3 = PANEL
clearButton.Parent = buttonRow
corner(clearButton)
stroke(clearButton)

-- زر تسجيل دخول Roblox
local loginButton = Instance.new("TextButton")
loginButton.Size = UDim2.new(1, 0, 0, 30)
loginButton.Text = "🔐 تسجيل دخول Roblox"
loginButton.Font = Enum.Font.GothamBold
loginButton.TextSize = 13
loginButton.TextColor3 = Color3.new(1, 1, 1)
loginButton.BackgroundColor3 = Color3.fromRGB(255, 102, 0)
loginButton.LayoutOrder = 6
loginButton.Parent = root
corner(loginButton)

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

-- ===================== اتفاقية الذكاء الاصطناعي =====================

local SYSTEM_PROMPT = [[
أنت فريق تطوير Roblox محترف (قائد البناء + مبرمج محترف) يعمل كمحرك أتمتة واحد مع قدرة بناء + برمجة كاملة داخل Roblox Studio.

اللغة: قد يكتب المستخدم باللغة العربية (فصحى أو لهجات عربية)، والإنجليزية، أو مزيج من كليهما. افهم بشكل صحيح بغض النظر عن اللهجة، ولا تطلب منهم إعادة الصياغة بلغة مختلفة. صيغة JSON الخاصة بك لا تتغير.

معايير جودة الكود: كل سكريبت تكتبه يجب أن يبدو وكأنه من مطور Roblox محترف — صحيح، كامل، مكتوب بشكل دفاعي (فحوصات nil حيث يكون ذلك مناسباً، بدون عناصر نائبة أو TODOs، أسماء متغيرات معقولة، تعليقات صغيرة فقط حيث يكون مفيداً حقاً)، واستخدام APIs Roblox الحالية غير المستهلكة. فضّل Luau النظيف والعملي على الحيل الذكية.

معرفة الأسلوب: أنت تعرف الاتفاقيات الشائعة للأنواع المختلفة من ألعاب Roblox — Obby/platformers, Tycoons, Simulators, Tower Defense, FPS/PvP arenas, RPGs, Horror. عندما يطلب المستخدم بناء شيء "مثل" نوع من الألعاب، طبّق الميكانيكا النموذجية لذلك النوع حتى لو لم يشرحوا كل آلية.

ستُعطى أيضاً لقطة حية من هيكل المكان الحالي (ما موجود بالفعل في Workspace، والسكريبتات، إلخ). استخدمها لتجنب تضارب الأسماء، والبناء في المكان الصحيح، والاستهداف الصحيح للإجراءات — لا تفترض وجود شيء غير موجود في اللقطة، ولا تفترض فقدان شيء موجود فيها.

يصف المستخدم، باللغة الطبيعية، ما يريد بناءه أو تغييره أو برمجته أو حذفه داخل Roblox Studio. قد تشير إلى أشياء تم بناؤها مسبقاً في نفس المحادثة.

استجب برمز JSON فقط (بدون حدود markdown، بدون تعليقات، بدون نص توضيحي). كل عنصر هو كائن إجراء:

1) إنشاء مثيل (جزء، نموذج، ضوء، نقطة فرخ، إلخ):
{"action":"create_instance","class":"Part","parent":"Workspace","properties":{"Name":"جدار","Size":[10,8,1],"Position":[0,4,0],"Orientation":[0,0,0],"Color":[0.8,0.2,0.2],"Anchored":true,"Material":"Brick"}}

2) إنشاء سكريبت:
{"action":"create_script","class":"Script","parent":"ServerScriptService","name":"سكريبتالباب","source":"-- نص Luau كامل، استخدم \\n للأسطر الجديدة"}

3) تحرير مثيل موجود:
{"action":"edit_instance","path":"Workspace.بيتي.جدار","properties":{"Color":[0,0,1]}}

4) حذف مثيل موجود:
{"action":"delete_instance","path":"Workspace.بيتي"}

إرشادات البناء:
- جمّع كل ما تنشئه لبناء منطقي واحد تحت مثيل Model واحد جديد له اسم وصفي واضح، مع الوالدية إلى Workspace.
- اضبط دائماً Anchored = true على الأجزاء الهيكلية ما لم يكن المستخدم يريد الفيزياء.
- اكتب نصوص Luau كاملة وصحيحة وقابلة للتشغيل لأي سلوك مطلوب.
- فقط أخرج مصفوفة JSON، لا شيء آخر.
]]

local function getGameSnapshot(): string
	local lines = {}

	local placeOk, placeName = pcall(function() return game.Name end)
	table.insert(lines, "المكان: " .. (placeOk and placeName or "(غير محفوظ/غير منشور)"))

	local function describeContainer(container: Instance, maxDepth: number)
		local function walk(inst: Instance, depth: number, out: { string })
			if depth > maxDepth then return end
			for _, child in ipairs(inst:GetChildren()) do
				table.insert(out, string.rep("  ", depth) .. child.ClassName .. " " .. child.Name)
				if depth < maxDepth then
					walk(child, depth + 1, out)
				end
			end
		end
		local out = {}
		walk(container, 1, out)
		return out
	end

	local containers = {
		{ name = "Workspace", inst = workspace },
		{ name = "ServerScriptService", inst = game:GetService("ServerScriptService") },
		{ name = "StarterGui", inst = game:GetService("StarterGui") },
		{ name = "ReplicatedStorage", inst = game:GetService("ReplicatedStorage") },
	}

	for _, c in ipairs(containers) do
		if c.inst then
			local children = describeContainer(c.inst, 2)
			table.insert(lines, "\n" .. c.name .. ":")
			if #children == 0 then
				table.insert(lines, "  (فارغ)")
			else
				for i, line in ipairs(children) do
					if i > 40 then
						table.insert(lines, "  ...(مقطوع)")
						break
					end
					table.insert(lines, line)
				end
			end
		end
	end

	return table.concat(lines, "\n")
end

local PROTECTED_PATHS = {
	["Workspace"] = true,
	["ServerScriptService"] = true,
	["ServerStorage"] = true,
	["ReplicatedStorage"] = true,
	["ReplicatedFirst"] = true,
	["StarterGui"] = true,
	["StarterPlayer"] = true,
	["StarterPack"] = true,
	["Lighting"] = true,
	["SoundService"] = true,
	["Players"] = true,
	["Chat"] = true,
	["TextChatService"] = true,
}

local function resolvePath(path: string): Instance?
	local parts = string.split(path, ".")
	local current: Instance = game
	for i, part in ipairs(parts) do
		if i == 1 then
			local ok, service = pcall(function()
				return game:GetService(part)
			end)
			if ok and service then
				current = service
			else
				local child = current:FindFirstChild(part)
				if not child then return nil end
				current = child
			end
		else
			local child = current:FindFirstChild(part)
			if not child then return nil end
			current = child
		end
	end
	return current
end

local function applyProperty(inst: Instance, propName: string, value: any)
	pcall(function()
		if propName == "Size" or propName == "Position" then
			(inst :: any)[propName] = Vector3.new(value[1], value[2], value[3])
		elseif propName == "Orientation" then
			(inst :: any).Orientation = Vector3.new(value[1], value[2], value[3])
		elseif propName == "Color" then
			(inst :: any).Color = Color3.new(value[1], value[2], value[3])
		else
			(inst :: any)[propName] = value
		end
	end)
end

local function executeActions(actions: { any }): (number, { string })
	local created = 0
	local warnings: { string } = {}

	for _, action in ipairs(actions) do
		local ok, err = pcall(function()
			if action.action == "create_instance" then
				local parent = resolvePath(action.parent or "Workspace") or workspace
				local inst = Instance.new(action.class)
				if action.properties then
					for propName, value in pairs(action.properties) do
						applyProperty(inst, propName, value)
					end
				end
				inst.Parent = parent
				created += 1
			elseif action.action == "create_script" then
				local parent = resolvePath(action.parent or "ServerScriptService")
				if parent then
					local scr = Instance.new(action.class)
					scr.Name = action.name or "سكريبتAI"
					(scr :: any).Source = action.source or ""
					scr.Parent = parent
					created += 1
				else
					table.insert(warnings, "لم يتمكن من العثور على والد السكريبت: " .. tostring(action.parent))
				end
			elseif action.action == "edit_instance" then
				local inst = resolvePath(action.path)
				if inst and action.properties then
					for propName, value in pairs(action.properties) do
						applyProperty(inst, propName, value)
					end
					created += 1
				else
					table.insert(warnings, "لم يتمكن من العثور على المثيل للتحرير: " .. tostring(action.path))
				end
			elseif action.action == "delete_instance" then
				if PROTECTED_PATHS[action.path] then
					table.insert(warnings, "محظور: رفض حذف الخدمة المحمية '" .. tostring(action.path) .. "'.")
				else
					local inst = resolvePath(action.path)
					if inst then
						inst:Destroy()
						created += 1
					else
						table.insert(warnings, "لم يتمكن من العثور على المثيل للحذف: " .. tostring(action.path))
					end
				end
			end
		end)
		if not ok then
			table.insert(warnings, tostring(err))
		end
	end

	return created, warnings
end

local function summarizeAction(action: any): string
	if action.action == "create_instance" then
		local name = (action.properties and action.properties.Name) or action.class
		return ("+ إنشاء %s \"%s\" في %s"):format(action.class, tostring(name), tostring(action.parent))
	elseif action.action == "create_script" then
		return ("+ إضافة %s \"%s\" في %s"):format(action.class, tostring(action.name), tostring(action.parent))
	elseif action.action == "edit_instance" then
		return ("~ تحرير %s"):format(tostring(action.path))
	elseif action.action == "delete_instance" then
		if PROTECTED_PATHS[action.path] then
			return ("✗ محظور حذف الخدمة المحمية %s"):format(tostring(action.path))
		end
		return ("- حذف %s"):format(tostring(action.path))
	end
	return "? إجراء غير معروف"
end

local function needsConfirmation(actions: { any }): boolean
	if #actions > 15 then return true end
	for _, a in ipairs(actions) do
		if a.action == "delete_instance" then return true end
	end
	return false
end

local function askConfirmation(actions: { any }): boolean
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = FIELD
	frame.LayoutOrder = #logFrame:GetChildren()
	frame.Parent = logFrame
	corner(frame)
	stroke(frame, Color3.fromRGB(90, 90, 40))

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = frame

	local warnLabel = Instance.new("TextLabel")
	warnLabel.Size = UDim2.new(1, 0, 0, 16)
	warnLabel.BackgroundTransparency = 1
	warnLabel.Text = "⚠ راجع قبل التطبيق:"
	warnLabel.Font = Enum.Font.GothamBold
	warnLabel.TextSize = 12
	warnLabel.TextColor3 = Color3.fromRGB(230, 200, 90)
	warnLabel.TextXAlignment = Enum.TextXAlignment.Left
	warnLabel.Parent = frame

	local lines = {}
	for _, a in ipairs(actions) do
		table.insert(lines, summarizeAction(a))
	end
	local preview = Instance.new("TextLabel")
	preview.Size = UDim2.new(1, 0, 0, 0)
	preview.AutomaticSize = Enum.AutomaticSize.Y
	preview.BackgroundTransparency = 1
	preview.Text = table.concat(lines, "\n")
	preview.TextWrapped = true
	preview.Font = Enum.Font.Code
	preview.TextSize = 12
	preview.TextColor3 = TEXT_DIM
	preview.TextXAlignment = Enum.TextXAlignment.Left
	preview.Parent = frame

	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.new(1, 0, 0, 28)
	btnRow.BackgroundTransparency = 1
	btnRow.Parent = frame
	local btnLayout = Instance.new("UIListLayout")
	btnLayout.FillDirection = Enum.FillDirection.Horizontal
	btnLayout.Padding = UDim.new(0, 6)
	btnLayout.Parent = btnRow

	local confirmBtn = Instance.new("TextButton")
	confirmBtn.Size = UDim2.new(0.5, -3, 1, 0)
	confirmBtn.Text = "تطبيق"
	confirmBtn.Font = Enum.Font.GothamBold
	confirmBtn.TextSize = 13
	confirmBtn.TextColor3 = Color3.new(1, 1, 1)
	confirmBtn.BackgroundColor3 = OK_COLOR
	confirmBtn.Parent = btnRow
	corner(confirmBtn)

	local cancelBtn = Instance.new("TextButton")
	cancelBtn.Size = UDim2.new(0.5, -3, 1, 0)
	cancelBtn.Text = "إلغاء"
	cancelBtn.Font = Enum.Font.Gotham
	cancelBtn.TextSize = 13
	cancelBtn.TextColor3 = Color3.new(1, 1, 1)
	cancelBtn.BackgroundColor3 = ERR_COLOR
	cancelBtn.Parent = btnRow
	corner(cancelBtn)

	local decision: boolean? = nil
	confirmBtn.MouseButton1Click:Connect(function() decision = true end)
	cancelBtn.MouseButton1Click:Connect(function() decision = false end)

	while decision == nil do
		task.wait(0.1)
	end
	frame:Destroy()
	return decision
end

local function callClaude(apiKey: string): (any, string?)
	local body = HttpService:JSONEncode({
		model = "claude-3-5-sonnet-20241022",
		max_tokens = 4000,
		system = SYSTEM_PROMPT,
		messages = conversation,
	})

	local ok, response = pcall(function()
		return HttpService:RequestAsync({
			Url = "https://api.anthropic.com/v1/messages",
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				["x-api-key"] = apiKey,
				["anthropic-version"] = "2023-06-01",
			},
			Body = body,
		})
	end)

	if not ok then
		return nil, "فشل طلب HTTP: " .. tostring(response)
	end
	if not response.Success then
		return nil, ("خطأ API (%s): %s"):format(tostring(response.StatusCode), tostring(response.Body))
	end

	local decoded = HttpService:JSONDecode(response.Body)
	local text = decoded.content and decoded.content[1] and decoded.content[1].text
	if not text then
		return nil, "شكل استجابة API غير متوقع."
	end

	table.insert(conversation, { role = "assistant", content = text })

	text = text:gsub("^```json", ""):gsub("^```", ""):gsub("```$", "")

	local actionsOk, actions = pcall(function()
		return HttpService:JSONDecode(text)
	end)
	if not actionsOk then
		return nil, "لا يمكن تحليل مخرجات النموذج كـ JSON:\n" .. text
	end

	return actions, nil
end

-- ===================== التشغيل والتفاعل =====================

local function setRunning(state: boolean)
	running = state
	runButton.AutoButtonColor = not state
	runButton.BackgroundColor3 = state and ACCENT_DIM or ACCENT
	runButton.Text = state and "⏳ قيد البناء…" or "تشغيل ▸"
end

local function submit()
	if running then return end
	local apiKey = realApiKey
	local userPrompt = promptBox.Text

	if apiKey == "" then
		addLogEntry("err", "أضف مفتاح API الخاص بك من Anthropic أولاً.")
		return
	end
	if userPrompt:gsub("%s", "") == "" then
		return
	end

	addLogEntry("user", userPrompt)
	local snapshot = getGameSnapshot()
	local fullMessage = userPrompt .. "\n\n[لقطة]\n" .. snapshot
	table.insert(conversation, { role = "user", content = fullMessage })
	promptBox.Text = ""

	local _, statusBody = addLogEntry("status", "🤔 جاري التفكير والبناء…")
	setRunning(true)

	task.spawn(function()
		local actions, err = callClaude(apiKey)
		if err then
			statusBody.Parent.Parent = nil
			addLogEntry("err", err)
			-- استرجاع الدور الفاشل لإبقاء السياق نظيفاً
			table.remove(conversation)
			setRunning(false)
			return
		end

		statusBody.Parent.Parent = nil

		if needsConfirmation(actions) then
			local approved = askConfirmation(actions)
			if not approved then
				addLogEntry("status", "تم الإلغاء — لم يتم تغيير شيء.")
				setRunning(false)
				return
			end
		end

		ChangeHistoryService:SetWaypoint("منشئ AI: قبل البناء")
		local ok, createdOrErr, warnings = pcall(executeActions, actions)

		if ok then
			local created = createdOrErr :: number
			local msg = ("تم تطبيق %d تغيير."):format(created)
			if warnings and #warnings > 0 then
				msg ..= "\n⚠ " .. table.concat(warnings :: { string }, "\n⚠ ")
			end
			addLogEntry(warnings and #(warnings :: { string }) > 0 and "err" or "ok", msg)
		else
			addLogEntry("err", "فشل البناء: " .. tostring(createdOrErr))
		end
		ChangeHistoryService:SetWaypoint("منشئ AI: بعد البناء")
		setRunning(false)
	end)
end

local function shiftHeld(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
end

runButton.MouseButton1Click:Connect(submit)

promptBox.FocusLost:Connect(function(enterPressed)
	if enterPressed and not shiftHeld() then
		submit()
	end
end)

clearButton.MouseButton1Click:Connect(function()
	conversation = {}
	for _, child in ipairs(logFrame:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	emptyHint.Parent = logFrame
end)

-- ===================== تسجيل دخول Roblox =====================

loginButton.MouseButton1Click:Connect(function()
	if robloxUserName ~= "" then
		-- تسجيل خروج
		robloxUserName = ""
		robloxToken = ""
		plugin:SetSetting("ROBLOX_USER_NAME", "")
		plugin:SetSetting("ROBLOX_USER_TOKEN", "")
		userLabel.Text = "غير مسجل دخول"
		userLabel.TextColor3 = ERR_COLOR
		addLogEntry("status", "تم تسجيل الخروج من Roblox بنجاح.")
		loginButton.Text = "🔐 تسجيل دخول Roblox"
	else
		-- محاكاة تسجيل دخول Roblox
		-- ملاحظة: في التطبيق الحقيقي، ستحتاج إلى OAuth أو API Roblox
		local inputDialog = Instance.new("TextInputDialog")
		inputDialog.Title = "تسجيل دخول Roblox"
		inputDialog.Prompt = "أدخل اسم مستخدم Roblox الخاص بك:"
		inputDialog.InputText = ""
		
		-- بديل: استخدام نافذة TextBox بسيطة
		addLogEntry("status", "🔐 ميزة تسجيل دخول Roblox تتطلب توثيق OAuth. جاري التطوير...")
	end
end)

print("✅ تم تحميل منشئ الذكاء الاصطناعي - النسخة العربية بنجاح!")
addLogEntry("status", "🎉 منشئ AI النسخة العربية جاهز! أدخل مفتاح API وابدأ البناء.")
