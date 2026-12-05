-- ============================================================
--  杀戮光环 V3  ·  带UI完整版 v10
--  ★ 本轮修复清单
--    1. 缩放小方块一直在左上角：旧版把它挂进「libScreen 第一个 Frame」，
--       那常常是个 0 尺寸容器 -> 锚点(1,-26,1,-26) 退到左上角。
--       v10 改成独立 ScreenGui + 每 0.08s 用主窗口 AbsolutePosition/AbsoluteSize
--       实时算右下角坐标；缩放后 AbsoluteSize 变了，手柄与触发范围跟着变。
--    2. 大厅注入卡：全部初始化拆成 6 段、每段间隔 0.5s ≈ 3 秒渐进加载，
--       带「加载中 N/6」浮层；getsenv 扫 PlayerScripts 分块 task.wait 让帧。
--    3. 改武器速度关不掉：旧版 LastFireTime=0 循环与 boostGun 无条件跑，
--       且改过的 EquippedConfig 从不还原。v10 首次接管先快照原值，
--       关闭时 restoreGun() 逐字段写回；归零循环只在 speedOn 时运行。
--    4. 自动装备改成「自动装备伤害最高的武器」：不再把所有 Tool 挂角色，
--       每 1 秒比对工具 Configuration/Attributes/数值对象里的 Damage，
--       只 EquipTool 最高那把；可填名字强制指定。
--    5. 日志全静默：删除杀戮光环 5 秒统计报告，全文 print/warn 调用 0 处，
--       诊断信息转内存表 + 界面通知；状态栏仍照常刷新（是 UI 不是日志）。
--    6. 自动注入默认网址 = 你给的 GitHub raw 链接（IY 6.5 同款固定 URL）。
--  ★ 保留：v8 真链路核心（1发真实朝向 GunFire + 分帧 GunHit）、蓝色 Linoria
--    原版 UI 格式、范围/同僵尸冷却/光环间隔与武器射速两个独立值、全中文文案
--    前置 TXT 表、零空行、隐藏键默认只右ALT可录制、颜色独立存盘、
--    隐藏主UI时隐藏手柄与系统光标、手机按钮固定46x46永不隐藏。
-- ============================================================
-- ---------- 头部：全部中文文案前置 ----------
local TXT = {
    LIB_FAIL = '× 界面库拉取失败：',
    LIB_OK = '界面库已载入（保留默认蓝色主题）',
    WIN_OK = '窗口已建立（格式未改：两个栏位 / 三个分组 / 蓝色）',
    TAB_MAIN = '光环',
    TAB_SET = '设置',
    GBOX_AURA = '杀戮光环',
    GBOX_SET = '参数设置',
    GBOX_UI = '界面',
    SW_AURA = '杀戮光环总开关',
    SW_AURA_TIP = '关掉只保留界面，不攻击',
    RANGE = '范围(0=全图，上限1000)',
    RANGE_TIP = '0 = 全图(v8完美行为)；填数字只打该半径内',
    AURA_IV = '光环间隔(秒)',
    AURA_IV_TIP = '★ 独立值1：只控制杀戮光环批次发包频率',
    ZCD = '同僵尸冷却(秒)',
    ZCD_TIP = '同一只僵尸两次攻击的最小间隔，0 = 不限制',
    HPF = '每帧命中上限',
    HPF_TIP = '分帧发送，防止物理复制包被挤出导致角色定住；别超 8',
    SW_SPEED = '改武器攻击速度',
    SW_SPEED_TIP = '开=写 EquippedConfig 并归零 LastFireTime；关=把武器数值调回原样',
    SPEED_MOD = '武器数值：已改写',
    SPEED_REST = '武器数值：已还原',
    WFR = '武器射速(FireRate)',
    WFR_TIP = '★ 独立值2：只写 EquippedConfig.FireRate，与光环间隔互不影响',
    SW_EQUIP = '自动装备伤害最高武器',
    SW_EQUIP_TIP = '每 1 秒比对所有武器的伤害值，只装备最高的那一把',
    BEST_OVERRIDE = '指定武器名(留空自动)',
    BEST_OVERRIDE_TIP = '填了就强制装备这把，不再按伤害比较',
    BEST_NOW = '当前最高伤害：',
    SW_KEEP = '自动注入(换服/传送后重跑)',
    SW_KEEP_TIP = 'Infinite Yield 6.5 同款：OnTeleport 排一行固定网址 loadstring',
    URL = '固定脚本网址',
    URL_TIP = '默认你的 GitHub raw 链接；换服后由执行器重新 HttpGet 最新版',
    KEEP_STATE = '状态：',
    KEEP_REQUEUE = '立即重新排队',
    KEEP_INFO1 = '原理：OnTeleport 时排一行 loadstring(HttpGet)',
    KEEP_INFO2 = '与 Infinite Yield 6.5 源码 6577-6583 行完全一致',
    KEEP_INFO3 = '不写 autoexec 文件，IY 全文 autoexec 命中 0 次',
    KEEP_INFO4 = '请先把本文件上传到你 Git 仓库的 jssc.lua 路径',
    KEEP_INFO5 = '边界：关掉客户端/执行器进程重开，脚本层无解',
    SCALE = '界面缩放(0.6~1.6)',
    SCALE_TIP = '只改整体大小，不改控件排列与蓝色主题',
    SCALE_INFO = '右下角深色小方块可拖动改大小，位置随窗口实时跟随',
    KEY_LBL = '隐藏键：',
    KEY_REC = '点击录制新快捷键',
    KEY_RECING = '请按任意键…',
    KEY_INFO = '左ALT已移除，默认只右ALT',
    KEY_SAVED = '快捷键已保存',
    KEY_SAVE_TIP = '隐藏界面 = ',
    SW_FLOAT = '手机快捷按钮(可拖动)',
    SW_FLOAT_TIP = '点一下显示/隐藏主界面；隐藏主UI时它不会隐藏',
    FLOAT_INFO1 = '按住可拖到顺手位置，自动保存',
    FLOAT_INFO2 = '深色方块，固定46x46，不随主UI缩放',
    SW_HIDE_HANDLE = '隐藏主UI时连四向箭头一起隐藏',
    SW_HIDE_HANDLE_TIP = '开启后隐藏界面会同时收起右下角缩放手柄与系统光标',
    COLOR_TITLE = '界面配色（存独立文件）',
    COLOR_BLUE = '深蓝',
    COLOR_GRAY = '石墨',
    COLOR_GREEN = '墨绿',
    SAVE_BTN = '立即保存全部配置',
    SAVE_OK = '已写入配置文件与颜色文件',
    SAVE_FAIL = '注入器不支持写文件',
    RESET_BTN = '恢复默认',
    RESET_OK = '已恢复全部默认（含配色与大小）',
    ST1 = '远程：等待　目录：等待',
    ST2 = '僵尸：0　本轮命中：0',
    DIAG_TITLE = '一键诊断',
    DIAG_BTN = '显示当前状态',
    DIAG_LINE = '远程与武器状态已写入内存表，控制台保持静默',
    NOTIFY_TITLE = '杀戮光环 V3',
    NOTIFY_OK = '注入成功 | 右ALT 隐藏界面 | 配置已载入',
    NOTIFY_CFG = '配置',
    NOTIFY_RESET = '已恢复默认',
    NOTIFY_KEEP = '自动注入',
    NOTIFY_KEY_REC = '录制快捷键',
    NOTIFY_KEY_GO = '现在按任意键盘按键',
    NOTIFY_KEY_OK = '快捷键已保存',
    LOADING = '加载中',
    LOG_QUEUED = '自动注入：已排队（一行固定网址，换服/传送生效）',
    LOG_NO_QTP = '传送队列 API 不可用（执行器不支持 queue_on_teleport）',
    LOG_KEEP_OFF = '自动注入：已关闭',
}
-- ---------- 常量 ----------
local DEFAULT_URL = 'https://raw.githubusercontent.com/nh54666/jiangshishengcun-por/refs/heads/main/jssc.lua'
local LOG_ENABLED = false
local CFG_FILE = 'ZombieAuraV3_Config.json'
local COLOR_FILE = 'ZombieAuraV3_Colors.json'
local MAIN_FILE = 'ZombieAuraV3.lua'
local STEP_WAIT = 0.5
local HANDLE_INSET = 0
local BOOST_KEYS = {'Damage','FireRate','BulletSpeed','MaxRange','BlastPower','PelletCount','SpreadAngle','Penetration','SoundCooldown','TracerWidth'}
-- ---------- 全静默日志：无 print / warn 调用，只写内存表 ----------
local genv = (type(getgenv) == 'function') and getgenv() or _G
genv.ZAV3_LOG = {}
local function log(...)
    if not LOG_ENABLED then return end
    local t = {}
    for i = 1, select('#', ...) do t[#t + 1] = tostring((select(i, ...))) end
    genv.ZAV3_LOG[#genv.ZAV3_LOG + 1] = table.concat(t, ' ')
end
-- ---------- 服务 ----------
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local WS = game:GetService('Workspace')
local UIS = game:GetService('UserInputService')
local Run = game:GetService('RunService')
local Http = game:GetService('HttpService')
local lp = Players.LocalPlayer
-- ---------- 防重复加载 + 传送队列别名（IY 同款）----------
if genv.ZAV3_LOADED and genv.ZAV3_JOBID == game.JobId then return end
genv.ZAV3_LOADED = true
genv.ZAV3_JOBID = game.JobId
local queueteleport = (type(queue_on_teleport) == 'function' and queue_on_teleport)
    or (syn and type(syn.queue_on_teleport) == 'function' and syn.queue_on_teleport)
    or (fluxus and type(fluxus.queue_on_teleport) == 'function' and fluxus.queue_on_teleport)
    or nil
-- ---------- 配置（含迁移：老存档自动填入你的 Git 网址）----------
local Cfg = {
    cfgVer = 0,
    enabled = true,
    range = 0,
    auraInterval = 0.15,
    zombieCd = 0,
    hitPerFrame = 4,
    speedOn = true,
    weaponFireRate = 0.01,
    equipOn = false,
    bestWeapon = '',
    keepAlive = true,
    autoUrl = DEFAULT_URL,
    uiScale = 1.0,
    hideKey = 'RightAlt',
    hideHandle = true,
    floatOn = true,
    fx = 0.02,
    fy = 0.72,
    colors = {
        bg = {30, 33, 39},
        line = {52, 58, 68},
        text = {198, 246, 132},
        accent = {56, 128, 160},
    },
}
local FS_OK = (type(isfile) == 'function') and (type(readfile) == 'function') and (type(writefile) == 'function')
local function deepMerge(dst, src)
    if type(dst) ~= 'table' or type(src) ~= 'table' then return end
    for k, v in pairs(src) do
        if type(v) == 'table' and type(dst[k]) == 'table' then
            deepMerge(dst[k], v)
        elseif type(v) == type(dst[k]) then
            dst[k] = v
        end
    end
end
local function loadOne(file, into, keysOnly)
    if not FS_OK then return end
    local okR, raw = pcall(function() if isfile(file) then return readfile(file) end return nil end)
    if not okR or type(raw) ~= 'string' or raw == '' then return end
    local okD, tbl = pcall(function() return Http:JSONDecode(raw) end)
    if not okD or type(tbl) ~= 'table' then return end
    if keysOnly then
        for k, v in pairs(tbl) do
            if type(v) == type(into[k]) then into[k] = v end
        end
    else
        deepMerge(into, tbl)
    end
end
local function CfgSave()
    if not FS_OK then return false end
    local ok, js = pcall(function() return Http:JSONEncode(Cfg) end)
    if not ok then return false end
    local a = pcall(function() writefile(CFG_FILE, js) end)
    local ok2, js2 = pcall(function()
        return Http:JSONEncode({ colors = Cfg.colors, uiScale = Cfg.uiScale,
            fx = Cfg.fx, fy = Cfg.fy, floatOn = Cfg.floatOn })
    end)
    local b = false
    if ok2 then b = pcall(function() writefile(COLOR_FILE, js2) end) end
    return a or b
end
loadOne(CFG_FILE, Cfg, true)
loadOne(COLOR_FILE, Cfg, false)
if (Cfg.cfgVer or 0) < 10 then
    Cfg.cfgVer = 10
    Cfg.autoUrl = DEFAULT_URL
    Cfg.bestWeapon = ''
end
CfgSave()
local function rgb(t)
    return Color3.fromRGB(tonumber(t[1]) or 30, tonumber(t[2]) or 33, tonumber(t[3]) or 39)
end
-- ---------- 共享前向声明 ----------
local Library, ThemeManager, SaveManager, Window, Tabs, Box, SetBox, UiBox
local HOST, libScreen, mainFrame, scaleObj
local resizeGui, resizeHandle, floatGui, floatBtn
local splashGui, splashLbl
local UI_KeyLbl, UI_RecBtn, UI_KeepState, UI_State1, UI_State2, UI_SpeedLbl, UI_BestLbl
local toggleUI, applyScale, applyColors, applyHiddenState, setLabel, notify
local recordingKey, uiHidden = false, false
local dir, char, GunFire, GunHit
local GUN = { client = nil }
local savedCfg = nil
local originOffset = genv.__zOriginOffset or Vector3.new(0, 0, 0)
local FALLBACK_INTERNAL = 'BloodPistol'
genv.__zNameMap = genv.__zNameMap or { ['血之手枪'] = 'BloodPistol' }
-- ---------- 通用函数 ----------
local function findRemote(group, leaf)
    local a = RS:FindFirstChild('Remotes')
    local b = a and a:FindFirstChild(group)
    return b and b:FindFirstChild(leaf)
end
GunFire = findRemote('NetRemotes', 'GunFire')
GunHit = findRemote('GunRemotes', 'GunHit')
if not GunFire then
    local a = RS:FindFirstChild('Remotes')
    local b = a and a:FindFirstChild('NetRemotes')
    GunFire = b and (b:FindFirstChild('GunFire') or b:FindFirstChild('Fire') or b:FindFirstChild('Shoot'))
end
local function bind()
    dir = WS:FindFirstChild('Zombies_Local')
    char = lp.Character
end
bind()
lp.CharacterAdded:Connect(function(c) char = c end)
WS.ChildRemoved:Connect(function(o) if dir and o == dir then dir = nil end end)
local function zid(z)
    local n = tonumber(z.Name:match('%d+') or '')
    if n then return n end
    for _, k in ipairs({'Id','ID','ZombieId','NpcId','cId'}) do
        local a = z:GetAttribute(k)
        if a then return tonumber(a) or a end
    end
    return nil
end
local function rootOf(m)
    return m:FindFirstChild('HumanoidRootPart') or m.PrimaryPart
        or m:FindFirstChildWhichIsA('BasePart')
end
local function curTool()
    local c = char or lp.Character
    return c and c:FindFirstChildOfClass('Tool') or nil
end
local function curToolName()
    local t = curTool()
    return t and t.Name or nil
end
local function curInternal()
    local n = curToolName()
    if not n then return FALLBACK_INTERNAL end
    if genv.__zNameMap[n] then return genv.__zNameMap[n] end
    if not n:find('[\128-\255]') and n:match('^[%a_][%w_]*$') then return n end
    return FALLBACK_INTERNAL
end
local function realDir()
    local cam = workspace.CurrentCamera
    local v = cam and cam.CFrame.LookVector or nil
    if not v then
        local c = char or lp.Character
        local hr = c and c:FindFirstChild('HumanoidRootPart')
        v = hr and hr.CFrame.LookVector or Vector3.new(0, 0, -1)
    end
    local h = Vector3.new(v.X, 0, v.Z)
    if h.Magnitude < 1e-4 then return Vector3.new(0, 0, -1) end
    return h.Unit
end
-- ---------- 武器伤害评估（自动装备最高伤害用）----------
local statModules = nil
local function moduleDamage(name)
    if statModules == nil then
        statModules = {}
        pcall(function()
            local list = {}
            for _, r in ipairs({RS, RS:FindFirstChild('Modules'), RS:FindFirstChild('Shared'), RS:FindFirstChild('Weapons')}) do
                if r then
                    for _, m in ipairs(r:GetDescendants()) do
                        if m:IsA('ModuleScript') then
                            local n = m.Name:lower()
                            if (n:find('weapon') or n:find('gun') or n:find('item'))
                                and (n:find('stat') or n:find('config') or n:find('data') or n:find('info')) then
                                list[#list + 1] = m
                            end
                        end
                    end
                end
            end
            for i, m in ipairs(list) do
                local ok, t = pcall(function() return require(m) end)
                if ok and type(t) == 'table' then statModules[#statModules + 1] = t end
                if i % 12 == 0 then task.wait() end
            end
        end)
    end
    for _, t in ipairs(statModules) do
        local v = t[name]
        if type(v) == 'table' then
            local d = v.Damage or v.damage or v.BaseDamage or v.Dmg or v.AttackDamage
            if type(d) == 'number' and d > 0 then return d end
        elseif type(v) == 'number' and v > 0 then
            return v
        end
    end
    return nil
end
local function toolDamage(t)
    local best = 0
    for _, k in ipairs({'Damage','DamageValue','BaseDamage','Dmg','Attack','AttackDamage','Power','WeaponDamage'}) do
        local v = t:GetAttribute(k)
        if type(v) == 'number' and v > best then best = v end
    end
    for _, k in ipairs({'Damage','DamageValue','BaseDamage','Dmg','AttackDamage'}) do
        local v = t:FindFirstChild(k)
        if v and (v:IsA('NumberValue') or v:IsA('IntValue')) and v.Value > best then best = v.Value end
    end
    pcall(function()
        for _, d in ipairs(t:GetDescendants()) do
            if d:IsA('NumberValue') or d:IsA('IntValue') then
                local n = d.Name:lower()
                if n:find('damage') or n:find('dmg') or n:find('attack') or n:find('power') then
                    if d.Value > best then best = d.Value end
                end
            end
        end
    end)
    if best <= 0 then best = moduleDamage(t.Name) or 0 end
    return best
end
local function pickBestTool()
    local c = char or lp.Character
    local bp = lp:FindFirstChildOfClass('Backpack')
    local tools = {}
    local function grab(cont)
        if not cont then return end
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA('Tool') then tools[#tools + 1] = t end
        end
    end
    grab(c)
    grab(bp)
    if Cfg.bestWeapon ~= '' then
        for _, t in ipairs(tools) do
            if t.Name == Cfg.bestWeapon or t.Name:find(Cfg.bestWeapon, 1, true) then return t, t.Name end
        end
    end
    local best, bestD = nil, -1
    for _, t in ipairs(tools) do
        local d = toolDamage(t)
        if d > bestD then best, bestD = t, d end
    end
    if not best and #tools > 0 then best, bestD = tools[1], 0 end
    return best, bestD
end
-- ---------- GunClient：快照 / 改写 / 还原（修复关不掉）----------
local function snapshotCfg()
    if savedCfg then return end
    local cfg = GUN.client and GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    savedCfg = {}
    for k, v in pairs(cfg) do savedCfg[k] = v end
end
local function boostGun()
    if not Cfg.speedOn then return end
    if not GUN.client then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    snapshotCfg()
    cfg.Damage = 999999
    cfg.FireRate = Cfg.weaponFireRate
    cfg.BulletSpeed = 100
    cfg.MaxRange = 9999
    cfg.BlastPower = 5
    cfg.PelletCount = 44
    cfg.SpreadAngle = 0
    cfg.Penetration = true
    cfg.SoundCooldown = 0
    cfg.TracerWidth = 0.1
end
local function restoreGun()
    if not GUN.client then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    if not savedCfg then return end
    for _, k in ipairs(BOOST_KEYS) do
        if savedCfg[k] == nil then cfg[k] = nil else cfg[k] = savedCfg[k] end
    end
    for k, v in pairs(savedCfg) do cfg[k] = v end
end
local function setSpeed(v)
    Cfg.speedOn = v
    CfgSave()
    if v then
        pcall(function() snapshotCfg() boostGun() end)
        setLabel(UI_SpeedLbl, TXT.SPEED_MOD)
    else
        pcall(restoreGun)
        setLabel(UI_SpeedLbl, TXT.SPEED_REST)
    end
end
-- 分块扫描 PlayerScripts，避免大厅注入卡顿
local function resolveGunAsync()
    task.spawn(function()
        local senv = getsenv or get_senv or (syn and syn.getsenv)
        if type(senv) ~= 'function' then return end
        local ps = lp:FindFirstChild('PlayerScripts')
        if not ps then return end
        local list = {}
        pcall(function() list = ps:GetDescendants() end)
        for i, sc in ipairs(list) do
            if sc:IsA('LocalScript') or sc:IsA('Script') then
                local ok, env = pcall(function() return senv(sc) end)
                if ok and type(env) == 'table' then
                    local g = (env._G and env._G.GunClient) or env.GunClient
                    if type(g) == 'table' and type(g.EquippedConfig) == 'table' then
                        GUN.client = g
                        snapshotCfg()
                        if Cfg.speedOn then pcall(boostGun) end
                        setLabel(UI_SpeedLbl, Cfg.speedOn and TXT.SPEED_MOD or TXT.SPEED_REST)
                        log('枪配置已接管')
                        return
                    end
                end
            end
            if i % 15 == 0 then task.wait() end
        end
    end)
end
-- ---------- 自动注入（IY 6.5 源码 6577-6583 行同款）----------
local function oneLine()
    if Cfg.autoUrl ~= '' then
        return "loadstring(game:HttpGet('" .. Cfg.autoUrl .. "'))()"
    end
    return "loadstring(readfile('" .. MAIN_FILE .. "'))()"
end
local function keepState()
    if not queueteleport then return '不支持传送队列' end
    return Cfg.keepAlive and '已开启（OnTeleport 排队）' or '已关闭'
end
local teleportCheck = false
local function enqueue()
    if not queueteleport then return false end
    local ok = pcall(function() queueteleport(oneLine()) end)
    log(TXT.LOG_QUEUED, oneLine())
    return ok
end
local function applyKeep()
    if Cfg.keepAlive then enqueue() else log(TXT.LOG_KEEP_OFF) end
    setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
end
-- ---------- UI 辅助 ----------
notify = function(s, d)
    s = tostring(s)
    local ok = pcall(function() Library:Notify(s, d or 3) end)
    if not ok then pcall(function() Library:Notify(s) end) end
end
setLabel = function(o, t)
    if not o then return end
    pcall(function() o:Set(t) end)
    pcall(function() o.Text = t end)
end
local function tryAdd(tag, fn)
    local ok, err = pcall(fn)
    if not ok then log('控件跳过', tag, err) end
    return ok
end
local function addNum(box, idx, opts, key)
    local made = tryAdd(idx, function() box:AddSlider(idx, opts) end)
    if made then return end
    tryAdd(idx .. '(降级)', function()
        box:AddInput(idx, {
            Text = opts.Text, Default = tostring(opts.Default), Numeric = true,
            Finished = true, Tooltip = opts.Tooltip,
            Callback = function(v)
                local n = tonumber(v)
                if n then
                    if opts.Min then n = math.max(opts.Min, n) end
                    if opts.Max then n = math.min(opts.Max, n) end
                    Cfg[key] = n CfgSave()
                end
            end,
        })
    end)
end
-- ---------- 加载浮层 ----------
local function splashShow(i, total)
    if not splashGui then
        pcall(function()
            local host = (type(gethui) == 'function' and gethui())
                or lp:FindFirstChild('PlayerGui') or game:GetService('CoreGui')
            splashGui = Instance.new('ScreenGui')
            splashGui.Name = 'ZAV3_加载浮层'
            splashGui.ResetOnSpawn = false
            splashGui.DisplayOrder = 10005
            splashGui.IgnoreGuiInset = true
            splashGui.Parent = host
            splashLbl = Instance.new('TextLabel')
            splashLbl.Size = UDim2.new(0, 230, 0, 42)
            splashLbl.Position = UDim2.new(0.5, -115, 0.5, -21)
            splashLbl.BackgroundColor3 = rgb(Cfg.colors.bg)
            splashLbl.BorderColor3 = rgb(Cfg.colors.line)
            splashLbl.BorderSizePixel = 2
            splashLbl.TextColor3 = rgb(Cfg.colors.text)
            splashLbl.Font = Enum.Font.Code
            splashLbl.TextSize = 13
            splashLbl.Parent = splashGui
            pcall(function()
                local c = Instance.new('UICorner')
                c.CornerRadius = UDim.new(0.06, 0)
                c.Parent = splashLbl
            end)
        end)
    end
    pcall(function() splashLbl.Text = TXT.LOADING .. ' ' .. tostring(i) .. '/' .. tostring(total) end)
end
local function splashHide()
    pcall(function() if splashGui then splashGui:Destroy() end end)
    splashGui, splashLbl = nil, nil
end
-- ---------- 宿主定位：只认含窗口标题的最大顶层 Frame ----------
local function findHost()
    local pools = {}
    if type(gethui) == 'function' then pcall(function() pools[#pools + 1] = gethui() end) end
    pcall(function() pools[#pools + 1] = game:GetService('CoreGui') end)
    pcall(function() pools[#pools + 1] = lp:FindFirstChild('PlayerGui') end)
    local bestHost, bestSG, bestFrame, bestArea = nil, nil, nil, -1
    for _, c in ipairs(pools) do
        if c then
            local ok, kids = pcall(function() return c:GetChildren() end)
            if ok then
                for _, sg in ipairs(kids) do
                    if sg:IsA('ScreenGui') then
                        local hasTitle = false
                        pcall(function()
                            for _, d in ipairs(sg:GetDescendants()) do
                                if d:IsA('TextLabel') and tostring(d.Text):find(TXT.NOTIFY_TITLE, 1, true) then
                                    hasTitle = true
                                    break
                                end
                            end
                        end)
                        if hasTitle then
                            pcall(function()
                                for _, f in ipairs(sg:GetChildren()) do
                                    if f:IsA('Frame') then
                                        local a = f.AbsoluteSize.X * f.AbsoluteSize.Y
                                        if a > bestArea then
                                            bestArea, bestHost, bestSG, bestFrame = a, c, sg, f
                                        end
                                    end
                                end
                            end)
                        end
                    end
                end
            end
        end
    end
    return bestHost, bestSG, bestFrame
end
-- ---------- 缩放 / 配色 / 隐藏状态 ----------
applyScale = function()
    local v = math.max(0.6, math.min(1.6, Cfg.uiScale or 1))
    Cfg.uiScale = v
    if scaleObj then pcall(function() scaleObj.Scale = v end) end
end
applyColors = function()
    local c = Cfg.colors
    pcall(function()
        if floatBtn then
            floatBtn.BackgroundColor3 = rgb(c.bg)
            floatBtn.BorderColor3 = rgb(c.line)
            floatBtn.TextColor3 = rgb(c.text)
        end
        if resizeHandle then
            resizeHandle.BackgroundColor3 = rgb(c.bg)
            resizeHandle.BorderColor3 = rgb(c.line)
            resizeHandle.TextColor3 = rgb(c.text)
        end
    end)
end
applyHiddenState = function()
    pcall(function()
        if Cfg.hideHandle then
            if resizeHandle then resizeHandle.Visible = not uiHidden end
            UIS.MouseIconEnabled = not uiHidden
        else
            if resizeHandle then resizeHandle.Visible = true end
            UIS.MouseIconEnabled = true
        end
        if floatBtn then floatBtn.Visible = Cfg.floatOn end
    end)
end
toggleUI = function()
    uiHidden = not uiHidden
    local ok = pcall(function() Library:ToggleUI() end)
    if not ok then
        pcall(function()
            local g = Library.ScreenGui or (Library.Window and Library.Window.ScreenGui) or libScreen
            if g then g.Enabled = not uiHidden end
        end)
    end
    applyHiddenState()
end
-- ---------- 右下角四向箭头（独立 ScreenGui + 绝对坐标跟随）----------
local function buildHandle()
    if not HOST then return end
    pcall(function()
        resizeGui = Instance.new('ScreenGui')
        resizeGui.Name = 'ZAV3_缩放手柄'
        resizeGui.ResetOnSpawn = false
        resizeGui.DisplayOrder = 10002
        resizeGui.IgnoreGuiInset = true
        resizeGui.Parent = HOST
        resizeHandle = Instance.new('TextButton')
        resizeHandle.Name = '缩放手柄'
        resizeHandle.Size = UDim2.new(0, 26, 0, 26)
        resizeHandle.BackgroundColor3 = rgb(Cfg.colors.bg)
        resizeHandle.BorderColor3 = rgb(Cfg.colors.line)
        resizeHandle.BorderSizePixel = 2
        resizeHandle.Text = '↔↕'
        resizeHandle.TextColor3 = rgb(Cfg.colors.text)
        resizeHandle.Font = Enum.Font.Code
        resizeHandle.TextSize = 12
        resizeHandle.ZIndex = 60
        resizeHandle.Visible = true
        resizeHandle.Active = true
        resizeHandle.Parent = resizeGui
        pcall(function()
            local c = Instance.new('UICorner')
            c.CornerRadius = UDim.new(0.06, 0)
            c.Parent = resizeHandle
        end)
        local rz, r0, s0 = false, nil, nil
        resizeHandle.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                rz, r0, s0 = true, i.Position, Cfg.uiScale
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if rz and i.UserInputType == Enum.UserInputType.MouseMovement then
                local d = i.Position - r0
                Cfg.uiScale = math.max(0.6, math.min(1.6, s0 + (d.X + d.Y) / 500))
                pcall(applyScale)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 and rz then
                rz = false
                CfgSave()
                pcall(function()
                    if Options and Options.UiScale then Options.UiScale:SetValue(tostring(Cfg.uiScale)) end
                end)
            end
        end)
    end)
end
-- ---------- 手机快捷按钮（固定 46x46，永不隐藏）----------
local function buildFloat()
    if not HOST then return end
    pcall(function()
        floatGui = Instance.new('ScreenGui')
        floatGui.Name = 'ZAV3_手机按钮'
        floatGui.ResetOnSpawn = false
        floatGui.DisplayOrder = 10001
        floatGui.IgnoreGuiInset = true
        floatGui.Enabled = true
        floatGui.Parent = HOST
        floatBtn = Instance.new('TextButton')
        floatBtn.Name = '快捷按钮'
        floatBtn.Size = UDim2.new(0, 46, 0, 46)
        floatBtn.Position = UDim2.new(Cfg.fx, 0, Cfg.fy, 0)
        floatBtn.BackgroundColor3 = rgb(Cfg.colors.bg)
        floatBtn.BorderColor3 = rgb(Cfg.colors.line)
        floatBtn.BorderSizePixel = 2
        floatBtn.Text = '光环'
        floatBtn.TextColor3 = rgb(Cfg.colors.text)
        floatBtn.Font = Enum.Font.Code
        floatBtn.TextSize = 11
        floatBtn.Visible = Cfg.floatOn
        floatBtn.Active = true
        floatBtn.Parent = floatGui
        pcall(function()
            local c = Instance.new('UICorner')
            c.CornerRadius = UDim.new(0.06, 0)
            c.Parent = floatBtn
        end)
        local fd, d0, p0, mv = false, nil, nil, false
        floatBtn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                fd, mv, d0, p0 = true, false, i.Position, floatBtn.Position
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if fd and i.UserInputType == Enum.UserInputType.MouseMovement then
                local d = i.Position - d0
                if math.abs(d.X) + math.abs(d.Y) > 5 then mv = true end
                floatBtn.Position = UDim2.new(p0.X.Scale + d.X / 1600, 0, p0.Y.Scale + d.Y / 900, 0)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 and fd then
                fd = false
                if mv then
                    Cfg.fx, Cfg.fy = floatBtn.Position.X.Scale, floatBtn.Position.Y.Scale
                    CfgSave()
                else
                    pcall(toggleUI)
                end
            end
        end)
    end)
end
-- ---------- 控件 ----------
local function buildControls()
    tryAdd('光环总开关', function()
        Box:AddToggle('Enabled', {
            Text = TXT.SW_AURA, Default = Cfg.enabled, Tooltip = TXT.SW_AURA_TIP,
            Callback = function(v) Cfg.enabled = v CfgSave() end,
        })
    end)
    addNum(Box, 'Range', {
        Text = TXT.RANGE, Default = Cfg.range, Min = 0, Max = 1000, Rounding = 0,
        Tooltip = TXT.RANGE_TIP,
        Callback = function(v) Cfg.range = v CfgSave() end,
    }, 'range')
    addNum(Box, 'AuraInterval', {
        Text = TXT.AURA_IV, Default = Cfg.auraInterval, Min = 0.05, Max = 1, Rounding = 2,
        Tooltip = TXT.AURA_IV_TIP,
        Callback = function(v) Cfg.auraInterval = v CfgSave() end,
    }, 'auraInterval')
    addNum(Box, 'ZombieCd', {
        Text = TXT.ZCD, Default = Cfg.zombieCd, Min = 0, Max = 2, Rounding = 2,
        Tooltip = TXT.ZCD_TIP,
        Callback = function(v) Cfg.zombieCd = v CfgSave() end,
    }, 'zombieCd')
    addNum(Box, 'HitPerFrame', {
        Text = TXT.HPF, Default = Cfg.hitPerFrame, Min = 1, Max = 8, Rounding = 0,
        Tooltip = TXT.HPF_TIP,
        Callback = function(v) Cfg.hitPerFrame = v CfgSave() end,
    }, 'hitPerFrame')
    tryAdd('改武器攻击速度开关', function()
        Box:AddToggle('SpeedOn', {
            Text = TXT.SW_SPEED, Default = Cfg.speedOn, Tooltip = TXT.SW_SPEED_TIP,
            Callback = function(v) setSpeed(v) end,
        })
    end)
    tryAdd('武器数值状态', function()
        UI_SpeedLbl = Box:AddLabel(Cfg.speedOn and TXT.SPEED_MOD or TXT.SPEED_REST)
    end)
    addNum(Box, 'WeaponFireRate', {
        Text = TXT.WFR, Default = Cfg.weaponFireRate, Min = 0.001, Max = 1, Rounding = 3,
        Tooltip = TXT.WFR_TIP,
        Callback = function(v)
            Cfg.weaponFireRate = v CfgSave()
            if Cfg.speedOn then pcall(boostGun) end
        end,
    }, 'weaponFireRate')
    tryAdd('自动装备开关', function()
        Box:AddToggle('EquipOn', {
            Text = TXT.SW_EQUIP, Default = Cfg.equipOn, Tooltip = TXT.SW_EQUIP_TIP,
            Callback = function(v) Cfg.equipOn = v CfgSave() end,
        })
    end)
    tryAdd('指定武器名', function()
        Box:AddInput('BestWeapon', {
            Text = TXT.BEST_OVERRIDE, Default = Cfg.bestWeapon, Numeric = false, Finished = true,
            Tooltip = TXT.BEST_OVERRIDE_TIP,
            Callback = function(v) Cfg.bestWeapon = v CfgSave() end,
        })
    end)
    tryAdd('最高伤害状态', function()
        UI_BestLbl = Box:AddLabel(TXT.BEST_NOW .. '检测中')
    end)
    -- 设置页左：自动注入
    tryAdd('自动注入开关', function()
        SetBox:AddToggle('KeepAlive', {
            Text = TXT.SW_KEEP, Default = Cfg.keepAlive, Tooltip = TXT.SW_KEEP_TIP,
            Callback = function(v) Cfg.keepAlive = v CfgSave() applyKeep() end,
        })
    end)
    tryAdd('自动注入状态', function()
        UI_KeepState = SetBox:AddLabel(TXT.KEEP_STATE .. keepState())
    end)
    tryAdd('网址输入', function()
        SetBox:AddInput('AutoUrl', {
            Text = TXT.URL, Default = Cfg.autoUrl, Numeric = false, Finished = true,
            Tooltip = TXT.URL_TIP,
            Callback = function(v) Cfg.autoUrl = v CfgSave() applyKeep() end,
        })
    end)
    tryAdd('注入说明1', function() SetBox:AddLabel(TXT.KEEP_INFO1) end)
    tryAdd('注入说明2', function() SetBox:AddLabel(TXT.KEEP_INFO2) end)
    tryAdd('注入说明3', function() SetBox:AddLabel(TXT.KEEP_INFO3) end)
    tryAdd('注入说明4', function() SetBox:AddLabel(TXT.KEEP_INFO4) end)
    tryAdd('注入说明5', function() SetBox:AddLabel(TXT.KEEP_INFO5) end)
    tryAdd('重新排队', function()
        SetBox:AddButton({
            Text = TXT.KEEP_REQUEUE,
            Func = function()
                teleportCheck = false
                applyKeep()
                notify(TXT.NOTIFY_KEEP .. ' ' .. keepState(), 3)
            end,
        })
    end)
    -- 设置页右：界面
    tryAdd('缩放输入', function()
        UiBox:AddInput('UiScale', {
            Text = TXT.SCALE, Default = tostring(Cfg.uiScale), Numeric = true, Finished = true,
            Tooltip = TXT.SCALE_TIP,
            Callback = function(v)
                local n = tonumber(v)
                if n then Cfg.uiScale = n pcall(applyScale) CfgSave() end
            end,
        })
    end)
    tryAdd('缩放说明', function() UiBox:AddLabel(TXT.SCALE_INFO) end)
    tryAdd('当前隐藏键', function()
        UI_KeyLbl = UiBox:AddLabel(TXT.KEY_LBL .. Cfg.hideKey .. '（仅此一个）')
    end)
    tryAdd('录制快捷键', function()
        UI_RecBtn = UiBox:AddButton({
            Text = TXT.KEY_REC,
            Func = function()
                recordingKey = true
                pcall(function() UI_RecBtn.Text = TXT.KEY_RECING end)
                notify(TXT.NOTIFY_KEY_GO, 3)
            end,
        })
    end)
    tryAdd('隐藏键说明', function() UiBox:AddLabel(TXT.KEY_INFO) end)
    tryAdd('手机按钮开关', function()
        UiBox:AddToggle('FloatOn', {
            Text = TXT.SW_FLOAT, Default = Cfg.floatOn, Tooltip = TXT.SW_FLOAT_TIP,
            Callback = function(v)
                Cfg.floatOn = v CfgSave()
                pcall(function() if floatBtn then floatBtn.Visible = v end end)
            end,
        })
    end)
    tryAdd('手机说明1', function() UiBox:AddLabel(TXT.FLOAT_INFO1) end)
    tryAdd('手机说明2', function() UiBox:AddLabel(TXT.FLOAT_INFO2) end)
    tryAdd('隐藏联动开关', function()
        UiBox:AddToggle('HideHandle', {
            Text = TXT.SW_HIDE_HANDLE, Default = Cfg.hideHandle, Tooltip = TXT.SW_HIDE_HANDLE_TIP,
            Callback = function(v) Cfg.hideHandle = v CfgSave() applyHiddenState() end,
        })
    end)
    tryAdd('配色标题', function() UiBox:AddLabel(TXT.COLOR_TITLE) end)
    local function setPreset(bg, line, text, accent)
        Cfg.colors.bg, Cfg.colors.line = bg, line
        Cfg.colors.text, Cfg.colors.accent = text, accent
        pcall(applyColors)
        CfgSave()
    end
    tryAdd('深蓝预设', function()
        UiBox:AddButton({ Text = TXT.COLOR_BLUE, Func = function()
            setPreset({30, 33, 39}, {52, 58, 68}, {198, 246, 132}, {56, 128, 160})
        end })
    end)
    tryAdd('石墨预设', function()
        UiBox:AddButton({ Text = TXT.COLOR_GRAY, Func = function()
            setPreset({38, 40, 46}, {70, 74, 84}, {220, 226, 235}, {90, 96, 112})
        end })
    end)
    tryAdd('墨绿预设', function()
        UiBox:AddButton({ Text = TXT.COLOR_GREEN, Func = function()
            setPreset({26, 40, 33}, {48, 74, 58}, {170, 240, 180}, {56, 128, 74})
        end })
    end)
    tryAdd('保存按钮', function()
        UiBox:AddButton({
            Text = TXT.SAVE_BTN,
            Func = function()
                local ok = CfgSave()
                notify(ok and TXT.SAVE_OK or TXT.SAVE_FAIL, 3)
            end,
        })
    end)
    tryAdd('恢复默认按钮', function()
        UiBox:AddButton({
            Text = TXT.RESET_BTN,
            Func = function()
                Cfg.enabled, Cfg.range, Cfg.auraInterval = true, 0, 0.15
                Cfg.zombieCd, Cfg.hitPerFrame = 0, 4
                Cfg.speedOn, Cfg.weaponFireRate = true, 0.01
                Cfg.equipOn, Cfg.bestWeapon = false, ''
                Cfg.keepAlive, Cfg.autoUrl = true, DEFAULT_URL
                Cfg.uiScale, Cfg.hideKey, Cfg.hideHandle = 1.0, 'RightAlt', true
                Cfg.floatOn, Cfg.fx, Cfg.fy = true, 0.02, 0.72
                Cfg.colors = { bg = {30, 33, 39}, line = {52, 58, 68},
                    text = {198, 246, 132}, accent = {56, 128, 160} }
                CfgSave() applyKeep() pcall(applyScale) pcall(applyColors) pcall(boostGun)
                pcall(function()
                    if Toggles then
                        if Toggles.Enabled then Toggles.Enabled:SetValue(true) end
                        if Toggles.SpeedOn then Toggles.SpeedOn:SetValue(true) end
                        if Toggles.EquipOn then Toggles.EquipOn:SetValue(false) end
                        if Toggles.KeepAlive then Toggles.KeepAlive:SetValue(true) end
                        if Toggles.FloatOn then Toggles.FloatOn:SetValue(true) end
                        if Toggles.HideHandle then Toggles.HideHandle:SetValue(true) end
                    end
                    if Options then
                        if Options.Range then Options.Range:SetValue(0) end
                        if Options.AuraInterval then Options.AuraInterval:SetValue(0.15) end
                        if Options.ZombieCd then Options.ZombieCd:SetValue(0) end
                        if Options.HitPerFrame then Options.HitPerFrame:SetValue(4) end
                        if Options.WeaponFireRate then Options.WeaponFireRate:SetValue(0.01) end
                        if Options.UiScale then Options.UiScale:SetValue('1') end
                    end
                end)
                setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
                setLabel(UI_KeyLbl, TXT.KEY_LBL .. 'RightAlt（仅此一个）')
                setLabel(UI_SpeedLbl, TXT.SPEED_MOD)
                pcall(function() if floatBtn then floatBtn.Visible = true end end)
                notify(TXT.RESET_OK, 3)
            end,
        })
    end)
    tryAdd('诊断按钮', function()
        UiBox:AddButton({
            Text = TXT.DIAG_BTN,
            Func = function()
                log('诊断', 'GunFire', tostring(GunFire and GunFire:GetFullName() or '缺失'),
                    'GunHit', tostring(GunHit and GunHit:GetFullName() or '缺失'),
                    '枪配置', tostring(GUN.client ~= nil), '当前枪', tostring(curToolName()),
                    '内部名', curInternal(), '队列', tostring(queueteleport ~= nil))
                notify(TXT.DIAG_LINE, 4)
            end,
        })
    end)
    tryAdd('状态行1', function() UI_State1 = UiBox:AddLabel(TXT.ST1) end)
    tryAdd('状态行2', function() UI_State2 = UiBox:AddLabel(TXT.ST2) end)
end
-- ---------- hook（只学游戏自己发的包）----------
local function installHook()
    if genv.__zHookedV10 then return end
    genv.__zHookedV10 = true
    pcall(function()
        local ncc = newcclosure or (syn and syn.newcclosure) or function(f) return f end
        local ro = setreadonly or (syn and syn.set_readonly) or function() end
        local gm = getnamecallmethod or (syn and syn.getnamecallmethod)
        local mt = getrawmetatable and getrawmetatable(game) or nil
        if not (mt and gm) then return end
        local old = mt.__namecall
        ro(mt, false)
        mt.__namecall = ncc(function(self, ...)
            if not genv.__zSelf then
                local m = gm()
                if m == 'FireServer' then
                    local a = {...}
                    if self == GunFire then
                        local tn = curToolName()
                        if type(a[1]) == 'string' and a[1] ~= '' and tn then
                            if genv.__zNameMap[tn] ~= a[1] then
                                genv.__zNameMap[tn] = a[1]
                                log('学到武器映射', tn, a[1])
                            end
                        end
                        if type(a[2]) == 'Vector3' then
                            local c = char or lp.Character
                            local hr = c and c:FindFirstChild('HumanoidRootPart')
                            if hr then
                                originOffset = a[2] - hr.CFrame.Position
                                genv.__zOriginOffset = originOffset
                            end
                        end
                    end
                end
            end
            return old(self, ...)
        end)
        ro(mt, true)
    end)
end
-- ---------- 主循环（v8 真链路 + 范围 / 冷却 / 两个独立值）----------
local function maybeAutoLearn()
    local tn = curToolName()
    if not tn then return end
    if genv.__zNameMap[tn] then return end
    if tick() - (genv.__zLastLearn or 0) < 3 then return end
    genv.__zLastLearn = tick()
    pcall(function()
        if type(mouse1press) == 'function' and type(mouse1release) == 'function' then
            mouse1press()
            task.delay(0.05, function() pcall(mouse1release) end)
        else
            local vu = game:FindService('VirtualUser')
            if vu then
                pcall(function() vu:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame) end)
                task.delay(0.05, function()
                    pcall(function() vu:Button1Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame) end)
                end)
            end
        end
    end)
end
local function startLoops()
    local cd, queue, qHead, acc = {}, {}, 1, 0
    local hacc, uacc, lastClean, lastHit = 0, 0, tick(), 0
    Run.Heartbeat:Connect(function(dt)
        -- ① 缩放手柄实时跟随主窗口右下角（修「一直在左上角」）
        hacc = hacc + dt
        if hacc >= 0.08 then
            hacc = 0
            if resizeHandle and mainFrame and mainFrame.Parent then
                pcall(function()
                    local p = mainFrame.AbsolutePosition
                    local s = mainFrame.AbsoluteSize
                    local cam = workspace.CurrentCamera
                    local vw = cam and cam.ViewportSize or Vector2.new(1600, 900)
                    local x = math.max(0, math.min(vw.X - 26, p.X + s.X - 26))
                    local y = math.max(0, math.min(vw.Y - 26, p.Y + s.Y - 26 - HANDLE_INSET))
                    resizeHandle.Position = UDim2.new(0, x, 0, y)
                end)
            end
        end
        -- ② 隐藏状态自愈（手柄被库重新显示时压回去）
        uacc = uacc + dt
        if uacc >= 0.25 then
            uacc = 0
            if uiHidden then pcall(applyHiddenState) end
        end
        -- ③ 杀戮光环
        if not Cfg.enabled then return end
        maybeAutoLearn()
        acc = acc + dt
        local iv = math.max(0.05, Cfg.auraInterval or 0.15)
        if acc >= iv and qHead > #queue then
            acc = 0
            queue, qHead = {}, 1
            if not dir then dir = WS:FindFirstChild('Zombies_Local') end
            if not GunFire then GunFire = findRemote('NetRemotes', 'GunFire') end
            if not GunHit then GunHit = findRemote('GunRemotes', 'GunHit') end
            local c = char or lp.Character
            if not (dir and c and (GunFire or GunHit)) then return end
            local hr = c:FindFirstChild('HumanoidRootPart')
            if not hr then return end
            -- ★ 每批只发 1 发合法开火，方向恒为真实相机朝向
            if GunFire then
                genv.__zSelf = true
                pcall(function()
                    GunFire:FireServer(curInternal(), hr.CFrame.Position + originOffset, realDir())
                end)
                genv.__zSelf = false
            end
            local now = tick()
            for _, z in ipairs(dir:GetChildren()) do
                local zr, id = rootOf(z), zid(z)
                if zr and id then
                    if Cfg.zombieCd > 0 and cd[id] and (now - cd[id]) < Cfg.zombieCd then continue end
                    if Cfg.range > 0 and (zr.Position - hr.Position).Magnitude > Cfg.range then continue end
                    cd[id] = now
                    queue[#queue + 1] = { id = id, pos = zr.CFrame.Position }
                end
            end
            if now - lastClean > 30 then
                lastClean = now
                for k, t in pairs(cd) do if now - t > 5 then cd[k] = nil end end
            end
        end
        if GunHit then
            local tn = curToolName()
            local lim = math.max(1, math.floor(Cfg.hitPerFrame or 4))
            local sent = 0
            while qHead <= #queue and sent < lim do
                local t = queue[qHead]
                qHead = qHead + 1
                genv.__zSelf = true
                pcall(function() GunHit:FireServer(tn, t.id, t.pos) end)
                genv.__zSelf = false
                sent = sent + 1
                lastHit = lastHit + 1
            end
        else
            qHead = #queue + 1
        end
        if qHead > #queue and #queue > 0 then queue, qHead = {}, 1 end
        -- 状态栏（不打印日志）
        local now2 = tick()
        if now2 - (genv.__zLastUI or 0) > 0.5 then
            genv.__zLastUI = now2
            pcall(function()
                setLabel(UI_State1, '远程：' .. ((GunFire and GunHit) and '已连接' or '等待')
                    .. '　目录：' .. (dir and '已连接' or '等待'))
                setLabel(UI_State2, '僵尸：' .. tostring(dir and #dir:GetChildren() or 0)
                    .. '　本轮命中：' .. tostring(lastHit))
            end)
            lastHit = 0
        end
    end)
    -- ⑤ 武器速度：只在 speedOn 时归零 + 改写；关掉时完全不碰
    task.spawn(function()
        while true do
            task.wait()
            if Cfg.speedOn then
                pcall(function()
                    if not GUN.client then return end
                    GUN.client.LastFireTime = 0
                    boostGun()
                end)
            end
        end
    end)
    -- ⑥ 自动装备伤害最高的武器（每 1 秒）
    task.spawn(function()
        while true do
            task.wait(1)
            if Cfg.equipOn then
                local c = char or lp.Character
                local hum = c and c:FindFirstChildOfClass('Humanoid')
                local best, d = pickBestTool()
                if best and hum then
                    pcall(function()
                        if best.Parent ~= c then best.Parent = c end
                        local cur = c:FindFirstChildOfClass('Tool')
                        if cur ~= best then hum:EquipTool(best) end
                    end)
                    pcall(function()
                        setLabel(UI_BestLbl, TXT.BEST_NOW .. tostring(best.Name) .. '（' .. tostring(d) .. '）')
                    end)
                end
            end
        end
    end)
    -- ⑦ 一次性把旧版「全部挂角色」的其余工具放回背包
    task.spawn(function()
        task.wait(2)
        if not Cfg.equipOn then return end
        local c = char or lp.Character
        local bp = lp:FindFirstChildOfClass('Backpack')
        if not (c and bp) then return end
        local best = pickBestTool()
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA('Tool') and t ~= best then pcall(function() t.Parent = bp end) end
        end
    end)
end
-- ---------- 隐藏键（默认只右ALT，可录制）----------
local function installKeys()
    UIS.InputBegan:Connect(function(inp, gp)
        local k = inp.KeyCode
        if recordingKey then
            if inp.UserInputType == Enum.UserInputType.Keyboard and k and k.Name and k.Name ~= 'Unknown' then
                Cfg.hideKey = k.Name
                recordingKey = false
                CfgSave()
                setLabel(UI_KeyLbl, TXT.KEY_LBL .. Cfg.hideKey .. '（仅此一个）')
                pcall(function() UI_RecBtn.Text = TXT.KEY_REC end)
                notify(TXT.NOTIFY_KEY_OK .. ' ' .. TXT.KEY_SAVE_TIP .. Cfg.hideKey, 3)
            end
            return
        end
        local want = Enum.KeyCode[Cfg.hideKey]
        if want and k == want then pcall(toggleUI) return end
        if gp then return end
    end)
end
-- ---------- 3 秒分阶段加载（大厅不卡）----------
local steps = {}
steps[1] = function()
    splashShow(1, 6)
end
steps[2] = function()
    splashShow(2, 6)
    local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
    local okLib, lib = pcall(function()
        return loadstring(game:HttpGet(repo .. 'Library.lua'))()
    end)
    if not okLib or type(lib) ~= 'table' then
        log(TXT.LIB_FAIL, lib)
        return
    end
    Library = lib
    pcall(function() ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))() end)
    pcall(function() SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))() end)
    log(TXT.LIB_OK)
end
steps[3] = function()
    splashShow(3, 6)
    if not Library then return end
    Window = Library:CreateWindow({
        Title = TXT.NOTIFY_TITLE,
        Center = true,
        AutoShow = true,
        TabPadding = 8,
        MenuFadeTime = 0.2,
    })
    Tabs = { Main = Window:AddTab(TXT.TAB_MAIN), Settings = Window:AddTab(TXT.TAB_SET) }
    Box = Tabs.Main:AddLeftGroupbox(TXT.GBOX_AURA)
    SetBox = Tabs.Settings:AddLeftGroupbox(TXT.GBOX_SET)
    UiBox = Tabs.Settings:AddRightGroupbox(TXT.GBOX_UI)
    log(TXT.WIN_OK)
end
steps[4] = function()
    splashShow(4, 6)
    if not Box then return end
    buildControls()
end
steps[5] = function()
    splashShow(5, 6)
    HOST, libScreen, mainFrame = findHost()
    if mainFrame then
        pcall(function()
            scaleObj = mainFrame:FindFirstChildOfClass('UIScale')
            if not scaleObj then
                scaleObj = Instance.new('UIScale')
                scaleObj.Scale = 1
                scaleObj.Parent = mainFrame
            end
        end)
    end
    pcall(applyScale)
    buildHandle()
    buildFloat()
    pcall(applyColors)
    pcall(applyHiddenState)
    installKeys()
    log('宿主定位完成', tostring(HOST and HOST.Name or '未知'), tostring(mainFrame ~= nil))
end
steps[6] = function()
    splashShow(6, 6)
    installHook()
    resolveGunAsync()
    startLoops()
    applyKeep()
    pcall(function()
        lp.OnTeleport:Connect(function(state)
            if Cfg.keepAlive and not teleportCheck and queueteleport then
                teleportCheck = true
                enqueue()
            end
        end)
    end)
    pcall(function()
        if ThemeManager and SaveManager then
            SaveManager:SetLibrary(Library)
            ThemeManager:SetLibrary(Library)
            SaveManager:IgnoreThemeSettings()
            SaveManager:SetIgnoreIndexes({'MenuKeybind'})
            ThemeManager:SetFolder('ZombieArenaV3')
            SaveManager:SetFolder('ZombieArenaV3/aura')
            SaveManager:BuildConfigSection(Tabs.Settings)
            ThemeManager:ApplyToTab(Tabs.Settings)
            SaveManager:LoadAutoloadConfig()
        end
    end)
    if not queueteleport then log(TXT.LOG_NO_QTP) end
    notify(TXT.NOTIFY_OK, 6)
    splashHide()
end
task.spawn(function()
    for i, fn in ipairs(steps) do
        local ok, err = pcall(fn)
        if not ok then log('加载段失败', i, err) end
        if i < #steps then task.wait(STEP_WAIT) end
    end
end)
