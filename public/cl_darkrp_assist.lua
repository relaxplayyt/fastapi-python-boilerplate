-- lua/autorun/client/cl_rp_hud_suite.lua
-- Полный клиентский комбайн RP HUD Suite для Garry's Mod / DarkRP
-- Открытие строго по удержанию CAPSLOCK (отпустил — закрылось; с защитой при вводе текста, чате, меню паузы, настройках и записи хоткея)
-- Включено: папки, поиск, теги, кулдауны, цепочки |, хоткеи, полное ПКМ-меню,
-- импорт старого data.txt, шпаргалка с зумом (кнопки + Ctrl+Колёсико + rules.pdf/rules.txt),
-- доход и калькулятор маников, зоны с 3D-ободком, лог зон (TTL 30-60 мин + zone_log.txt),
-- Ч/Б-список (3x СКМ + редактирование подписи), настройки, передвижная мини-плашка дохода.
-- Дополнено: полное контекстное меню биндов и папок, сортировка/drag-and-drop,
-- F1-F9, копирование/перемещение, последовательные цепочки с ожиданием результата /try.
-- Маркеры результата /try настраиваются в окне настроек; фактические фразы зависят от сервера.

RP_HUD = RP_HUD or {}

-- ==================== ТЕМЫ ====================
RP_HUD.Themes = {
    ["Emerald"] = {
        bgMain = Color(9, 15, 12, 245),
        bgCard = Color(13, 23, 19, 245),
        bgInput = Color(8, 14, 11, 255),
        border = Color(30, 58, 45, 210),
        borderHover = Color(56, 148, 106, 240),
        accent = Color(38, 178, 116),
        accentDim = Color(17, 64, 43, 235),
        text = Color(235, 245, 240),
        textMuted = Color(145, 172, 159)
    },
    ["Cyber Mint"] = {
        bgMain = Color(8, 16, 18, 245),
        bgCard = Color(12, 25, 28, 245),
        bgInput = Color(6, 13, 15, 255),
        border = Color(26, 66, 72, 210),
        borderHover = Color(45, 212, 191, 240),
        accent = Color(20, 184, 166),
        accentDim = Color(13, 66, 71, 235),
        text = Color(232, 248, 246),
        textMuted = Color(130, 175, 170)
    },
    ["Crimson Dark"] = {
        bgMain = Color(16, 10, 12, 245),
        bgCard = Color(25, 15, 18, 245),
        bgInput = Color(12, 8, 9, 255),
        border = Color(68, 30, 38, 210),
        borderHover = Color(239, 68, 68, 240),
        accent = Color(220, 58, 78),
        accentDim = Color(78, 22, 32, 235),
        text = Color(248, 236, 238),
        textMuted = Color(175, 138, 145)
    },
    ["Slate"] = {
        bgMain = Color(13, 16, 22, 245),
        bgCard = Color(20, 25, 34, 245),
        bgInput = Color(10, 13, 18, 255),
        border = Color(46, 56, 74, 210),
        borderHover = Color(96, 165, 250, 240),
        accent = Color(59, 130, 246),
        accentDim = Color(25, 52, 96, 235),
        text = Color(236, 241, 248),
        textMuted = Color(142, 155, 175)
    }
}

-- ==================== НАСТРОЙКИ ====================
RP_HUD.Settings = RP_HUD.Settings or {
    theme = "Emerald",
    accentColor = Color(38, 178, 116),
    textColor = Color(235, 245, 240),
    rainbowMode = false,
    rainbowSpeed = 0.45,
    transparency = 245,
    animSpeed = 14,
    animDuration = 180,
    enableAnim = true,
    pulseBorder = true,
    rowGlowAnim = true,
    sortMode = "custom", -- custom | newest | oldest | name | uses
    cooldownSec = 2,
    lastTab = "binder",
    showIncomeHud = true,
    showTargetTag = true,
    showZoneRings = true,
    zoneRingSegments = 56,
    zoneRingWidth = 6,
    zoneSound = true,
    zoneLogTTLMin = 30, -- 30 или 60 мин
    rulesFontScale = 1.0, -- масштаб текста шпаргалки (0.75 .. 2.0)
    incomePos = { x = -236, y = 24 },
    printerTickMoney = 500,
    printerIntervalSec = 60,
    printerTargetMoney = 10000,
    tryTimeoutSec = 8,
    trySuccessMarkers = "успешно;удачно;success;выпало удачно;вам повезло",
    tryFailureMarkers = "неудачно;провал;failure;не повезло;не получилось;не успешно;неуспешно"
}

RP_HUD.DefaultCommands = {
    ["Общее"] = {
        ["Лицензия"] = { text = "/me достает лицензию и показывает {target}", delay = 0, createdAt = os.time() - 60, seq = 1, order = 1, uses = 0 },
        ["Документы"] = { text = "/do Документы лежат на столе.|/me берет документы в руки", delay = 500, createdAt = os.time() - 30, seq = 2, order = 2, uses = 0 }
    }
}

RP_HUD.DefaultLaws = {
    { tag = "1.1", title = "Нелегальное оружие", punish = "Арест 5 мин / 1000$", desc = "Ношение крупнокалиберного оружия без лицензии." },
    { tag = "Комчас", title = "Нарушение комендантского часа", punish = "Арест 3 мин", desc = "Нахождение на улице во время комчаса." },
    { tag = "RDM", title = "Убийство без причины", punish = "Правило сервера", desc = "Запрещено убивать игроков без RP-причины." }
}

RP_HUD.Folders = RP_HUD.Folders or table.Copy(RP_HUD.DefaultCommands)
RP_HUD.Laws = RP_HUD.Laws or table.Copy(RP_HUD.DefaultLaws)
RP_HUD.Players = RP_HUD.Players or {}     -- [steamid] = { nick, status, note }
RP_HUD.Zones = RP_HUD.Zones or {}         -- { name, pos = {x,y,z}, radius, enabled }
RP_HUD.ZoneLogs = RP_HUD.ZoneLogs or {}     -- { ts, zone, nick, steamid, job, lic, _fileKey }
RP_HUD.Hotkeys = RP_HUD.Hotkeys or {}       -- ["Папка::Команда"] = KEY_*
RP_HUD.Draft = RP_HUD.Draft or { name = "", text = "", delay = "" }
RP_HUD.EditingCommand = RP_HUD.EditingCommand or nil -- { folder, name }
RP_HUD.SearchQuery = ""
RP_HUD.ActiveTimers = {}
RP_HUD.ActiveChains = RP_HUD.ActiveChains or {}
RP_HUD.ActiveContextMenu = nil
RP_HUD.CloseAfterContextMenu = false
RP_HUD.DragBindName = nil
RP_HUD.DragTargetName = nil
RP_HUD.DragInsertAfter = false
RP_HUD.Cooldowns = {}
RP_HUD.ZoneInside = {}
RP_HUD.HotkeyWasDown = {}
RP_HUD.SeqCounter = RP_HUD.SeqCounter or 100
RP_HUD.TypingLock = false
RP_HUD.ReleaseAfterTyping = false
RP_HUD.CapsWasDown = false
RP_HUD.CapsHoldActive = false
RP_HUD.MiddleWasDown = false
RP_HUD.MiddleClicks = {}
RP_HUD.PdfCacheLines = {}
RP_HUD.RainbowHue = 0
RP_HUD.Session = RP_HUD.Session or { started = false, startTime = 0, startMoney = 0 }

local DATA_DIR = "rp_hud"
local SUITE_FILE = DATA_DIR .. "/suite_data.txt"
local LEGACY_FILE = DATA_DIR .. "/data.txt"
local ZONE_LOG_FILE = DATA_DIR .. "/zone_log.txt"
local PDF_REL_PATH = DATA_DIR .. "/rules.pdf"
local TXT_REL_PATH = DATA_DIR .. "/rules.txt"

-- ==================== УТИЛИТЫ ====================
local function GetTheme()
    local base = RP_HUD.Themes[RP_HUD.Settings.theme] or RP_HUD.Themes["Emerald"]
    local t = table.Copy(base)
    t.accent = RP_HUD.Settings.accentColor or base.accent
    t.text = RP_HUD.Settings.textColor or base.text
    return t
end

local function LerpColor(t, a, b)
    return Color(
        Lerp(t, a.r, b.r),
        Lerp(t, a.g, b.g),
        Lerp(t, a.b, b.b),
        Lerp(t, a.a, b.a)
    )
end

local function DrawCard(x, y, w, h, fill, outline, radius)
    draw.RoundedBox(radius or 6, x, y, w, h, fill)
    if outline then
        surface.SetDrawColor(outline)
        surface.DrawOutlinedRect(x, y, w, h, 1)
    end
end

local function GetMoney()
    local ply = LocalPlayer()
    if IsValid(ply) and ply.getDarkRPVar then
        return tonumber(ply:getDarkRPVar("money")) or 0
    end
    return 0
end

local function FormatMoney(n)
    local sign = n < 0 and "-" or ""
    local s = tostring(math.abs(math.floor(n)))
    local formatted = string.reverse(s):gsub("(%d%d%d)", "%1 "):reverse()
    return sign .. string.TrimLeft(formatted, " ") .. "$"
end

local function FormatDuration(sec)
    sec = math.max(0, math.floor(sec))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then return string.format("%02d:%02d:%02d", h, m, s) end
    return string.format("%02d:%02d", m, s)
end

local function HotkeyKey(folder, name)
    return tostring(folder or "Общее") .. "::" .. tostring(name or "")
end

local function FormatKeyName(code)
    if not code or code <= 0 then return "—" end
    local name = input.GetKeyName(code)
    return name and string.upper(name) or tostring(code)
end

local function IsTextInputFocused()
    local focus = vgui.GetKeyboardFocus()
    if not IsValid(focus) then return false end
    return string.find(string.lower(focus:GetClassName() or ""), "textentry", 1, true) ~= nil
end

local function ClearTypingFocus()
    if IsValid(RP_HUD.Frame) then
        RP_HUD.Frame:RequestFocus()
        RP_HUD.Frame:MakePopup()
    end
    RP_HUD.TypingLock = false
    RP_HUD.ReleaseAfterTyping = true
end

local function ExpandTags(msg)
    local ply = LocalPlayer()
    local targetName = "гражданин"
    if IsValid(ply) then
        local ent = ply:GetEyeTrace().Entity
        if IsValid(ent) and ent:IsPlayer() then targetName = ent:Nick() end
    end
    msg = string.Replace(msg, "{target}", targetName)
    msg = string.Replace(msg, "{name}", IsValid(ply) and ply:Nick() or "Игрок")
    msg = string.Replace(msg, "{hp}", IsValid(ply) and tostring(ply:Health()) or "100")
    msg = string.Replace(msg, "{money}", tostring(GetMoney()))
    return msg
end

-- ==================== ШРИФТЫ ШПАРГАЛКИ (ZOOM) ====================
local RulesFontCache = {}

local function GetRulesFont(scale)
    scale = math.Clamp(tonumber(scale) or 1.0, 0.75, 2.0)
    local key = math.floor(scale * 100 + 0.5)
    if RulesFontCache[key] then return RulesFontCache[key] end

    local fontName = "RP_HUD_RulesFont_" .. key
    surface.CreateFont(fontName, {
        font = "Roboto",
        extended = true,
        size = math.max(12, math.floor(16 * scale + 0.5)),
        weight = 500,
        antialias = true
    })
    RulesFontCache[key] = fontName
    return fontName
end

