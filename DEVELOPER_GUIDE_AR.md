# 👨‍💻 دليل المطورين - منشئ AI (عربي)

إذا كنت تريد تطوير أو تخصيص البرنامج، هذا الدليل لك!

## 📦 البنية الداخلية

### المتغيرات العامة

```lua
-- التخزين
local realApiKey = plugin:GetSetting("AI_BUILDER_API_KEY") or ""
local robloxUserName = plugin:GetSetting("ROBLOX_USER_NAME") or ""
local conversation: { [number]: { role: string, content: string } } = {}
local running = false
```

### الدوال الأساسية

| الدالة | الوصف |
|--------|--------|
| `addLogEntry()` | إضافة رسالة إلى السجل |
| `callClaude()` | الاتصال بـ Anthropic API |
| `executeActions()` | تطبيق الإجراءات على Workspace |
| `askConfirmation()` | عرض نافذة تأكيد |
| `submit()` | معالجة الطلب من المستخدم |

## 🔌 التعديلات الشائعة

### 1. تغيير نموذج Claude

ابحث عن:
```lua
model = "claude-3-5-sonnet-20241022",
```

غيّر إلى:
```lua
model = "claude-opus-4-1-20250805",  -- أو أي نموذج آخر
```

### 2. تغيير حد الرموز (Tokens)

ابحث عن:
```lua
max_tokens = 4000,
```

غيّر إلى:
```lua
max_tokens = 8000,  -- أو أي عدد تريده
```

### 3. تخصيص الألوان

ابحث عن:
```lua
local BG = Color3.fromRGB(32, 33, 36)
local PANEL = Color3.fromRGB(42, 43, 47)
```

غيّر القيم حسب رغبتك!

### 4. تغيير النموذج الموجه (System Prompt)

في `SYSTEM_PROMPT`:

```lua
local SYSTEM_PROMPT = [[
أنت [وصفك الجديد للـ AI]
...
]]
```

## 📡 إضافة ميزات جديدة

### مثال: إضافة زر جديد

```lua
-- 1. إنشاء الزر
local myButton = Instance.new("TextButton")
myButton.Size = UDim2.new(1, 0, 0, 30)
myButton.Text = "🎨 ميزة جديدة"
myButton.Font = Enum.Font.GothamBold
myButton.TextColor3 = Color3.new(1, 1, 1)
myButton.BackgroundColor3 = ACCENT
myButton.LayoutOrder = 7
myButton.Parent = root
corner(myButton)

-- 2. إضافة معالج الحدث
myButton.MouseButton1Click:Connect(function()
    print("تم الضغط على الزر!")
    addLogEntry("status", "✨ تم تفعيل الميزة الجديدة")
end)
```

### مثال: إضافة حقل إدخال جديد

```lua
local myInput = Instance.new("TextBox")
myInput.Size = UDim2.new(1, 0, 0, 30)
myInput.BackgroundColor3 = FIELD
myInput.PlaceholderText = "أدخل شيئاً هنا..."
myInput.TextColor3 = TEXT_MAIN
myInput.Font = Enum.Font.Gotham
myInput.Parent = root
corner(myInput)
stroke(myInput)
```

## 🔄 تعديل نظام المحادثة

### إضافة معلومات إضافية قبل الطلب

في دالة `submit()`:

```lua
-- قبل:
local fullMessage = userPrompt .. "\n\n[لقطة]\n" .. snapshot

-- بعد (مثال):
local userInfo = "المستخدم: " .. robloxUserName .. "\n"
local timestamp = "الوقت: " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n"
local fullMessage = userInfo .. timestamp .. userPrompt .. "\n\n[لقطة]\n" .. snapshot
```

## 🐛 تصحيح الأخطاء (Debugging)

### طباعة الرسائل

```lua
print("DEBUG: " .. tostring(someVariable))
```

### فحص نوع البيانات

```lua
print("Type: " .. typeof(someVariable))
```

### المراقبة الحية

```lua
task.wait(1)  -- انتظار
```

## 📊 الإحصائيات المتقدمة

### إضافة عداد للإجراءات

```lua
local totalActions = 0
local totalTokens = 0

-- في executeActions():
totalActions = totalActions + created
print("Total actions so far: " .. totalActions)
```

## 🔐 تحسينات الأمان

### التحقق من صحة المدخلات

```lua
local function validateInput(text: string): boolean
    if text == "" then return false end
    if #text > 5000 then return false end  -- حد أقصى
    if string.find(text, "script") then return false end  -- منع كلمات معينة
    return true
end
```

### تشفير أفضل

```lua
local function encryptKey(key: string): string
    -- يمكنك استخدام مكتبة تشفير متقدمة هنا
    return HttpService:JSONEncode({
        encrypted = key,
        timestamp = os.time()
    })
end
```

## 🌐 دعم لغات إضافية

### إضافة الفرنسية (مثال)

```lua
local TRANSLATIONS = {
    AR = {
        title = "🤖 منشئ الذكاء الاصطناعي",
        runButton = "تشغيل ▸",
    },
    FR = {
        title = "🤖 Constructeur IA",
        runButton = "Exécuter ▸",
    },
    EN = {
        title = "🤖 AI Builder",
        runButton = "Run ▸",
    }
}

local LANG = "AR"  -- يمكن تغييره
```

## 🧪 الاختبار

### إنشاء سيناريو اختبار

```lua
-- اختبر مع طلب بسيط:
local testPrompt = "ابنِ مكعباً أحمر"

-- تحقق من الاستجابة:
if response and response[1] and response[1].action == "create_instance" then
    print("✅ الاختبار نجح!")
else
    print("❌ الاختبار فشل!")
end
```

## 📈 التحسينات المقترحة

### 1. تخزين محسّن
```lua
-- استخدام JSON للحفظ الكامل
plugin:SetSetting("AI_BUILDER_DATA", HttpService:JSONEncode({
    apiKey = realApiKey,
    userName = robloxUserName,
    lastUsed = os.time()
}))
```

### 2. واجهة أفضل
```lua
-- إضافة أيقونات رموز تعبيرية
-- تحسين التنسيق
-- دعم الوضع الفاتح والداكن
```

### 3. أداء أفضل
```lua
-- استخدام task.spawn بحكمة
-- تقليل الطلبات المتكررة
-- تخزين مؤقت للنتائج
```

## 🔗 الاتصالات الخارجية

### إضافة اتصال جديد

```lua
local function customApiCall(url: string, method: string, data: any)
    local ok, response = pcall(function()
        return HttpService:RequestAsync({
            Url = url,
            Method = method,
            Headers = {
                ["Content-Type"] = "application/json",
            },
            Body = HttpService:JSONEncode(data),
        })
    end)
    
    if ok and response.Success then
        return HttpService:JSONDecode(response.Body)
    else
        return nil, "فشل الاتصال"
    end
end
```

## 📚 المراجع المفيدة

### Roblox Docs
- [Roblox Plugin Development](https://create.roblox.com/docs/studio/plugins/intro)
- [Luau Documentation](https://luau-lang.org/)
- [HttpService API](https://create.roblox.com/docs/reference/engine/classes/HttpService)

### Anthropic API
- [API Documentation](https://docs.anthropic.com/)
- [Model Information](https://docs.anthropic.com/claude/reference)

## 🚀 نشر النسخة المحدثة

### خطوات النشر:

1. **اختبر بالكامل**
```bash
# جرب جميع الميزات
```

2. **حدث التوثيق**
```
README_AR.md
QUICKSTART_AR.md
```

3. **حفظ النسخة القديمة**
```
AI_Builder_Arabic_v1.lua
AI_Builder_Arabic_v2.lua (نسختك الجديدة)
```

4. **نشر**
```
ضع الملف الجديد في مجلد البرامج المساعدة
```

## 🤝 المساهمة

اتبع هذا الإجراء:

1. انسخ الملف الأصلي
2. أضف تحسيناتك
3. اختبرها جيداً
4. وثق التغييرات
5. شارك الملف الجديد

## 📝 قالب التطوير

```lua
-- تطوير جديد: [الميزة]
-- المطور: [اسمك]
-- التاريخ: 2026-08-15
-- الوصف: [وصف مختصر]

local function myNewFeature()
    -- كودك هنا
    addLogEntry("status", "✨ ميزة جديدة تم تفعيلها!")
end

-- تسجيل الدالة
myNewFeature()
```

---

**Happy Coding! 🚀💻**

تذكّر: اختبر قبل النشر! 🧪✅