-- ==================== СТИЛИЗАЦИЯ DERMA ====================
local function StyleButton(btn, opts)
    opts = opts or {}
    btn:SetText("")
    btn._anim = 0
    local th = GetTheme()
    btn._bg = table.Copy(th.bgCard)
    btn._bd = table.Copy(th.border)

    btn.Paint = function(self, w, h)
        local t = GetTheme()
        local sp = RP_HUD.Settings.enableAnim and math.Clamp((RP_HUD.Settings.animSpeed or 14) * FrameTime(), 0, 1) or 1
        local hov = self:IsHovered() or self:IsDown()
        local active = opts.isActive and opts.isActive()
        self._anim = Lerp(sp, self._anim, hov and 1 or 0)

        local tBg = active and t.accentDim or (opts.primary and Color(t.accent.r * 0.25, t.accent.g * 0.45, t.accent.b * 0.35, 242) or t.bgCard)
        local tBd = active and t.accent or (hov and t.borderHover or t.border)
        self._bg = LerpColor(sp, self._bg, tBg)
        self._bd = LerpColor(sp, self._bd, tBd)

        DrawCard(0, 0, w, h, self._bg, self._bd, opts.radius or 5)

        if active or hov then
            local barH = math.floor(h * (0.45 + 0.35 * self._anim))
            draw.RoundedBox(2, 3, (h - barH) * 0.5, 3, barH, t.accent)
        end
        if hov and RP_HUD.Settings.rowGlowAnim then
            surface.SetDrawColor(t.accent.r, t.accent.g, t.accent.b, math.floor(25 + self._anim * 45))
            surface.DrawOutlinedRect(1, 1, w - 2, h - 2, 1)
        end

        local col = hov and t.text or (opts.muted and t.textMuted or t.text)
        draw.SimpleText(opts.label or "", "DermaDefaultBold", w * 0.5 + ((active or hov) and 3 or 0), h * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function StyleEntry(entry, placeholder)
    local t = GetTheme()
    entry._placeholder = placeholder or ""
    entry:SetPlaceholderText("")
    entry:SetTextColor(t.text)
    entry:SetCursorColor(t.accent)
    entry:SetHighlightColor(t.accentDim)
    entry.OnGetFocus = function()
        RP_HUD.TypingLock = true
        RP_HUD.ReleaseAfterTyping = false
    end
    entry.Paint = function(self, w, h)
        local th = GetTheme()
        local focused = self:HasFocus() or self:IsEditing()
        DrawCard(0, 0, w, h, th.bgInput, focused and th.accent or th.border, 4)
        local val = self:GetValue() or ""
        if val == "" and self._placeholder ~= "" then
            draw.SimpleText(self._placeholder, "DermaDefault", 8, h * 0.5, Color(th.textMuted.r, th.textMuted.g, th.textMuted.b, focused and 120 or 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self:DrawTextEntryText(th.text, th.accent, th.textMuted)
    end
end

local function StyleListView(list)
    list:SetPaintBackground(false)
    list.Paint = function(self, w, h)
        local t = GetTheme()
        DrawCard(0, 0, w, h, t.bgInput, t.border, 5)
    end
    for _, col in ipairs(list.Columns or {}) do
        if IsValid(col) and IsValid(col.Header) then
            col.Header:SetTextColor(GetTheme().textMuted)
            col.Header.Paint = function(self, w, h)
                local t = GetTheme()
                draw.RoundedBox(3, 0, 0, w, h, t.bgCard)
                surface.SetDrawColor(t.border)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
        end
    end
end

local function StyleLine(line, tint)
    line._hovAnim = 0
    for _, col in ipairs(line.Columns or {}) do
        if IsValid(col) then col:SetTextColor(tint or GetTheme().text) end
    end
    line.Paint = function(self, w, h)
        local t = GetTheme()
        local sp = RP_HUD.Settings.enableAnim and math.Clamp((RP_HUD.Settings.animSpeed or 14) * FrameTime(), 0, 1) or 1
        self._hovAnim = Lerp(sp, self._hovAnim, self:IsHovered() and 1 or 0)
        if self:IsSelected() then
            draw.RoundedBox(4, 1, 1, w - 2, h - 2, t.accentDim)
            draw.RoundedBox(2, 2, 4, 3, h - 8, t.accent)
        elseif self._hovAnim > 0.01 then
            draw.RoundedBox(4, 1, 1, w - 2, h - 2, Color(t.accent.r * 0.22, t.accent.g * 0.34, t.accent.b * 0.28, math.floor(self._hovAnim * 165)))
        end
    end
end

-- ==================== СОХРАНЕНИЕ / МИГРАЦИЯ ====================
local function NormalizeCommands()
    for _, folderData in pairs(RP_HUD.Folders or {}) do
        local list = {}
        for name, cmd in pairs(folderData) do
            if type(cmd) == "table" then
                cmd.createdAt = cmd.createdAt or os.time()
                cmd.seq = cmd.seq or 1
                cmd.uses = cmd.uses or 0
                table.insert(list, { name = name, cmd = cmd })
            end
        end
        table.sort(list, function(a, b)
            local oa = a.cmd.order or a.cmd.seq or 0
            local ob = b.cmd.order or b.cmd.seq or 0
            if oa == ob then return string.lower(a.name) < string.lower(b.name) end
            return oa < ob
        end)
        for i, item in ipairs(list) do item.cmd.order = i end
    end
end

local function AppendZoneLogFile(entry)
    if not file.IsDir(DATA_DIR, "DATA") then file.CreateDir(DATA_DIR) end
    local line = string.format("[%s] [%s] %s (%s) | %s | %s\n",
        os.date("%Y-%m-%d %H:%M:%S", entry.ts or os.time()),
        entry.zone or "?", entry.nick or "?", entry.steamid or "?", entry.job or "?", entry.lic or ""
    )
    file.Append(ZONE_LOG_FILE, line)
end

function RP_HUD.SaveData(includeDraft)
    if includeDraft ~= false and IsValid(RP_HUD.NameEntry) then
        RP_HUD.Draft = {
            name = RP_HUD.NameEntry:GetValue() or "",
            text = RP_HUD.TextEntry:GetValue() or "",
            delay = RP_HUD.DelayEntry:GetValue() or ""
        }
    end
    NormalizeCommands()
    if not file.IsDir(DATA_DIR, "DATA") then file.CreateDir(DATA_DIR) end
    file.Write(SUITE_FILE, util.TableToJSON({
        folders = RP_HUD.Folders,
        laws = RP_HUD.Laws,
        players = RP_HUD.Players,
        zones = RP_HUD.Zones,
        zoneLogs = RP_HUD.ZoneLogs,
        hotkeys = RP_HUD.Hotkeys,
        draft = RP_HUD.Draft,
        settings = RP_HUD.Settings
    }, true))

    if RP_HUD.ZoneLogs and #RP_HUD.ZoneLogs > 0 then
        local last = RP_HUD.ZoneLogs[1]
        local key = tostring(last.ts or 0) .. "_" .. tostring(last.steamid or "") .. "_" .. tostring(last.zone or "")
        if last._fileKey ~= key then
            last._fileKey = key
            AppendZoneLogFile(last)
        end
    end
end

local function TryExtractFolders(tbl)
    if type(tbl) ~= "table" then return nil end
    if type(tbl.folders) == "table" and table.Count(tbl.folders) > 0 then return tbl.folders end
    return nil
end

function RP_HUD.ImportLegacyDataTxt()
    if not file.Exists(LEGACY_FILE, "DATA") then
        chat.AddText(Color(239, 68, 68), "[RP HUD] ", color_white, "data/rp_hud/data.txt не найден.")
        return false
    end
    local raw = file.Read(LEGACY_FILE, "DATA") or ""
    local tbl = util.JSONToTable(raw)
    if type(tbl) ~= "table" then
        chat.AddText(Color(239, 68, 68), "[RP HUD] ", color_white, "Не удалось распарсить data.txt как JSON.")
        return false
    end

    local count = 0
    local function Walk(node, folderName)
        if type(node) ~= "table" then return end
        for k, v in pairs(node) do
            if type(v) == "table" and isstring(v.text) then
                local fname = isstring(folderName) and folderName or "Импорт data.txt"
                local cname = isstring(k) and k or ("Команда #" .. (count + 1))
                RP_HUD.Folders[fname] = RP_HUD.Folders[fname] or {}
                RP_HUD.Folders[fname][cname] = {
                    text = v.text,
                    delay = tonumber(v.delay) or 0,
                    uses = tonumber(v.uses) or 0,
                    createdAt = tonumber(v.createdAt) or os.time(),
                    seq = count + 1,
                    order = count + 1
                }
                count = count + 1
            elseif type(v) == "table" then
                Walk(v, isstring(k) and k or folderName)
            end
        end
    end

    if TryExtractFolders(tbl) then
        for fn, cmds in pairs(tbl.folders) do
            if type(cmds) == "table" then
                RP_HUD.Folders[fn] = RP_HUD.Folders[fn] or {}
                for cname, cdata in pairs(cmds) do
                    if type(cdata) == "table" and isstring(cdata.text) then
                        RP_HUD.Folders[fn][cname] = cdata
                        count = count + 1
                    end
                end
            end
        end
    else
        Walk(tbl, "Импорт data.txt")
    end

    if count > 0 then
        RP_HUD.CurrentFolder = next(RP_HUD.Folders)
        RP_HUD.SaveData(false)
        if IsValid(RP_HUD.FolderBar) then RP_HUD.RebuildFolders(RP_HUD.FolderBar) end
        if IsValid(RP_HUD.CommandList) then RP_HUD.RefreshList() end
        chat.AddText(Color(34, 197, 94), "[RP HUD] ", color_white, "Импортировано команд из data.txt: " .. count)
        return true
    end
    chat.AddText(Color(250, 204, 21), "[RP HUD] ", color_white, "В data.txt не найдено структур команд.")
    return false
end

function RP_HUD.LoadData()
    local folders
    if file.Exists(SUITE_FILE, "DATA") then
        local tbl = util.JSONToTable(file.Read(SUITE_FILE, "DATA") or "")
        if tbl then
            folders = TryExtractFolders(tbl)
            RP_HUD.Laws = tbl.laws or table.Copy(RP_HUD.DefaultLaws)
            RP_HUD.Players = tbl.players or {}
            RP_HUD.Zones = tbl.zones or {}
            RP_HUD.ZoneLogs = tbl.zoneLogs or {}
            RP_HUD.Hotkeys = tbl.hotkeys or {}
            RP_HUD.Draft = table.Merge({ name = "", text = "", delay = "" }, tbl.draft or {})
            if tbl.settings then
                RP_HUD.Settings = table.Merge(RP_HUD.Settings, tbl.settings)
                if tbl.settings.accentColor then
                    local ac = tbl.settings.accentColor
                    RP_HUD.Settings.accentColor = Color(ac.r or 38, ac.g or 178, ac.b or 116)
                end
            end
        end
    end

    if not folders then
        local ck = cookie.GetString("rp_hud_data")
        if ck then folders = TryExtractFolders(util.JSONToTable(ck)) end
    end

    RP_HUD.Folders = folders or table.Copy(RP_HUD.DefaultCommands)
    NormalizeCommands()
end

-- ==================== ЛОГ ЗОН (TTL 30-60 МИН) ====================
function RP_HUD.CleanupZoneLogs()
    local ttlMin = tonumber(RP_HUD.Settings.zoneLogTTLMin) or 30
    local cutoff = os.time() - (ttlMin * 60)
    local kept = {}
    for _, e in ipairs(RP_HUD.ZoneLogs or {}) do
        if (e.ts or 0) >= cutoff then table.insert(kept, e) end
    end
    RP_HUD.ZoneLogs = kept
end

timer.Create("RP_HUD_ZoneLogGC", 60, 0, function()
    RP_HUD.CleanupZoneLogs()
    if IsValid(RP_HUD.ZoneLogList) then RP_HUD.RefreshZoneLogList() end
end)

-- ==================== PDF / TXT ПРАВИЛА ====================
function RP_HUD.ReloadRulesFile()
    RP_HUD.PdfCacheLines = {}
    local txt = ""
    if file.Exists(TXT_REL_PATH, "DATA") then
        txt = file.Read(TXT_REL_PATH, "DATA") or ""
    elseif file.Exists(PDF_REL_PATH, "DATA") then
        local raw = file.Read(PDF_REL_PATH, "DATA") or ""
        local chunks = {}
        for lit in string.gmatch(raw, "%(([^%)\r\n]+)%)%s*Tj") do table.insert(chunks, lit) end
        for arr in string.gmatch(raw, "%[(.-)%]%s*TJ") do
            for lit in string.gmatch(arr, "%(([^%)\r\n]+)%)") do table.insert(chunks, lit) end
        end
        txt = table.concat(chunks, " ")
        if #txt < 20 then
            txt = "[PDF найден, но текст зашифрован/сжат или в картинках. Положи текстовую копию в data/rp_hud/rules.txt для точного поиска.]"
        end
    end
    for line in string.gmatch(txt .. "\n", "([^\r\n]+)\r?\n") do
        line = string.Trim(line)
        if line ~= "" then table.insert(RP_HUD.PdfCacheLines, line) end
    end
end

-- ==================== БИНДЕР: ОПЕРАЦИИ И ХОТКЕИ ====================
local function OpenTrackedMenu()
    local menu = DermaMenu()
    RP_HUD.ActiveContextMenu = menu
    menu.OnRemove = function(self)
        if RP_HUD.ActiveContextMenu == self then RP_HUD.ActiveContextMenu = nil end
    end
    return menu
end

local function SendBindChat(text)
    text = ExpandTags(string.Trim(tostring(text or "")))
    if text == "" or not IsValid(LocalPlayer()) then return end
    LocalPlayer():ConCommand("say " .. text)
end

local function LowerTryText(value)
    local text = string.lower(tostring(value or ""))
    text = string.gsub(text, "([\208\209])([\128-\191])", function(first, second)
        local a, b = string.byte(first), string.byte(second)
        if a == 208 and b >= 144 and b <= 159 then
            b = b + 32
        elseif a == 208 and b >= 160 and b <= 175 then
            a = 209
            b = b - 32
        elseif a == 208 and b == 129 then
            a = 209
            b = 145
        end
        return string.char(a, b)
    end)
    return text
end

local function SplitMarkerList(value)
    local out = {}
    for marker in string.gmatch(LowerTryText(value) .. ";", "(.-);") do
        marker = string.Trim(marker)
        if marker ~= "" then out[#out + 1] = marker end
    end
    return out
end

local function ClassifyTryResult(message)
    local lowered = LowerTryText(message)
    if lowered == "" then return nil end
    local success = SplitMarkerList(RP_HUD.Settings.trySuccessMarkers)
    local failure = SplitMarkerList(RP_HUD.Settings.tryFailureMarkers)
    for _, marker in ipairs(failure) do
        if string.find(lowered, marker, 1, true) then return false end
    end
    for _, marker in ipairs(success) do
        if string.find(lowered, marker, 1, true) then return true end
    end
    return nil
end

local function ScheduleChainNextStep(chain, delay)
    local timerId = "RP_HUD_ChainResume_" .. util.CRC(chain.id .. "_" .. tostring(SysTime()))
    RP_HUD.ActiveTimers[timerId] = true
    timer.Create(timerId, math.max(0, tonumber(delay) or 0), 1, function()
        RP_HUD.ActiveTimers[timerId] = nil
        if RP_HUD.ActiveChains[chain.id] then
            chain.step = chain.step + 1
            RP_HUD.RunChainStep(chain)
        end
    end)
end

function RP_HUD.FinishTry(success)
    local chain = RP_HUD.WaitingTry
    if not chain then return end
    RP_HUD.WaitingTry = nil
    if chain.timerId then timer.Remove(chain.timerId) RP_HUD.ActiveTimers[chain.timerId] = nil end
    if success then
        local cmd = chain.command
        if cmd.trySuccessEnabled and string.Trim(cmd.trySuccessText or "") ~= "" then
            SendBindChat(cmd.trySuccessText)
        end
        ScheduleChainNextStep(chain, (tonumber(cmd.delay) or 0) / 1000)
    else
        local cmd = chain.command
        if cmd.tryFailureEnabled and string.Trim(cmd.tryFailureText or "") ~= "" then SendBindChat(cmd.tryFailureText) end
        RP_HUD.ActiveChains[chain.id] = nil
        chat.AddText(Color(239, 68, 68), "[RP HUD] ", color_white, "Цепочка остановлена: /try неудачен.")
    end
end

function RP_HUD.RunChainStep(chain)
    if not chain or not RP_HUD.ActiveChains[chain.id] then return end
    if chain.step > #chain.parts then
        RP_HUD.ActiveChains[chain.id] = nil
        return
    end

    local raw = string.Trim(chain.parts[chain.step] or "")
    if raw == "" then
        chain.step = chain.step + 1
        RP_HUD.RunChainStep(chain)
        return
    end

    local isTry = string.match(string.lower(raw), "^/try[%s%p]") ~= nil or string.lower(raw) == "/try"

    if isTry and chain.command.tryCheck then
        local timeout = math.Clamp(
            tonumber(chain.command.tryTimeout) or
            tonumber(RP_HUD.Settings.tryTimeoutSec) or 8,
            1,
            60
        )

        local timerId = "RP_HUD_TryTimeout_" .. util.CRC(
            chain.id .. "_" .. tostring(SysTime())
        )

        -- СНАЧАЛА включаем ожидание результата
        RP_HUD.WaitingTry = {
            chain = chain,
            command = chain.command,
            timerId = timerId
        }

        -- Затем запускаем таймер ожидания
        RP_HUD.ActiveTimers[timerId] = true

        timer.Create(timerId, timeout, 1, function()
            RP_HUD.ActiveTimers[timerId] = nil

            if RP_HUD.WaitingTry and RP_HUD.WaitingTry.chain == chain then
                RP_HUD.WaitingTry = nil
                RP_HUD.ActiveChains[chain.id] = nil

                chat.AddText(
                    Color(250, 204, 21),
                    "[RP HUD] ",
                    color_white,
                    "Ответ на /try не получен за " .. timeout .. " сек. Цепочка остановлена."
                )
            end
        end)

        -- Только теперь отправляем /try
        SendBindChat(raw)

        return
    end

    SendBindChat(raw)
    chain.step = chain.step + 1
    local delay = math.max(0, (tonumber(chain.command.delay) or 0) / 1000)
    if chain.step <= #chain.parts then
        local timerId = "RP_HUD_ChainStep_" .. util.CRC(chain.id .. "_" .. tostring(SysTime()))
        RP_HUD.ActiveTimers[timerId] = true
        timer.Create(timerId, delay, 1, function()
            RP_HUD.ActiveTimers[timerId] = nil
            RP_HUD.RunChainStep(chain)
        end)
    else
        RP_HUD.ActiveChains[chain.id] = nil
    end
end

function RP_HUD.StopChains()
    for id in pairs(RP_HUD.ActiveTimers) do timer.Remove(id) RP_HUD.ActiveTimers[id] = nil end
    RP_HUD.ActiveChains = {}
    RP_HUD.WaitingTry = nil
    chat.AddText(GetTheme().accent, "[RP HUD] ", color_white, "Цепочки остановлены.")
end

function RP_HUD.ExecuteCommand(folder, name)
    if RP_HUD.WaitingTry then
        chat.AddText(Color(250, 204, 21), "[RP HUD] ", color_white, "Сначала дождись результата текущего /try или останови цепочку.")
        return
    end
    local cmd = RP_HUD.Folders[folder] and RP_HUD.Folders[folder][name]
    if not cmd then return end
    local cd = tonumber(RP_HUD.Settings.cooldownSec) or 0
    local key = HotkeyKey(folder, name)
    local now = CurTime()
    if cd > 0 and (RP_HUD.Cooldowns[key] or 0) > now then
        chat.AddText(Color(220, 58, 78), "[RP HUD] ", color_white, "Кулдаун: " .. math.ceil((RP_HUD.Cooldowns[key] - now) * 10) / 10 .. " сек.")
        return
    end
    RP_HUD.Cooldowns[key] = now + cd
    cmd.uses = (cmd.uses or 0) + 1
    local chainId = "RP_HUD_Chain_" .. util.CRC(key .. "_" .. tostring(SysTime()))
    local chain = { id = chainId, folder = folder, name = name, command = cmd, parts = string.Split(cmd.text or "", "|"), step = 1 }
    RP_HUD.ActiveChains[chainId] = true
    RP_HUD.RunChainStep(chain)
    RP_HUD.SaveData(false)
    if IsValid(RP_HUD.CommandList) then RP_HUD.RefreshList() end
end

hook.Add("OnPlayerChat", "RP_HUD_TryResultPlayerChat", function(ply, text)
    if not RP_HUD.WaitingTry then return end

    print("[RP HUD TRY DEBUG] OnPlayerChat:", tostring(text))

    local result = ClassifyTryResult(text)

    print("[RP HUD TRY DEBUG] Результат:", tostring(result))

    if result ~= nil then
        RP_HUD.FinishTry(result)
    end
end)

hook.Add("ChatText", "RP_HUD_TryResultChatText", function(_, _, text, messageType)
    if not RP_HUD.WaitingTry then return end

    print("[RP HUD TRY DEBUG] ChatText:", tostring(text))

    local result = ClassifyTryResult(text)

    print("[RP HUD TRY DEBUG] Результат ChatText:", tostring(result))

    if result ~= nil then
        RP_HUD.FinishTry(result)
    end
end)

function RP_HUD.DuplicateCommand(folder, name)
    local f = RP_HUD.Folders[folder]
    local cmd = f and f[name]
    if not cmd then return end
    local base = name .. " (копия)"
    local newName = base
    local idx = 2
    while f[newName] do newName = base .. " " .. idx idx = idx + 1 end
    RP_HUD.SeqCounter = RP_HUD.SeqCounter + 1
    local copy = table.Copy(cmd)
    copy.uses = 0
    copy.seq = RP_HUD.SeqCounter
    copy.order = table.Count(f) + 1
    f[newName] = copy
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.MoveCommand(fromFolder, name, toFolder)
    if fromFolder == toFolder then return end
    local src = RP_HUD.Folders[fromFolder]
    local cmd = src and src[name]
    if not cmd then return end
    RP_HUD.Folders[toFolder] = RP_HUD.Folders[toFolder] or {}
    local targetName = name
    local suffix = 2
    if RP_HUD.Folders[toFolder][targetName] then
        targetName = name .. " (" .. fromFolder .. ")"
        while RP_HUD.Folders[toFolder][targetName] do
            targetName = name .. " (" .. fromFolder .. " " .. suffix .. ")"
            suffix = suffix + 1
        end
    end
    RP_HUD.Folders[toFolder][targetName] = table.Copy(cmd)
    local oldHk = RP_HUD.Hotkeys[HotkeyKey(fromFolder, name)]
    if oldHk then
        RP_HUD.Hotkeys[HotkeyKey(toFolder, targetName)] = oldHk
        RP_HUD.Hotkeys[HotkeyKey(fromFolder, name)] = nil
    end
    src[name] = nil
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.MoveCommandOrder(folder, name, direction)
    RP_HUD.Settings.sortMode = "custom"
    local ordered = RP_HUD.GetOrderedCommands(folder)
    local index
    for i, item in ipairs(ordered) do if item.name == name then index = i break end end
    if not index then return end
    local target = index + (tonumber(direction) or 0)
    if target < 1 or target > #ordered then return end
    ordered[index], ordered[target] = ordered[target], ordered[index]
    for i, item in ipairs(ordered) do item.cmd.order = i end
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.SwapCommandOrder(folder, firstName, secondName)
    RP_HUD.Settings.sortMode = "custom"
    if firstName == secondName then return end
    local data = RP_HUD.Folders[folder]
    if not data or not data[firstName] or not data[secondName] then return end
    local a, b = data[firstName].order or 0, data[secondName].order or 0
    data[firstName].order, data[secondName].order = b, a
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.PlaceBindAt(folder, sourceName, targetName, insertAfter)
    RP_HUD.Settings.sortMode = "custom"
    local data = RP_HUD.Folders[folder]
    if not data or sourceName == targetName or not data[sourceName] or not data[targetName] then return end
    local ordered = RP_HUD.GetOrderedCommands(folder)
    local moving
    local remaining = {}
    for _, item in ipairs(ordered) do
        if item.name == sourceName then moving = item else remaining[#remaining + 1] = item end
    end
    if not moving then return end
    local targetIndex
    for i, item in ipairs(remaining) do if item.name == targetName then targetIndex = i break end end
    if not targetIndex then return end
    table.insert(remaining, targetIndex + (insertAfter and 1 or 0), moving)
    for i, item in ipairs(remaining) do item.cmd.order = i end
    RP_HUD.DragBindName, RP_HUD.DragTargetName, RP_HUD.DragInsertAfter = nil, nil, false
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.CopyCommandToFolder(fromFolder, name, toFolder)
    local src = RP_HUD.Folders[fromFolder]
    local cmd = src and src[name]
    if not cmd or not RP_HUD.Folders[toFolder] then return end
    local targetName = name
    local suffix = 2
    while RP_HUD.Folders[toFolder][targetName] do
        targetName = name .. " (копия " .. suffix .. ")"
        suffix = suffix + 1
    end
    local copy = table.Copy(cmd)
    copy.uses = 0
    copy.order = table.Count(RP_HUD.Folders[toFolder]) + 1
    RP_HUD.Folders[toFolder][targetName] = copy
    RP_HUD.SaveData(false)
    RP_HUD.RefreshList()
end

function RP_HUD.OpenRowMenu(folder, name)
    local data = RP_HUD.Folders[folder]
    local cmd = data and data[name]
    if not cmd then return end
    local menu = OpenTrackedMenu()
    menu:AddOption("Выполнить", function() RP_HUD.ExecuteCommand(folder, name) end)
    menu:AddOption("Редактировать", function()
        RP_HUD.EditingCommand = { folder = folder, name = name }
        if IsValid(RP_HUD.NameEntry) then RP_HUD.NameEntry:SetText(name) end
        if IsValid(RP_HUD.TextEntry) then RP_HUD.TextEntry:SetText(cmd.text or "") end
        if IsValid(RP_HUD.DelayEntry) then RP_HUD.DelayEntry:SetText(tostring(cmd.delay or 0)) end
        if IsValid(RP_HUD.TryCheckBox) then RP_HUD.TryCheckBox:SetValue(cmd.tryCheck and 1 or 0) end
        if IsValid(RP_HUD.TrySuccessCheckBox) then RP_HUD.TrySuccessCheckBox:SetValue(cmd.trySuccessEnabled and 1 or 0) end
        if IsValid(RP_HUD.TrySuccessEntry) then RP_HUD.TrySuccessEntry:SetText(cmd.trySuccessText or "") end
        if IsValid(RP_HUD.TryFailureCheckBox) then RP_HUD.TryFailureCheckBox:SetValue(cmd.tryFailureEnabled and 1 or 0) end
        if IsValid(RP_HUD.TryFailureEntry) then RP_HUD.TryFailureEntry:SetText(cmd.tryFailureText or "") end
        if IsValid(RP_HUD.TryTimeoutEntry) then RP_HUD.TryTimeoutEntry:SetText(tostring(cmd.tryTimeout or RP_HUD.Settings.tryTimeoutSec or 8)) end
    end)
    menu:AddOption("Поднять выше", function() RP_HUD.MoveCommandOrder(folder, name, -1) end)
    menu:AddOption("Опустить ниже", function() RP_HUD.MoveCommandOrder(folder, name, 1) end)
    local swap, _ = menu:AddSubMenu("Сменить местами с...")
    for _, item in ipairs(RP_HUD.GetOrderedCommands(folder)) do
        if item.name ~= name then
            local otherName = item.name
            swap:AddOption(otherName, function() RP_HUD.SwapCommandOrder(folder, name, otherName) end)
        end
    end
    local hotkeySub, _ = menu:AddSubMenu("Назначить хоткей")
    for i = 1, 9 do
        local code = _G["KEY_F" .. i]
        if code then hotkeySub:AddOption("F" .. i, function()
            RP_HUD.Hotkeys[HotkeyKey(folder, name)] = code
            RP_HUD.SaveData(false)
            RP_HUD.RefreshList()
        end) end
    end
    local currentHotkey = RP_HUD.Hotkeys[HotkeyKey(folder, name)]
    if currentHotkey then
        hotkeySub:AddOption("Снять назначение", function()
            RP_HUD.Hotkeys[HotkeyKey(folder, name)] = nil
            RP_HUD.SaveData(false)
            RP_HUD.RefreshList()
        end)
    end
    menu:AddOption("Дублировать", function() RP_HUD.DuplicateCommand(folder, name) end)
    local copySub, _ = menu:AddSubMenu("Копировать в папку")
    local moveSub, _ = menu:AddSubMenu("Переместить в папку")
    for fn in pairs(RP_HUD.Folders) do
        if fn ~= folder then
            local targetFolder = fn
            copySub:AddOption(targetFolder, function() RP_HUD.CopyCommandToFolder(folder, name, targetFolder) end)
            moveSub:AddOption(targetFolder, function() RP_HUD.MoveCommand(folder, name, targetFolder) end)
        end
    end
    menu:AddOption("Копировать текст", function() SetClipboardText(cmd.text or "") end)
    menu:AddOption("Удалить", function()
        data[name] = nil
        RP_HUD.Hotkeys[HotkeyKey(folder, name)] = nil
        RP_HUD.SaveData(false)
        RP_HUD.RefreshList()
    end)
    menu:Open()
end

function RP_HUD.OpenTabMenu(folderName)
    if not RP_HUD.Folders[folderName] then return end
    local menu = OpenTrackedMenu()
    menu:AddOption("Переименовать", function()
        Derma_StringRequest("Переименовать папку", "Новое имя:", folderName, function(newName)
            newName = string.Trim(newName or "")
            if newName == "" or newName == folderName or RP_HUD.Folders[newName] then return end
            RP_HUD.Folders[newName] = RP_HUD.Folders[folderName]
            RP_HUD.Folders[folderName] = nil
            for key, code in pairs(table.Copy(RP_HUD.Hotkeys)) do
                local prefix = folderName .. "::"
                if string.StartWith(key, prefix) then
                    RP_HUD.Hotkeys[newName .. "::" .. string.sub(key, #prefix + 1)] = code
                    RP_HUD.Hotkeys[key] = nil
                end
            end
            if RP_HUD.CurrentFolder == folderName then RP_HUD.CurrentFolder = newName end
            RP_HUD.SaveData(false)
            if IsValid(RP_HUD.FolderBar) then RP_HUD.RebuildFolders(RP_HUD.FolderBar) end
            RP_HUD.RefreshList()
        end)
    end)
    if table.Count(RP_HUD.Folders) > 1 then
        menu:AddOption("Удалить папку", function()
            RP_HUD.Folders[folderName] = nil
            for key in pairs(table.Copy(RP_HUD.Hotkeys)) do if string.StartWith(key, folderName .. "::") then RP_HUD.Hotkeys[key] = nil end end
            if RP_HUD.CurrentFolder == folderName then RP_HUD.CurrentFolder = next(RP_HUD.Folders) end
            RP_HUD.SaveData(false)
            if IsValid(RP_HUD.FolderBar) then RP_HUD.RebuildFolders(RP_HUD.FolderBar) end
            RP_HUD.RefreshList()
        end)
    end
    menu:Open()
end

function RP_HUD.PromptBindHotkey(folder, name)
    if IsValid(RP_HUD.HotkeyFrame) then RP_HUD.HotkeyFrame:Remove() end
    local f = vgui.Create("DFrame")
    f:SetSize(380, 140) f:Center() f:SetTitle("Хоткей: " .. tostring(name)) f:MakePopup()
    RP_HUD.HotkeyFrame = f
    f.Paint = function(self, w, h) DrawCard(0, 0, w, h, GetTheme().bgMain, GetTheme().accent, 8) end

    local captured = false
    f.Think = function(self)
        if captured then return end
        for code = 1, 159 do
            if code ~= KEY_CAPSLOCK and code ~= KEY_ESCAPE and input.IsKeyDown(code) then
                captured = true
                RP_HUD.Hotkeys[HotkeyKey(folder, name)] = code
                RP_HUD.SaveData(false)
                if IsValid(RP_HUD.CommandList) then RP_HUD.RefreshList() end
                chat.AddText(GetTheme().accent, "[RP HUD] ", color_white, "Хоткей для «", name, "»: ", FormatKeyName(code))
                self:Remove()
                return
            end
        end
    end

    local lbl = vgui.Create("DLabel", f)
    lbl:Dock(FILL) lbl:SetContentAlignment(5)
    lbl:SetText("Нажми любую клавишу (кроме CapsLock/Esc)...")
    lbl:SetTextColor(GetTheme().text)
end

function RP_HUD.GetOrderedCommands(folder)
    local folderData = RP_HUD.Folders[folder] or {}
    local q = string.lower(string.Trim(RP_HUD.SearchQuery or ""))
    local entries = {}
    for name, cmd in pairs(folderData) do
        if type(cmd) == "table" then
            if q == "" or string.find(string.lower(name), q, 1, true) or string.find(string.lower(cmd.text or ""), q, 1, true) then
                table.insert(entries, { name = name, cmd = cmd })
            end
        end
    end
    local mode = RP_HUD.Settings.sortMode or "custom"
    table.sort(entries, function(a, b)
        if mode == "newest" then return (a.cmd.createdAt or 0) > (b.cmd.createdAt or 0) end
        if mode == "oldest" then return (a.cmd.createdAt or 0) < (b.cmd.createdAt or 0) end
        if mode == "name" then return string.lower(a.name) < string.lower(b.name) end
        if mode == "uses" then return (a.cmd.uses or 0) > (b.cmd.uses or 0) end
        return (a.cmd.order or 0) < (b.cmd.order or 0)
    end)
    return entries
end

-- ==================== Ч/Б СПИСОК + 3X СКМ ====================
function RP_HUD.ToggleBlacklistByAim()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local ent = ply:GetEyeTrace().Entity
    if not IsValid(ent) or not ent:IsPlayer() then return end
    local sid, nick = ent:SteamID(), ent:Nick()
    local ex = RP_HUD.Players[sid]
    if not ex then
        RP_HUD.Players[sid] = { nick = nick, status = "black", note = "Добавлен 3x СКМ" }
        chat.AddText(Color(239, 68, 68), "[Ч/Б] ", color_white, nick .. " -> ЧЁРНЫЙ.")
    elseif ex.status == "black" then
        ex.status = "white" ex.nick = nick ex.note = "Надёжный"
        chat.AddText(Color(34, 197, 94), "[Ч/Б] ", color_white, nick .. " -> БЕЛЫЙ.")
    else
        RP_HUD.Players[sid] = nil
        chat.AddText(GetTheme().accent, "[Ч/Б] ", color_white, nick .. " удалён.")
    end
    RP_HUD.SaveData(false)
    if IsValid(RP_HUD.PlayersList) then RP_HUD.RefreshPlayersList() end
end

-- ==================== ЗОНЫ + 3D-ОБОДОК ====================
local function IsPoliceJob(ply)
    local job = string.lower(team.GetName(ply:Team()) or "")
    return string.find(job, "полиц", 1, true) or string.find(job, "cop", 1, true) or string.find(job, "swat", 1, true) or (ply.isCP and ply:isCP())
end

timer.Create("RP_HUD_ZonesCheck", 0.6, 0, function()
    local me = LocalPlayer()
    if not IsValid(me) then return end
    RP_HUD.CleanupZoneLogs()
    for zi, z in ipairs(RP_HUD.Zones or {}) do
        if z.enabled ~= false then
            local center = Vector(z.pos.x, z.pos.y, z.pos.z)
            local rad = tonumber(z.radius) or 350
            RP_HUD.ZoneInside[zi] = RP_HUD.ZoneInside[zi] or {}
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply ~= me and ply:Alive() then
                    local inside = ply:GetPos():Distance(center) <= rad
                    local uid = ply:UserID()
                    if inside and not RP_HUD.ZoneInside[zi][uid] then
                        RP_HUD.ZoneInside[zi][uid] = true
                        local job = team.GetName(ply:Team()) or "?"
                        local lic = (ply.getDarkRPVar and ply:getDarkRPVar("HasGunlicense")) and "Есть лицензия" or "Нет лицензии"
                        local cop = IsPoliceJob(ply) and (" [ПОЛИЦИЯ • " .. lic .. "]") or ""
                        if RP_HUD.Settings.zoneSound then surface.PlaySound("buttons/button17.wav") end
                        chat.AddText(GetTheme().accent, "[Зона «" .. z.name .. "»] ", color_white, ply:Nick(), Color(145, 172, 159), " (" .. job .. ")", Color(250, 204, 21), cop)
                        local entry = { ts = os.time(), zone = z.name, nick = ply:Nick(), steamid = ply:SteamID(), job = job, lic = lic }
                        table.insert(RP_HUD.ZoneLogs, 1, entry)
                        if #RP_HUD.ZoneLogs > 300 then table.remove(RP_HUD.ZoneLogs) end
                        RP_HUD.SaveData(false)
                        if IsValid(RP_HUD.ZoneLogList) then RP_HUD.RefreshZoneLogList() end
                    elseif not inside then
                        RP_HUD.ZoneInside[zi][uid] = nil
                    end
                end
            end
        end
    end
end)

hook.Add("PostDrawOpaqueRenderables", "RP_HUD_ZoneRings", function()
    if not RP_HUD.Settings.showZoneRings then return end
    local col = GetTheme().accent
    render.SetColorMaterial()
    local segs = math.Clamp(tonumber(RP_HUD.Settings.zoneRingSegments) or 56, 16, 128)
    local width = math.Clamp(tonumber(RP_HUD.Settings.zoneRingWidth) or 6, 2, 24)
    for _, z in ipairs(RP_HUD.Zones or {}) do
        if z.enabled ~= false then
            local center = Vector(z.pos.x, z.pos.y, z.pos.z + 6)
            local rad = tonumber(z.radius) or 350
            local prev
            for i = 0, segs do
                local ang = (i / segs) * math.pi * 2
                local pt = center + Vector(math.cos(ang) * rad, math.sin(ang) * rad, 0)
                if prev then render.DrawBeam(prev, pt, width, 0, 1, Color(col.r, col.g, col.b, 235)) end
                prev = pt
            end
        end
    end
end)

-- ==================== ПЕРЕДВИЖНАЯ ПЛАШКА + Ч/Б ПОД ПРИЦЕЛОМ ====================
local IncomeDrag = { active = false, ox = 0, oy = 0 }

hook.Add("HUDPaint", "RP_HUD_OverlayWidgets", function()
    local me = LocalPlayer()
    if not IsValid(me) then return end
    local t = GetTheme()

    if RP_HUD.Settings.showTargetTag then
        local ent = me:GetEyeTrace().Entity
        if IsValid(ent) and ent:IsPlayer() then
            local info = RP_HUD.Players[ent:SteamID()]
            if info then
                local col = info.status == "black" and Color(239, 68, 68) or (info.status == "white" and Color(34, 197, 94) or Color(234, 179, 8))
                local prefix = info.status == "black" and "[ЧЁРНЫЙ] " or (info.status == "white" and "[БЕЛЫЙ] " or "[ПОДПИСЬ] ")
                draw.SimpleTextOutlined(prefix .. (info.note ~= "" and info.note or info.nick), "DermaDefaultBold", ScrW() * 0.5, ScrH() * 0.5 + 36, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 220))
            end
        end
    end

    if RP_HUD.Settings.showIncomeHud ~= false then
        if not RP_HUD.Session.started then
            RP_HUD.Session.started = true
            RP_HUD.Session.startTime = CurTime()
            RP_HUD.Session.startMoney = GetMoney()
        end
        local w, h = 228, 62
        local pos = RP_HUD.Settings.incomePos or { x = -236, y = 24 }
        local x = (pos.x or -236) < 0 and (ScrW() + pos.x) or pos.x
        local y = pos.y or 24
        x = math.Clamp(x, 6, math.max(6, ScrW() - w - 6))
        y = math.Clamp(y, 6, math.max(6, ScrH() - h - 6))
        if IncomeDrag.active then
            x = math.Clamp(gui.MouseX() - IncomeDrag.ox, 6, math.max(6, ScrW() - w - 6))
            y = math.Clamp(gui.MouseY() - IncomeDrag.oy, 6, math.max(6, ScrH() - h - 6))
            RP_HUD.Settings.incomePos = { x = x, y = y }
        end
        local diff = GetMoney() - (RP_HUD.Session.startMoney or 0)
        local elapsed = math.max(1, CurTime() - (RP_HUD.Session.startTime or CurTime()))
        local perMin = diff / (elapsed / 60)
        DrawCard(x, y, w, h, Color(t.bgMain.r, t.bgMain.g, t.bgMain.b, 228), t.border, 6)
        draw.RoundedBox(2, x + 4, y + 6, 3, h - 12, t.accent)
        draw.SimpleText("Сессия: " .. FormatDuration(elapsed), "DermaDefault", x + 13, y + 17, t.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText((diff >= 0 and "+" or "") .. FormatMoney(diff), "DermaDefaultBold", x + w - 10, y + 17, diff >= 0 and Color(34, 197, 94) or Color(239, 68, 68), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Доход/мин: " .. (perMin >= 0 and "+" or "") .. FormatMoney(perMin), "DermaDefault", x + 13, y + 43, t.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)

-- ==================== ГЛАВНОЕ ОКНО ====================
function RP_HUD.CloseAnimated(frame, force)
    if not IsValid(frame) or frame._closing then return end
    if not force then
        if IsValid(RP_HUD.SettingsFrame) and RP_HUD.SettingsFrame:IsVisible() then return end
        if IsValid(RP_HUD.HotkeyFrame) and RP_HUD.HotkeyFrame:IsVisible() then return end
    end
    RP_HUD.SaveData(true)
    RP_HUD.TypingLock = false
    RP_HUD.ReleaseAfterTyping = false
    RP_HUD.CapsHoldActive = false
    if not RP_HUD.Settings.enableAnim then frame:SetAlpha(255) frame:Hide() return end
    frame._closing = true
    local dur = math.Clamp((tonumber(RP_HUD.Settings.animDuration) or 180) / 1000, 0.05, 0.6)
    frame:AlphaTo(0, dur, 0, function(_, pnl)
        if IsValid(pnl) then pnl._closing = false pnl:SetAlpha(255) pnl:Hide() end
    end)
end

function RP_HUD.CreateInterface()
    if IsValid(RP_HUD.Frame) then
        local frame = RP_HUD.Frame
        frame._closing = false
        frame:Show()
        frame:SetAlpha(RP_HUD.Settings.enableAnim and 0 or 255)
        if RP_HUD.Settings.enableAnim then
            frame:AlphaTo(255, math.Clamp((tonumber(RP_HUD.Settings.animDuration) or 180) / 1000, 0.05, 0.6), 0)
        end
        frame:MakePopup()
        return
    end

    local W, H = 900, 720
    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H) frame:Center() frame:SetTitle("") frame:SetDraggable(true) frame:SetDeleteOnClose(false) frame:MakePopup()
    frame._openAnim = 0
    RP_HUD.Frame = frame

    frame.Paint = function(self, w, h)
        local t = GetTheme()
        local sp = RP_HUD.Settings.enableAnim and math.Clamp((RP_HUD.Settings.animSpeed or 14) * FrameTime(), 0, 1) or 1
        self._openAnim = Lerp(sp, self._openAnim, 1)

        if RP_HUD.Settings.rainbowMode then
            RP_HUD.RainbowHue = (RP_HUD.RainbowHue + FrameTime() * (tonumber(RP_HUD.Settings.rainbowSpeed) or 0.45)) % 1
            local col = HSVToColor(RP_HUD.RainbowHue * 360, 1, 1)
            RP_HUD.Settings.accentColor = Color(col.r, col.g, col.b)
            t.accent = RP_HUD.Settings.accentColor
        end
        local alpha = math.Clamp(tonumber(RP_HUD.Settings.transparency) or 245, 60, 255)
        DrawCard(0, 0, w, h, Color(t.bgMain.r, t.bgMain.g, t.bgMain.b, alpha), t.border, 8)
        if RP_HUD.Settings.pulseBorder then
            local pulse = 0.5 + 0.5 * math.sin(CurTime() * 2.8)
            surface.SetDrawColor(t.accent.r, t.accent.g, t.accent.b, math.floor(40 + pulse * 95))
            surface.DrawOutlinedRect(1, 1, w - 2, h - 2, 1)
        end
        draw.RoundedBoxEx(8, 0, 0, w, 34, t.bgCard, true, true, false, false)
        draw.RoundedBox(2, 12, 8, 4, 18, t.accent)
        draw.SimpleText("RP HUD SUITE (HOLD CAPSLOCK)", "DermaDefaultBold", 24, 17, t.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    frame.OnClose = function(self) RP_HUD.SaveData(true) RP_HUD.CapsHoldActive = false self:Hide() end

    local tabs = {
        { id = "binder", label = "Биндер" },
        { id = "laws", label = "Законы и PDF" },
        { id = "economy", label = "Доход и маники" },
        { id = "zones", label = "Зоны" },
        { id = "zonelogs", label = "Лог зон" },
        { id = "players", label = "Ч/Б список" }
    }
    local pages = {}
    local nav = vgui.Create("DPanel", frame) nav:SetPos(10, 42) nav:SetSize(W - 20, 32) nav.Paint = function() end
    local content = vgui.Create("DPanel", frame) content:SetPos(10, 82) content:SetSize(W - 20, H - 94) content.Paint = function() end

    local function SwitchTab(id)
        RP_HUD.Settings.lastTab = id
        RP_HUD.SaveData(true)
        for k, p in pairs(pages) do if IsValid(p) then p:SetVisible(k == id) end end
    end

    local tw = math.floor((W - 20 - (#tabs - 1) * 6) / #tabs)
    for i, tb in ipairs(tabs) do
        local b = vgui.Create("DButton", nav)
        b:SetPos((i - 1) * (tw + 6), 0) b:SetSize(tw, 32)
        StyleButton(b, { label = tb.label, isActive = function() return RP_HUD.Settings.lastTab == tb.id end })
        b.DoClick = function() SwitchTab(tb.id) end
    end

    -- 1. БИНДЕР
    local pBinder = vgui.Create("DPanel", content) pBinder:Dock(FILL) pBinder.Paint = function() end pages.binder = pBinder
    local folderBar = vgui.Create("DPanel", pBinder) folderBar:SetPos(0, 0) folderBar:SetSize(W - 124, 30) folderBar.Paint = function() end
    RP_HUD.FolderBar = folderBar

    local addFolderBtn = vgui.Create("DButton", pBinder) addFolderBtn:SetPos(W - 118, 0) addFolderBtn:SetSize(98, 30)
    StyleButton(addFolderBtn, { label = "+ Папка", primary = true })
    addFolderBtn.DoClick = function()
        Derma_StringRequest("Новая папка", "Название:", "", function(n)
            n = string.Trim(n or "")
            if n ~= "" and not RP_HUD.Folders[n] then
                RP_HUD.Folders[n] = {} RP_HUD.CurrentFolder = n RP_HUD.SaveData(false) RP_HUD.RebuildFolders(folderBar) RP_HUD.RefreshList()
            end
        end)
    end

    function RP_HUD.RebuildFolders(bar)
        if not IsValid(bar) then return end
        bar:Clear()
        local names = table.GetKeys(RP_HUD.Folders) table.sort(names)
        local x = 0
        for _, fn in ipairs(names) do
            local b = vgui.Create("DButton", bar) b:SetPos(x, 0) b:SetSize(116, 30)
            StyleButton(b, { label = fn, isActive = function() return RP_HUD.CurrentFolder == fn end })
            b.DoClick = function() RP_HUD.CurrentFolder = fn RP_HUD.EditingCommand = nil RP_HUD.RefreshList() end
            b.DoRightClick = function() RP_HUD.OpenTabMenu(fn) end
            x = x + 120
        end
    end

    RP_HUD.SearchEntry = vgui.Create("DTextEntry", pBinder) RP_HUD.SearchEntry:SetPos(0, 36) RP_HUD.SearchEntry:SetSize(W - 436, 26)
    StyleEntry(RP_HUD.SearchEntry, "Поиск по биндам...")
    RP_HUD.SearchEntry.OnChange = function(self) RP_HUD.SearchQuery = self:GetValue() or "" RP_HUD.RefreshList() end

    local stopBtn = vgui.Create("DButton", pBinder) stopBtn:SetPos(W - 430, 36) stopBtn:SetSize(108, 26)
    StyleButton(stopBtn, { label = "Стоп цепочки", muted = true }) stopBtn.DoClick = RP_HUD.StopChains

    local blurBtn = vgui.Create("DButton", pBinder) blurBtn:SetPos(W - 318, 36) blurBtn:SetSize(102, 26)
    StyleButton(blurBtn, { label = "Снять фокус" }) blurBtn.DoClick = ClearTypingFocus

    local importBtn = vgui.Create("DButton", pBinder) importBtn:SetPos(W - 212, 36) importBtn:SetSize(192, 26)
    StyleButton(importBtn, { label = "Импорт data.txt" }) importBtn.DoClick = RP_HUD.ImportLegacyDataTxt

    local list = vgui.Create("DListView", pBinder) list:SetPos(0, 68) list:SetSize(W - 20, 260)
    list:AddColumn("Команда"):SetWidth(520) list:AddColumn("Задержка"):SetWidth(120) list:AddColumn("Раз"):SetWidth(80)
    StyleListView(list) RP_HUD.CommandList = list

    local cp = vgui.Create("DPanel", pBinder) cp:SetPos(0, 336) cp:SetSize(W - 20, 300)
    cp.Paint = function(self, w, h) DrawCard(0, 0, w, h, GetTheme().bgCard, GetTheme().border, 6) end

    RP_HUD.NameEntry = vgui.Create("DTextEntry", cp) RP_HUD.NameEntry:SetPos(8, 8) RP_HUD.NameEntry:SetSize(W - 36, 24) StyleEntry(RP_HUD.NameEntry, "Название команды")
    RP_HUD.TextEntry = vgui.Create("DTextEntry", cp) RP_HUD.TextEntry:SetPos(8, 38) RP_HUD.TextEntry:SetSize(W - 36, 24) StyleEntry(RP_HUD.TextEntry, "Текст (| задержка; {target}, {name}, {hp}, {money})")
    RP_HUD.DelayEntry = vgui.Create("DTextEntry", cp) RP_HUD.DelayEntry:SetPos(8, 68) RP_HUD.DelayEntry:SetSize(W - 36, 24) StyleEntry(RP_HUD.DelayEntry, "Задержка (мс)") RP_HUD.DelayEntry:SetNumeric(true)

    local execBtn = vgui.Create("DButton", cp) execBtn:SetPos(8, 102) execBtn:SetSize(150, 30)
    StyleButton(execBtn, { label = "Выполнить", primary = true })
    execBtn.DoClick = function()
        local sel = list:GetSelected()[1] if not IsValid(sel) then return end
        RP_HUD.ExecuteCommand(RP_HUD.CurrentFolder or "Общее", sel._cmdName or sel:GetColumnText(1))
    end

    local saveBtn = vgui.Create("DButton", cp) saveBtn:SetPos(166, 102) saveBtn:SetSize(170, 30)
    StyleButton(saveBtn, { label = "Сохранить / Обновить" })
    saveBtn.DoClick = function()
        local name = string.Trim(RP_HUD.NameEntry:GetValue() or "")
        local text = RP_HUD.TextEntry:GetValue() or ""
        local delay = tonumber(RP_HUD.DelayEntry:GetValue()) or 0
        if name == "" or text == "" then return end
        local f = RP_HUD.CurrentFolder or "Общее"
        RP_HUD.Folders[f] = RP_HUD.Folders[f] or {}

        if RP_HUD.EditingCommand then
            local ef, en = RP_HUD.EditingCommand.folder, RP_HUD.EditingCommand.name
            local old = RP_HUD.Folders[ef] and RP_HUD.Folders[ef][en]
            if old and en ~= name then
                RP_HUD.Folders[ef][en] = nil
                local oldHk = RP_HUD.Hotkeys[HotkeyKey(ef, en)]
                if oldHk then
                    RP_HUD.Hotkeys[HotkeyKey(f, name)] = oldHk
                    RP_HUD.Hotkeys[HotkeyKey(ef, en)] = nil
                end
            end
            RP_HUD.Folders[f][name] = {
                text = text, delay = delay,
                uses = old and old.uses or 0,
                createdAt = old and old.createdAt or os.time(),
                seq = old and old.seq or 1,
                order = old and old.order or (table.Count(RP_HUD.Folders[f]) + 1),
                tryCheck = IsValid(RP_HUD.TryCheckBox) and RP_HUD.TryCheckBox:GetChecked() or false,
                trySuccessEnabled = IsValid(RP_HUD.TrySuccessCheckBox) and RP_HUD.TrySuccessCheckBox:GetChecked() or false,
                trySuccessText = IsValid(RP_HUD.TrySuccessEntry) and RP_HUD.TrySuccessEntry:GetValue() or "",
                tryFailureEnabled = IsValid(RP_HUD.TryFailureCheckBox) and RP_HUD.TryFailureCheckBox:GetChecked() or false,
                tryFailureText = IsValid(RP_HUD.TryFailureEntry) and RP_HUD.TryFailureEntry:GetValue() or "",
                tryTimeout = tonumber(IsValid(RP_HUD.TryTimeoutEntry) and RP_HUD.TryTimeoutEntry:GetValue() or "") or tonumber(RP_HUD.Settings.tryTimeoutSec) or 8
            }
            RP_HUD.EditingCommand = nil
        else
            RP_HUD.SeqCounter = RP_HUD.SeqCounter + 1
            RP_HUD.Folders[f][name] = {
                text = text, delay = delay, uses = 0, createdAt = os.time(), seq = RP_HUD.SeqCounter,
                order = table.Count(RP_HUD.Folders[f]) + 1,
                tryCheck = IsValid(RP_HUD.TryCheckBox) and RP_HUD.TryCheckBox:GetChecked() or false,
                trySuccessEnabled = IsValid(RP_HUD.TrySuccessCheckBox) and RP_HUD.TrySuccessCheckBox:GetChecked() or false,
                trySuccessText = IsValid(RP_HUD.TrySuccessEntry) and RP_HUD.TrySuccessEntry:GetValue() or "",
                tryFailureEnabled = IsValid(RP_HUD.TryFailureCheckBox) and RP_HUD.TryFailureCheckBox:GetChecked() or false,
                tryFailureText = IsValid(RP_HUD.TryFailureEntry) and RP_HUD.TryFailureEntry:GetValue() or "",
                tryTimeout = tonumber(IsValid(RP_HUD.TryTimeoutEntry) and RP_HUD.TryTimeoutEntry:GetValue() or "") or tonumber(RP_HUD.Settings.tryTimeoutSec) or 8
            }
        end
        RP_HUD.Draft = { name = "", text = "", delay = "" }
        RP_HUD.NameEntry:SetText("") RP_HUD.TextEntry:SetText("") RP_HUD.DelayEntry:SetText("")
        RP_HUD.SaveData(false) RP_HUD.RefreshList()
    end

    local editBtn = vgui.Create("DButton", cp) editBtn:SetPos(344, 102) editBtn:SetSize(140, 30)
    StyleButton(editBtn, { label = "Изменить" })
    editBtn.DoClick = function()
        local sel = list:GetSelected()[1] if not IsValid(sel) then return end
        local f = RP_HUD.CurrentFolder or "Общее"
        local n = sel._cmdName or sel:GetColumnText(1)
        local cmd = RP_HUD.Folders[f] and RP_HUD.Folders[f][n]
        if not cmd then return end
        RP_HUD.EditingCommand = { folder = f, name = n }
        RP_HUD.NameEntry:SetText(n)
        RP_HUD.TextEntry:SetText(cmd.text or "")
        RP_HUD.DelayEntry:SetText(tostring(cmd.delay or 0))
        RP_HUD.TryCheckBox:SetValue(cmd.tryCheck and 1 or 0)
        RP_HUD.TrySuccessCheckBox:SetValue(cmd.trySuccessEnabled and 1 or 0)
        RP_HUD.TrySuccessEntry:SetText(cmd.trySuccessText or "")
        RP_HUD.TryFailureCheckBox:SetValue(cmd.tryFailureEnabled and 1 or 0)
        RP_HUD.TryFailureEntry:SetText(cmd.tryFailureText or "")
        RP_HUD.TryTimeoutEntry:SetText(tostring(cmd.tryTimeout or RP_HUD.Settings.tryTimeoutSec or 8))
    end

    local delBtn = vgui.Create("DButton", cp) delBtn:SetPos(492, 102) delBtn:SetSize(140, 30)
    StyleButton(delBtn, { label = "Удалить", muted = true })
    delBtn.DoClick = function()
        local sel = list:GetSelected()[1] if not IsValid(sel) then return end
        local f = RP_HUD.CurrentFolder or "Общее"
        local n = sel._cmdName or sel:GetColumnText(1)
        if RP_HUD.Folders[f] then RP_HUD.Folders[f][n] = nil end
        RP_HUD.Hotkeys[HotkeyKey(f, n)] = nil
        RP_HUD.SaveData(false) RP_HUD.RefreshList()
    end

    local clrBtn = vgui.Create("DButton", cp) clrBtn:SetPos(640, 102) clrBtn:SetSize(232, 30)
    StyleButton(clrBtn, { label = "Очистить поля" })
    clrBtn.DoClick = function()
        RP_HUD.EditingCommand = nil
        RP_HUD.NameEntry:SetText("") RP_HUD.TextEntry:SetText("") RP_HUD.DelayEntry:SetText("")
        RP_HUD.TryCheckBox:SetValue(0)
        RP_HUD.TrySuccessCheckBox:SetValue(0)
        RP_HUD.TrySuccessEntry:SetText("")
        RP_HUD.TryFailureCheckBox:SetValue(0)
        RP_HUD.TryFailureEntry:SetText("")
        RP_HUD.TryTimeoutEntry:SetText(tostring(RP_HUD.Settings.tryTimeoutSec or 8))
    end

    local setBtn = vgui.Create("DButton", cp) setBtn:SetPos(8, 146) setBtn:SetSize(W - 36, 34)
    StyleButton(setBtn, { label = "Настройки (темы, RGB, анимации, 3D-ободок зон, TTL лога, звук)" })
    setBtn.DoClick = function() RP_HUD.CreateSettingsWindow() end

    RP_HUD.TryCheckBox = vgui.Create("DCheckBoxLabel", cp)
    RP_HUD.TryCheckBox:SetPos(8, 190)
    RP_HUD.TryCheckBox:SetText("Ждать результат /try перед продолжением цепочки")
    RP_HUD.TryCheckBox:SetTextColor(GetTheme().text)
    RP_HUD.TryCheckBox:SetValue(0)
    RP_HUD.TryCheckBox:SizeToContents()

    RP_HUD.TrySuccessCheckBox = vgui.Create("DCheckBoxLabel", cp)
    RP_HUD.TrySuccessCheckBox:SetPos(8, 216)
    RP_HUD.TrySuccessCheckBox:SetText("Отправлять текст при успехе:")
    RP_HUD.TrySuccessCheckBox:SetTextColor(GetTheme().text)
    RP_HUD.TrySuccessCheckBox:SetValue(0)
    RP_HUD.TrySuccessCheckBox:SizeToContents()
    RP_HUD.TrySuccessEntry = vgui.Create("DTextEntry", cp)
    RP_HUD.TrySuccessEntry:SetPos(250, 214)
    RP_HUD.TrySuccessEntry:SetSize(W - 280, 24)
    StyleEntry(RP_HUD.TrySuccessEntry, "Текст после успешного /try")

    RP_HUD.TryFailureCheckBox = vgui.Create("DCheckBoxLabel", cp)
    RP_HUD.TryFailureCheckBox:SetPos(8, 244)
    RP_HUD.TryFailureCheckBox:SetText("Отправлять текст при неудаче:")
    RP_HUD.TryFailureCheckBox:SetTextColor(GetTheme().text)
    RP_HUD.TryFailureCheckBox:SetValue(0)
    RP_HUD.TryFailureCheckBox:SizeToContents()
    RP_HUD.TryFailureEntry = vgui.Create("DTextEntry", cp)
    RP_HUD.TryFailureEntry:SetPos(250, 242)
    RP_HUD.TryFailureEntry:SetSize(W - 280, 24)
    StyleEntry(RP_HUD.TryFailureEntry, "Текст после неудачного /try")

    RP_HUD.TryTimeoutEntry = vgui.Create("DTextEntry", cp)
    RP_HUD.TryTimeoutEntry:SetPos(8, 270)
    RP_HUD.TryTimeoutEntry:SetSize(110, 22)
    RP_HUD.TryTimeoutEntry:SetNumeric(true)
    StyleEntry(RP_HUD.TryTimeoutEntry, "Таймаут, сек")
    RP_HUD.TryTimeoutEntry:SetText(tostring(RP_HUD.Settings.tryTimeoutSec or 8))

    -- 2. ЗАКОНЫ И PDF (шпаргалка с зумом)
    local pLaws = vgui.Create("DPanel", content) pLaws:Dock(FILL) pLaws.Paint = function() end pages.laws = pLaws
    local copyPathBtn = vgui.Create("DButton", pLaws) copyPathBtn:SetPos(0, 0) copyPathBtn:SetSize(310, 28)
    StyleButton(copyPathBtn, { label = "Копировать путь: garrysmod/data/rp_hud/rules.pdf", primary = true })
    copyPathBtn.DoClick = function() SetClipboardText("garrysmod/data/rp_hud/rules.pdf") chat.AddText(GetTheme().accent, "[PDF] ", color_white, "Путь скопирован.") end

    local reloadPdfBtn = vgui.Create("DButton", pLaws) reloadPdfBtn:SetPos(318, 0) reloadPdfBtn:SetSize(160, 28)
    StyleButton(reloadPdfBtn, { label = "Обновить PDF/TXT" })

    local zoomOutBtn = vgui.Create("DButton", pLaws) zoomOutBtn:SetPos(486, 0) zoomOutBtn:SetSize(44, 28)
    StyleButton(zoomOutBtn, { label = "-" })

    local zoomResetBtn = vgui.Create("DButton", pLaws) zoomResetBtn:SetPos(536, 0) zoomResetBtn:SetSize(74, 28)
    StyleButton(zoomResetBtn, { label = "100%" })

    local zoomInBtn = vgui.Create("DButton", pLaws) zoomInBtn:SetPos(616, 0) zoomInBtn:SetSize(44, 28)
    StyleButton(zoomInBtn, { label = "+" })

    local zoomLbl = vgui.Create("DLabel", pLaws)
    zoomLbl:SetPos(670, 0) zoomLbl:SetSize(210, 28)
    zoomLbl:SetTextColor(GetTheme().textMuted)

    local pdfSearch = vgui.Create("DTextEntry", pLaws) pdfSearch:SetPos(0, 36) pdfSearch:SetSize(W - 20, 26) StyleEntry(pdfSearch, "Поиск по законам и rules.pdf / rules.txt...")

    local pdfHolder = vgui.Create("DPanel", pLaws)
    pdfHolder:SetPos(0, 70) pdfHolder:SetSize(W - 20, H - 180)
    pdfHolder.Paint = function(self, w, h) DrawCard(0, 0, w, h, GetTheme().bgInput, GetTheme().border, 5) end

    local pdfRes
    local function BuildPdfRichText()
        if IsValid(pdfRes) then pdfRes:Remove() end
        pdfRes = vgui.Create("RichText", pdfHolder)
        pdfRes:Dock(FILL)
        pdfRes:DockMargin(8, 8, 8, 8)
        pdfRes.OnMouseWheeled = function(self, delta)
            if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                RP_HUD.SetRulesZoom((RP_HUD.Settings.rulesFontScale or 1.0) + (delta > 0 and 0.1 or -0.1))
                return true
            end
        end
        pdfRes.PerformLayout = function(self)
            self:SetFontInternal(GetRulesFont(RP_HUD.Settings.rulesFontScale or 1.0))
            self:SetFGColor(GetTheme().text)
        end
    end

    local function RefreshPdf()
        if not IsValid(pdfRes) then BuildPdfRichText() end
        local scale = math.Clamp(tonumber(RP_HUD.Settings.rulesFontScale) or 1.0, 0.75, 2.0)
        zoomLbl:SetText(string.format("Масштаб: %d%% (Ctrl+Колёсико)", math.floor(scale * 100 + 0.5)))
        pdfRes:SetText("")
        pdfRes:InsertColorChange(GetTheme().text.r, GetTheme().text.g, GetTheme().text.b, 255)
        local q = string.lower(string.Trim(pdfSearch:GetValue() or ""))
        for _, l in ipairs(RP_HUD.Laws) do
            local s = string.format("[%s] %s (%s) — %s", l.tag, l.title, l.punish, l.desc)
            if q == "" or string.find(string.lower(s), q, 1, true) then pdfRes:AppendText(s .. "\n") end
        end
        for _, l in ipairs(RP_HUD.PdfCacheLines) do
            if q == "" or string.find(string.lower(l), q, 1, true) then pdfRes:AppendText(l .. "\n") end
        end
    end

    function RP_HUD.SetRulesZoom(newScale)
        RP_HUD.Settings.rulesFontScale = math.Clamp(math.floor(newScale * 10 + 0.5) / 10, 0.75, 2.0)
        RP_HUD.SaveData(false)
        BuildPdfRichText()
        RefreshPdf()
    end

    zoomOutBtn.DoClick = function() RP_HUD.SetRulesZoom((RP_HUD.Settings.rulesFontScale or 1.0) - 0.1) end
    zoomResetBtn.DoClick = function() RP_HUD.SetRulesZoom(1.0) end
    zoomInBtn.DoClick = function() RP_HUD.SetRulesZoom((RP_HUD.Settings.rulesFontScale or 1.0) + 0.1) end

    pdfSearch.OnChange = RefreshPdf
    reloadPdfBtn.DoClick = function() RP_HUD.ReloadRulesFile() RefreshPdf() end
    RP_HUD.ReloadRulesFile()
    BuildPdfRichText()
    RefreshPdf()

    -- 3. ДОХОД И МАНИКИ
    local pEcon = vgui.Create("DPanel", content) pEcon:Dock(FILL)
    pEcon.Paint = function(self, w, h)
        local t = GetTheme()
        DrawCard(0, 0, w, 130, t.bgCard, t.border, 6)
        local diff = GetMoney() - (RP_HUD.Session.startMoney or 0)
        local elapsed = math.max(1, CurTime() - (RP_HUD.Session.startTime or CurTime()))
        draw.SimpleText("Сессия: " .. FormatDuration(elapsed) .. "  |  Профит: " .. (diff >= 0 and "+" or "") .. FormatMoney(diff) .. "  |  Среднее: " .. FormatMoney(diff / (elapsed / 60)) .. "/мин", "DermaDefaultBold", 14, 22, t.text)
        local tick = math.max(1, tonumber(RP_HUD.Settings.printerTickMoney) or 500)
        local iv = math.max(1, tonumber(RP_HUD.Settings.printerIntervalSec) or 60)
        local target = math.max(tick, tonumber(RP_HUD.Settings.printerTargetMoney) or 10000)
        local ticks = math.ceil(target / tick)
        local sec = ticks * iv
        draw.SimpleText(string.format("Цель %s при %s / %d сек: ~%d тиков, время %s (%.1f мин)", FormatMoney(target), FormatMoney(tick), iv, ticks, FormatDuration(sec), sec / 60), "DermaDefault", 14, 56, t.accent)
        draw.SimpleText(string.format("Прогноз в час: ~%s/ч", FormatMoney((target / math.max(1, sec)) * 3600)), "DermaDefault", 14, 84, t.textMuted)
    end
    pages.economy = pEcon

    local eTick = vgui.Create("DTextEntry", pEcon) eTick:SetPos(14, 150) eTick:SetSize(220, 28) eTick:SetNumeric(true)
    StyleEntry(eTick, "Доход за тик ($)") eTick:SetText(tostring(RP_HUD.Settings.printerTickMoney or 500))
    local eIv = vgui.Create("DTextEntry", pEcon) eIv:SetPos(244, 150) eIv:SetSize(220, 28) eIv:SetNumeric(true)
    StyleEntry(eIv, "Интервал (сек)") eIv:SetText(tostring(RP_HUD.Settings.printerIntervalSec or 60))
    local eTarget = vgui.Create("DTextEntry", pEcon) eTarget:SetPos(474, 150) eTarget:SetSize(220, 28) eTarget:SetNumeric(true)
    StyleEntry(eTarget, "Нужная сумма ($)") eTarget:SetText(tostring(RP_HUD.Settings.printerTargetMoney or 10000))

    local calcBtn = vgui.Create("DButton", pEcon) calcBtn:SetPos(14, 190) calcBtn:SetSize(220, 32)
    StyleButton(calcBtn, { label = "Пересчитать", primary = true })
    calcBtn.DoClick = function()
        RP_HUD.Settings.printerTickMoney = tonumber(eTick:GetValue()) or 500
        RP_HUD.Settings.printerIntervalSec = tonumber(eIv:GetValue()) or 60
        RP_HUD.Settings.printerTargetMoney = tonumber(eTarget:GetValue()) or 10000
        RP_HUD.SaveData(false)
    end
    local resetSessBtn = vgui.Create("DButton", pEcon) resetSessBtn:SetPos(244, 190) resetSessBtn:SetSize(220, 32)
    StyleButton(resetSessBtn, { label = "Сбросить сессию" })
    resetSessBtn.DoClick = function()
        RP_HUD.Session.started = true
        RP_HUD.Session.startTime = CurTime()
        RP_HUD.Session.startMoney = GetMoney()
    end

    -- 4. ЗОНЫ
    local pZones = vgui.Create("DPanel", content) pZones:Dock(FILL) pZones.Paint = function() end pages.zones = pZones
    local zList = vgui.Create("DListView", pZones) zList:SetPos(0, 0) zList:SetSize(W - 20, 370)
    zList:AddColumn("Зона"):SetWidth(260) zList:AddColumn("Радиус"):SetWidth(110) zList:AddColumn("Статус"):SetWidth(110) zList:AddColumn("Координаты")
    StyleListView(zList)
    local function RefreshZones()
        zList:Clear()
        for i, z in ipairs(RP_HUD.Zones) do
            local line = zList:AddLine(z.name, z.radius, z.enabled ~= false and "Активна" or "Выкл", string.format("%.0f, %.0f, %.0f", z.pos.x, z.pos.y, z.pos.z))
            line._idx = i StyleLine(line)
        end
    end
    RefreshZones()
    local zName = vgui.Create("DTextEntry", pZones) zName:SetPos(0, 382) zName:SetSize(270, 28) StyleEntry(zName, "Название зоны")
    local zRad = vgui.Create("DTextEntry", pZones) zRad:SetPos(278, 382) zRad:SetSize(110, 28) zRad:SetNumeric(true) StyleEntry(zRad, "Радиус") zRad:SetText("350")
    local addZoneBtn = vgui.Create("DButton", pZones) addZoneBtn:SetPos(396, 382) addZoneBtn:SetSize(150, 28)
    StyleButton(addZoneBtn, { label = "+ Зона здесь", primary = true })
    addZoneBtn.DoClick = function()
        local p = LocalPlayer():GetPos()
        table.insert(RP_HUD.Zones, { name = string.Trim(zName:GetValue()) ~= "" and zName:GetValue() or ("Зона " .. (#RP_HUD.Zones + 1)), radius = tonumber(zRad:GetValue()) or 350, enabled = true, pos = { x = p.x, y = p.y, z = p.z } })
        RP_HUD.SaveData(false) RefreshZones()
    end
    local togZoneBtn = vgui.Create("DButton", pZones) togZoneBtn:SetPos(554, 382) togZoneBtn:SetSize(120, 28)
    StyleButton(togZoneBtn, { label = "Вкл/Выкл" })
    togZoneBtn.DoClick = function()
        local sel = zList:GetSelected()[1] if not IsValid(sel) or not sel._idx then return end
        local z = RP_HUD.Zones[sel._idx] if z then z.enabled = (z.enabled == false) RP_HUD.SaveData(false) RefreshZones() end
    end
    local delZoneBtn = vgui.Create("DButton", pZones) delZoneBtn:SetPos(682, 382) delZoneBtn:SetSize(198, 28)
    StyleButton(delZoneBtn, { label = "Удалить зону", muted = true })
    delZoneBtn.DoClick = function()
        local sel = zList:GetSelected()[1] if not IsValid(sel) or not sel._idx then return end
        table.remove(RP_HUD.Zones, sel._idx) RP_HUD.SaveData(false) RefreshZones()
    end

    -- 5. ЛОГ ЗОН
    local pLogs = vgui.Create("DPanel", content) pLogs:Dock(FILL) pLogs.Paint = function() end pages.zonelogs = pLogs
    local logList = vgui.Create("DListView", pLogs) logList:SetPos(0, 0) logList:SetSize(W - 20, 395)
    logList:AddColumn("Время"):SetWidth(95) logList:AddColumn("Зона"):SetWidth(180) logList:AddColumn("Игрок"):SetWidth(190) logList:AddColumn("Профессия"):SetWidth(200) logList:AddColumn("Лицензия")
    StyleListView(logList) RP_HUD.ZoneLogList = logList
    function RP_HUD.RefreshZoneLogList()
        if not IsValid(RP_HUD.ZoneLogList) then return end
        RP_HUD.ZoneLogList:Clear()
        for _, e in ipairs(RP_HUD.ZoneLogs or {}) do
            local line = RP_HUD.ZoneLogList:AddLine(os.date("%H:%M:%S", e.ts or os.time()), e.zone or "?", e.nick or "?", e.job or "?", e.lic or "")
            StyleLine(line)
        end
    end
    RP_HUD.RefreshZoneLogList()
    local clearLogsBtn = vgui.Create("DButton", pLogs) clearLogsBtn:SetPos(0, 408) clearLogsBtn:SetSize(200, 30)
    StyleButton(clearLogsBtn, { label = "Очистить лог", muted = true })
    clearLogsBtn.DoClick = function() RP_HUD.ZoneLogs = {} RP_HUD.SaveData(false) RP_HUD.RefreshZoneLogList() end

    -- 6. Ч/Б СПИСОК
    local pPl = vgui.Create("DPanel", content) pPl:Dock(FILL) pPl.Paint = function() end pages.players = pPl
    local plList = vgui.Create("DListView", pPl) plList:SetPos(0, 0) plList:SetSize(W - 20, 335)
    plList:AddColumn("Статус"):SetWidth(110) plList:AddColumn("Ник"):SetWidth(180) plList:AddColumn("SteamID"):SetWidth(175) plList:AddColumn("Подпись")
    StyleListView(plList) RP_HUD.PlayersList = plList

    local sidE = vgui.Create("DTextEntry", pPl) sidE:SetPos(0, 348) sidE:SetSize(165, 28) StyleEntry(sidE, "SteamID")
    local nickE = vgui.Create("DTextEntry", pPl) nickE:SetPos(173, 348) nickE:SetSize(165, 28) StyleEntry(nickE, "Ник")
    local noteE = vgui.Create("DTextEntry", pPl) noteE:SetPos(346, 348) noteE:SetSize(320, 28) StyleEntry(noteE, "Подпись (хороший / кидала / коп)")
    local stCombo = vgui.Create("DComboBox", pPl) stCombo:SetPos(674, 348) stCombo:SetSize(206, 28)
    stCombo:AddChoice("Чёрный", "black") stCombo:AddChoice("Белый", "white") stCombo:AddChoice("Подпись", "note") stCombo:ChooseOptionID(2)

    function RP_HUD.RefreshPlayersList()
        if not IsValid(RP_HUD.PlayersList) then return end
        RP_HUD.PlayersList:Clear()
        for sid, info in pairs(RP_HUD.Players) do
            local st = info.status == "black" and "Чёрный" or (info.status == "white" and "Белый" or "Подпись")
            local tint = info.status == "black" and Color(248, 113, 113) or (info.status == "white" and Color(74, 222, 128) or Color(250, 204, 21))
            local line = RP_HUD.PlayersList:AddLine(st, info.nick, sid, info.note or "")
            line._sid = sid StyleLine(line, tint)
            line.OnSelect = function()
                sidE:SetText(sid) nickE:SetText(info.nick or "") noteE:SetText(info.note or "") stCombo:SetValue(st)
            end
            line.DoRightClick = function()
                local m = OpenTrackedMenu()
                m:AddOption("Сделать ЧЁРНЫМ", function() info.status = "black" RP_HUD.SaveData(false) RP_HUD.RefreshPlayersList() end)
                m:AddOption("Сделать БЕЛЫМ", function() info.status = "white" RP_HUD.SaveData(false) RP_HUD.RefreshPlayersList() end)
                m:AddOption("Изменить подпись...", function()
                    Derma_StringRequest("Подпись", "Новая подпись для " .. (info.nick or sid) .. ":", info.note or "", function(v)
                        info.note = v RP_HUD.SaveData(false) RP_HUD.RefreshPlayersList()
                    end)
                end)
                m:AddOption("Удалить", function() RP_HUD.Players[sid] = nil RP_HUD.SaveData(false) RP_HUD.RefreshPlayersList() end)
                m:Open()
            end
        end
    end
    RP_HUD.RefreshPlayersList()

    local grabBtn = vgui.Create("DButton", pPl) grabBtn:SetPos(0, 386) grabBtn:SetSize(185, 30) StyleButton(grabBtn, { label = "Взять по прицелу" })
    grabBtn.DoClick = function()
        local ent = LocalPlayer():GetEyeTrace().Entity
        if IsValid(ent) and ent:IsPlayer() then sidE:SetText(ent:SteamID()) nickE:SetText(ent:Nick()) end
    end
    local savePlBtn = vgui.Create("DButton", pPl) savePlBtn:SetPos(193, 386) savePlBtn:SetSize(210, 30) StyleButton(savePlBtn, { label = "Сохранить подпись", primary = true })
    savePlBtn.DoClick = function()
        local sid = string.Trim(sidE:GetValue() or "") if sid == "" then return end
        local _, st = stCombo:GetSelected()
        local ex = RP_HUD.Players[sid]
        RP_HUD.Players[sid] = { nick = string.Trim(nickE:GetValue() or (ex and ex.nick) or "Игрок"), status = st or (ex and ex.status) or "note", note = string.Trim(noteE:GetValue() or "") }
        RP_HUD.SaveData(false) RP_HUD.RefreshPlayersList()
    end

    RP_HUD.CurrentFolder = RP_HUD.CurrentFolder or next(RP_HUD.Folders) or "Общее"
    RP_HUD.RebuildFolders(folderBar)
    RP_HUD.RefreshList()
    SwitchTab(RP_HUD.Settings.lastTab or "binder")
end

function RP_HUD.RefreshList()
    if not IsValid(RP_HUD.CommandList) then return end
    local list = RP_HUD.CommandList list:Clear()
    local f = RP_HUD.CurrentFolder or "Общее"
    for _, item in ipairs(RP_HUD.GetOrderedCommands(f)) do
        local name, cmd = item.name, item.cmd
        local hk = RP_HUD.Hotkeys[HotkeyKey(f, name)]
        local display = (hk and hk > 0) and string.format("[%s] %s", FormatKeyName(hk), name) or name
        local line = list:AddLine(display, cmd.delay or 0, cmd.uses or 0)
        line._cmdName = name
        StyleLine(line)
        line.DoDoubleClick = function() RP_HUD.ExecuteCommand(f, name) end
        line.DoRightClick = function() RP_HUD.OpenRowMenu(f, name) end

        local oldMousePressed = line.OnMousePressed
        line.OnMousePressed = function(self, code)
            if code == MOUSE_LEFT then
                self._pressPos = { gui.MouseX(), gui.MouseY() }
                self._dragging = false
                RP_HUD.DragBindName = name
                RP_HUD.DragTargetName = nil
            end
            if oldMousePressed then oldMousePressed(self, code) end
        end
        line.Think = function(self)
            if not self._pressPos or not input.IsMouseDown(MOUSE_LEFT) then return end
            local mx, my = gui.MouseX(), gui.MouseY()
            local dx, dy = mx - self._pressPos[1], my - self._pressPos[2]
            if not self._dragging and (dx * dx + dy * dy) > 36 then self._dragging = true end
            if not self._dragging then return end
            local targetName, insertAfter
            for _, candidate in ipairs(list:GetLines()) do
                if candidate ~= self and IsValid(candidate) then
                    local _, sy = candidate:LocalToScreen(0, 0)
                    if my >= sy and my <= sy + candidate:GetTall() then
                        targetName = candidate._cmdName
                        insertAfter = my > sy + candidate:GetTall() / 2
                        break
                    end
                end
            end
            RP_HUD.DragTargetName = targetName
            RP_HUD.DragInsertAfter = insertAfter or false
            for _, candidate in ipairs(list:GetLines()) do
                candidate._insertIndicator = nil
                if targetName and candidate._cmdName == targetName then
                    candidate._insertIndicator = insertAfter and "after" or "before"
                end
            end
        end
        local originalPaint = line.Paint
        line.Paint = function(self, w, h)
            if originalPaint then originalPaint(self, w, h) end
            if self._insertIndicator then
                surface.SetDrawColor(GetTheme().accent)
                surface.DrawRect(2, self._insertIndicator == "after" and h - 2 or 0, w - 4, 2)
            end
        end
    end
end

hook.Add("GUIMouseReleased", "RP_HUD_BinderDragDrop", function(mouseCode)
    if mouseCode ~= MOUSE_LEFT then return end
    local sourceName, targetName, after = RP_HUD.DragBindName, RP_HUD.DragTargetName, RP_HUD.DragInsertAfter
    local wasDragging = false
    if IsValid(RP_HUD.CommandList) then
        for _, line in ipairs(RP_HUD.CommandList:GetLines()) do
            if line._dragging then wasDragging = true end
            line._pressPos = nil
            line._dragging = false
            line._dropTarget = nil
            line._insertIndicator = nil
        end
    end
    if wasDragging and sourceName and targetName then RP_HUD.PlaceBindAt(RP_HUD.CurrentFolder, sourceName, targetName, after) end
    RP_HUD.DragBindName, RP_HUD.DragTargetName, RP_HUD.DragInsertAfter = nil, nil, false
end)

function RP_HUD.CreateSettingsWindow()
    if IsValid(RP_HUD.SettingsFrame) then RP_HUD.SettingsFrame:Remove() end
    local f = vgui.Create("DFrame") f:SetSize(440, 650) f:Center() f:SetTitle("Настройки RP HUD Suite") f:MakePopup()
    RP_HUD.SettingsFrame = f
    f.Paint = function(self, w, h) DrawCard(0, 0, w, h, GetTheme().bgMain, GetTheme().border, 8) end

    local y = 40
    local function AddToggle(lbl, key)
        local cb = vgui.Create("DCheckBoxLabel", f) cb:SetPos(16, y) cb:SetText(lbl) cb:SetTextColor(GetTheme().text)
        cb:SetValue(RP_HUD.Settings[key] and true or false) cb:SizeToContents()
        cb.OnChange = function(_, v) RP_HUD.Settings[key] = v RP_HUD.SaveData(false) end
        y = y + 25
    end
    AddToggle("Анимации интерфейса", "enableAnim")
    AddToggle("Подсветка при наведении", "rowGlowAnim")
    AddToggle("Пульсация рамки", "pulseBorder")
    AddToggle("RGB-акцент", "rainbowMode")
    AddToggle("Плашка мини-профита", "showIncomeHud")
    AddToggle("Метка Ч/Б под прицелом", "showTargetTag")
    AddToggle("3D-ободок зон в мире", "showZoneRings")
    AddToggle("Звук при входе в зону", "zoneSound")

    local themeCombo = vgui.Create("DComboBox", f) themeCombo:SetPos(16, y) themeCombo:SetSize(408, 26)
    for k in pairs(RP_HUD.Themes) do themeCombo:AddChoice(k) end
    themeCombo:SetValue(RP_HUD.Settings.theme or "Emerald")
    themeCombo.OnSelect = function(_, _, val)
        RP_HUD.Settings.theme = val
        local th = RP_HUD.Themes[val]
        if th then RP_HUD.Settings.accentColor = Color(th.accent.r, th.accent.g, th.accent.b) end
        RP_HUD.SaveData(false)
    end
    y = y + 34

    local ttlBtn = vgui.Create("DButton", f) ttlBtn:SetPos(16, y) ttlBtn:SetSize(408, 28)
    local function RefreshTtlLabel()
        StyleButton(ttlBtn, { label = "Автоочистка лога зон: " .. (RP_HUD.Settings.zoneLogTTLMin or 30) .. " мин (клик: 30/60)" })
    end
    RefreshTtlLabel()
    ttlBtn.DoClick = function()
        RP_HUD.Settings.zoneLogTTLMin = (RP_HUD.Settings.zoneLogTTLMin == 60) and 30 or 60
        RefreshTtlLabel() RP_HUD.CleanupZoneLogs() RP_HUD.SaveData(false)
    end
    y = y + 36

    local sl = vgui.Create("DNumSlider", f) sl:SetPos(16, y) sl:SetSize(408, 28) sl:SetText("Прозрачность")
    sl:SetMin(60) sl:SetMax(255) sl:SetDecimals(0) sl:SetValue(RP_HUD.Settings.transparency or 245)
    sl.OnValueChanged = function(_, v) RP_HUD.Settings.transparency = math.Round(v) RP_HUD.SaveData(false) end
    y = y + 36

    local zoomSl = vgui.Create("DNumSlider", f) zoomSl:SetPos(16, y) zoomSl:SetSize(408, 28) zoomSl:SetText("Масштаб шпаргалки")
    zoomSl:SetMin(0.75) zoomSl:SetMax(2.0) zoomSl:SetDecimals(2) zoomSl:SetValue(RP_HUD.Settings.rulesFontScale or 1.0)
    zoomSl.OnValueChanged = function(_, v)
        if RP_HUD.SetRulesZoom then RP_HUD.SetRulesZoom(v) else RP_HUD.Settings.rulesFontScale = v RP_HUD.SaveData(false) end
    end
    y = y + 36

    local resetPos = vgui.Create("DButton", f) resetPos:SetPos(16, y) resetPos:SetSize(408, 28)
    StyleButton(resetPos, { label = "Сбросить позицию плашки профита" })
    resetPos.DoClick = function() RP_HUD.Settings.incomePos = { x = -236, y = 24 } RP_HUD.SaveData(false) end
    y = y + 38

    local successMarkers = vgui.Create("DTextEntry", f)
    successMarkers:SetPos(16, y)
    successMarkers:SetSize(408, 26)
    StyleEntry(successMarkers, "Маркеры успеха /try через ;")
    successMarkers:SetText(RP_HUD.Settings.trySuccessMarkers or "успешно;удачно;success")
    successMarkers.OnEnter = function(self)
        RP_HUD.Settings.trySuccessMarkers = self:GetValue()
        RP_HUD.SaveData(false)
    end
    successMarkers.OnLoseFocus = function(self)
        RP_HUD.Settings.trySuccessMarkers = self:GetValue()
        RP_HUD.SaveData(false)
    end
    y = y + 34

    local failureMarkers = vgui.Create("DTextEntry", f)
    failureMarkers:SetPos(16, y)
    failureMarkers:SetSize(408, 26)
    StyleEntry(failureMarkers, "Маркеры неудачи /try через ;")
    failureMarkers:SetText(RP_HUD.Settings.tryFailureMarkers or "неудачно;провал;failure")
    failureMarkers.OnEnter = function(self)
        RP_HUD.Settings.tryFailureMarkers = self:GetValue()
        RP_HUD.SaveData(false)
    end
    failureMarkers.OnLoseFocus = function(self)
        RP_HUD.Settings.tryFailureMarkers = self:GetValue()
        RP_HUD.SaveData(false)
    end
end

-- ==================== ВВОД / СКМ / ХОТКЕИ / CAPSLOCK (HOLD) ====================
hook.Add("GUIMousePressed", "RP_HUD_DragIncome", function(mc)
    if mc ~= MOUSE_LEFT or RP_HUD.Settings.showIncomeHud == false then return end
    local pos = RP_HUD.Settings.incomePos or { x = -236, y = 24 }
    local x = (pos.x or -236) < 0 and (ScrW() + pos.x) or pos.x
    local y = pos.y or 24
    local mx, my = gui.MouseX(), gui.MouseY()
    if mx >= x and mx <= x + 228 and my >= y and my <= y + 62 then
        IncomeDrag.active, IncomeDrag.ox, IncomeDrag.oy = true, mx - x, my - y
    end
end)

hook.Add("GUIMouseReleased", "RP_HUD_DropIncome", function(mc)
    if mc == MOUSE_LEFT and IncomeDrag.active then IncomeDrag.active = false RP_HUD.SaveData(false) end
end)


hook.Add("Think", "RP_HUD_InputLoop", function()
    local capsDown = input.IsKeyDown(KEY_CAPSLOCK)
    local typing = (chat and chat.IsTyping and chat.IsTyping()) or IsTextInputFocused()
    local gameUI = gui.IsGameUIVisible()

    local settingsOpen = IsValid(RP_HUD.SettingsFrame) and RP_HUD.SettingsFrame:IsVisible()
    local hotkeyOpen = IsValid(RP_HUD.HotkeyFrame) and RP_HUD.HotkeyFrame:IsVisible()
    local popupOpen = IsValid(RP_HUD.ActiveContextMenu) and RP_HUD.ActiveContextMenu:IsVisible()

    -- Отслеживание тройного нажатия средней кнопки мыши
    if not gameUI then
        local mDown = input.IsMouseDown(MOUSE_MIDDLE)

        if mDown and not RP_HUD.MiddleWasDown then
            local now = CurTime()

            table.insert(RP_HUD.MiddleClicks, now)

            local fresh = {}

            for _, t0 in ipairs(RP_HUD.MiddleClicks) do
                if now - t0 <= 0.75 then
                    table.insert(fresh, t0)
                end
            end

            RP_HUD.MiddleClicks = fresh

            if #RP_HUD.MiddleClicks >= 3 then
                RP_HUD.MiddleClicks = {}
                RP_HUD.ToggleBlacklistByAim()
            end
        end

        RP_HUD.MiddleWasDown = mDown
    else
        RP_HUD.MiddleWasDown = false
    end

    -- Обработка пользовательских хоткеев F1-F9 и остальных назначенных клавиш
    if not gameUI and not typing and not hotkeyOpen then
        for key, code in pairs(RP_HUD.Hotkeys or {}) do
            if code and code > 0 then
                local keyDown = input.IsKeyDown(code)

                if keyDown and not RP_HUD.HotkeyWasDown[key] then
                    local sep = string.find(key, "::", 1, true)

                    if sep then
                        local folder = string.sub(key, 1, sep - 1)
                        local name = string.sub(key, sep + 2)

                        RP_HUD.ExecuteCommand(folder, name)
                    end
                end

                RP_HUD.HotkeyWasDown[key] = keyDown
            end
        end
    else
        for key, code in pairs(RP_HUD.Hotkeys or {}) do
            if code and code > 0 then
                RP_HUD.HotkeyWasDown[key] = input.IsKeyDown(code)
            end
        end
    end

    -- Не реагируем на CAPSLOCK во время ввода текста
    if typing then
        RP_HUD.TypingLock = true
        RP_HUD.CapsWasDown = capsDown

        if capsDown then
            RP_HUD.ReleaseAfterTyping = true
        end

        return
    end

    -- Автоматически снимаем блокировку после потери фокуса полем ввода
    if RP_HUD.TypingLock then
        RP_HUD.TypingLock = false
        RP_HUD.ReleaseAfterTyping = true
        RP_HUD.CapsWasDown = capsDown
    end

    -- Не открываем HUD поверх главного меню, настроек или окна хоткея
    if gameUI or settingsOpen or hotkeyOpen then
        RP_HUD.CapsWasDown = capsDown

        if capsDown then
            RP_HUD.ReleaseAfterTyping = true
        end

        return
    end

    -- После ввода текста или блокирующего окна нужно отпустить CAPSLOCK
    if RP_HUD.ReleaseAfterTyping then
        RP_HUD.CapsWasDown = capsDown

        if not capsDown then
            RP_HUD.ReleaseAfterTyping = false
            RP_HUD.CapsWasDown = false
        end

        return
    end

    -- Открытие и удержание HUD
    if capsDown then
        RP_HUD.CapsWasDown = true

        if not IsValid(RP_HUD.Frame) or not RP_HUD.Frame:IsVisible() then
            RP_HUD.CapsHoldActive = true
            RP_HUD.CreateInterface()
        end
    else
        -- Закрытие HUD при отпускании CAPSLOCK
        if RP_HUD.CapsWasDown then
            RP_HUD.CapsWasDown = false

            if RP_HUD.CapsHoldActive and IsValid(RP_HUD.Frame) and RP_HUD.Frame:IsVisible() then
                if popupOpen then
                    RP_HUD.CloseAfterContextMenu = true
                else
                    RP_HUD.CloseAnimated(RP_HUD.Frame)
                end
            end
        end
    end

    -- Если CAPSLOCK отпущен при открытом контекстном меню,
    -- закрываем HUD после закрытия контекстного меню
    if RP_HUD.CloseAfterContextMenu and not popupOpen then
        RP_HUD.CloseAfterContextMenu = false

        if IsValid(RP_HUD.Frame) and RP_HUD.Frame:IsVisible() then
            RP_HUD.CloseAnimated(RP_HUD.Frame)
        end
    end
end)

