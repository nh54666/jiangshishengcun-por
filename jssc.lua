-- ============================================================
--  杀戮光环 V3  ·  带UI完整版 v9
--  ★ 核心 = v8「真链路」杀戮光环（你确认「完美」的那版）原样移植
--    NetRemotes.GunFire 每批只发 1 发，方向恒取真实相机朝向(XZ单位向量)
--    GunRemotes.GunHit  分帧发，第一参 = Tool.Name，第三参 = 僵尸位置
--    内部名按 Tool.Name 分键映射，hook 排除自发包，换枪自动模拟开火学名
--  ★ 本轮新增（都是可调值，互不绑死）
--    1. 范围：0=全图，上限 1000；>0 按玩家 HRP 距离过滤
--    2. 同一僵尸重复攻击冷却：按 ID 记录，冷却内跳过入队
--    3. 两个独立值拆开：
--       Cfg.auraInterval   = 杀戮光环批次间隔（控制发包频率）
--       Cfg.weaponFireRate = 武器 EquippedConfig.FireRate（控制武器射速）
--       两者完全独立，改任意一个不影响另一个
--  ★ 自动注入 = Infinite Yield 6.5 原样做法（源码 6577-6583 行）
--    Players.LocalPlayer.OnTeleport -> queueteleport(一行固定URL loadstring)
--    TeleportCheck 防同实例重复排队 + keepAlive 存盘 + JobId 防重复加载
--    不写 autoexec 文件、不写缓存、不排整份源码
--  ★ UI 保留：Linoria 蓝色原版格式（CreateWindow / 2栏位 / 3分组，不改色）
--    中文文案全部前置到头部 TXT 表 / 零空行 / 隐藏键默认只右ALT可录制
--    缩放(UIScale+输入，无Ctrl滚轮快捷键) / 右下四向箭头深色方块(挂主框架内)
--    手机可拖动小按钮(固定46x46，隐藏主UI时不隐藏) / 隐藏时隐藏系统光标
--    配置全量存盘 + UI颜色独立文件存盘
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
    AURA_IV_TIP = '★ 独立值1：杀戮光环批次间隔，与武器射速互不影响',
    ZCD = '同僵尸冷却(秒)',
    ZCD_TIP = '同一只僵尸两次攻击的最小间隔，0 = 不限制',
    HPF = '每帧命中上限',
    HPF_TIP = '分帧发送，防止物理复制包被挤出导致角色定住；别超 8',
    SW_SPEED = '改武器攻击速度',
    SW_SPEED_TIP = '写 GunClient.EquippedConfig.FireRate，独立于光环间隔',
    WFR = '武器射速(FireRate)',
    WFR_TIP = '★ 独立值2：EquippedConfig.FireRate，越小越快；只影响武器不影响光环',
    SW_EQUIP = '自动装备所有武器',
    SW_EQUIP_TIP = '每秒把全部 Tool 强行挂到角色（不切换、不补回）',
    SW_KEEP = '自动注入(换服/传送后重跑)',
    SW_KEEP_TIP = 'Infinite Yield 6.5 同款：OnTeleport 排一行固定网址 loadstring',
    URL = '固定脚本网址',
    URL_TIP = '填你自己的 raw 网址；留空则降级读本地 ZombieAuraV3.lua',
    KEEP_STATE = '状态：',
    KEEP_REQUEUE = '立即重新排队',
    KEEP_INFO1 = '原理：OnTeleport 时排一行 loadstring(HttpGet)',
    KEEP_INFO2 = '与 Infinite Yield 6.5 源码 6577-6583 行完全一致',
    KEEP_INFO3 = '不写 autoexec 文件，IY 全文 autoexec 命中 0 次',
    KEEP_INFO4 = '边界：关掉客户端/执行器进程重开，脚本层无解',
    SCALE = '界面缩放(0.6~1.6)',
    SCALE_TIP = '只改整体大小，不改控件排列与蓝色主题',
    SCALE_INFO = '右下角四向箭头也可拖动改大小',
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
    LOG_READY = '就绪 | 隐藏键=RightAlt | 范围=0(全图) | 独立值：光环间隔0.15 / 武器射速0.01',
    LOG_START = '真链路全图启动 | 光环间隔 %.2fs | 武器射速 %.4f | 每帧 %d 命中 | 枪配置=%s',
    LOG_STAT = '场上 %d 只 | 5秒 开火 %d / 命中 %d | 枪=%s->%s | 范围=%s | 冷却=%.2f',
    LOG_FIRE_SEEN = '学到真实开火：名=',
    LOG_HIT_SEEN = '真实 GunHit 参数数=',
    LOG_MAP = '学到武器映射：',
    LOG_TOOL = '当前武器：',
    LOG_LEARN = '已模拟一次开火以学习 ',
    LOG_HOOK = '真实链路监听已挂（只学参数、不拦截、排除自发包）',
    LOG_HOOK_FAIL = 'hook 不可用，用静态映射兜底',
    LOG_NO_QTP = '传送队列 API 不可用（执行器不支持 queue_on_teleport）',
    LOG_QUEUED = '自动注入：已排队（一行固定网址，换服/传送生效）',
    LOG_KEEP_OFF = '自动注入：已关闭',
    LOG_GUNFIRE = 'GunFire=',
    LOG_GUNHIT = ' | GunHit=',
    LOG_HOST = '宿主=',
    LOG_SCALE = ' 可缩放框架=',
    LOG_UI = '界面已建立（左侧栏位 / 中文 / 可缩放）',
    LOG_HANDLE = '右下角四向箭头已建立（挂进主框架，随缩放同步）',
    LOG_FLOAT = '手机快捷按钮已建立（深色方块，隐藏主UI时保留）',
    NOTIFY_TITLE = '杀戮光环 V3',
    NOTIFY_OK = '注入成功 | 右ALT 隐藏界面 | 配置已载入',
    NOTIFY_CFG = '配置',
    NOTIFY_RESET = '已恢复默认',
    NOTIFY_KEEP = '自动注入',
    NOTIFY_KEY_REC = '录制快捷键',
    NOTIFY_KEY_GO = '现在按任意键盘按键',
    NOTIFY_KEY_OK = '快捷键已保存',
    DIAG_TITLE = '一键诊断',
    DIAG_BTN = '控制台输出结构信息',
}
-- ---------- 0. 防重复加载 + 传送队列别名（IY 同款）----------
local genv = (type(getgenv) == 'function') and getgenv() or _G
if genv.ZAV3_LOADED and genv.ZAV3_JOBID == game.JobId then return end
genv.ZAV3_LOADED = true
genv.ZAV3_JOBID = game.JobId
local queueteleport = (type(queue_on_teleport) == 'function' and queue_on_teleport)
    or (syn and type(syn.queue_on_teleport) == 'function' and syn.queue_on_teleport)
    or (fluxus and type(fluxus.queue_on_teleport) == 'function' and fluxus.queue_on_teleport)
    or nil
-- ---------- 1. 拉通用UI库 ----------
local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
local okLib, Library = pcall(function()
    return loadstring(game:HttpGet(repo .. 'Library.lua'))()
end)
if not okLib or type(Library) ~= 'table' then
    print('[光环V3] ' .. TXT.LIB_FAIL .. tostring(Library))
    return
end
local ThemeManager, SaveManager
pcall(function() ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))() end)
pcall(function() SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))() end)
print('[光环V3] ' .. TXT.LIB_OK)
-- ---------- 2. 建窗口（格式一字不改）----------
local Window = Library:CreateWindow({
    Title = TXT.NOTIFY_TITLE,
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2,
})
local Tabs = {
    Main = Window:AddTab(TXT.TAB_MAIN),
    Settings = Window:AddTab(TXT.TAB_SET),
}
local Box = Tabs.Main:AddLeftGroupbox(TXT.GBOX_AURA)
local SetBox = Tabs.Settings:AddLeftGroupbox(TXT.GBOX_SET)
local UiBox = Tabs.Settings:AddRightGroupbox(TXT.GBOX_UI)
print('[光环V3] ' .. TXT.WIN_OK)
-- ---------- 3. 配置 + 全量存盘 + 颜色独立文件 ----------
local CFG_FILE = 'ZombieAuraV3_Config.json'
local COLOR_FILE = 'ZombieAuraV3_Colors.json'
local MAIN_FILE = 'ZombieAuraV3.lua'
local Http = game:GetService('HttpService')
local Cfg = {
    enabled = true,
    range = 0,
    auraInterval = 0.15,
    zombieCd = 0,
    hitPerFrame = 4,
    speedOn = true,
    weaponFireRate = 0.01,
    equipOn = false,
    keepAlive = true,
    autoUrl = '',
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
loadOne(CFG_FILE, Cfg, true)
loadOne(COLOR_FILE, Cfg, false)
if not FS_OK then print('[光环V3] 提示：注入器不支持读写文件，配置仅本次有效') end
CfgSave()
local function rgb(t)
    return Color3.fromRGB(tonumber(t[1]) or 30, tonumber(t[2]) or 33, tonumber(t[3]) or 39)
end
-- ---------- 4. 服务 / 游戏对象（全非阻塞）----------
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local WS = game:GetService('Workspace')
local UIS = game:GetService('UserInputService')
local Run = game:GetService('RunService')
local lp = Players.LocalPlayer
local function findRemote(group, leaf)
    local a = RS:FindFirstChild('Remotes')
    local b = a and a:FindFirstChild(group)
    return b and b:FindFirstChild(leaf)
end
local GunFire = findRemote('NetRemotes', 'GunFire')
local GunHit = findRemote('GunRemotes', 'GunHit')
if not GunFire then
    local a = RS:FindFirstChild('Remotes')
    local b = a and a:FindFirstChild('NetRemotes')
    GunFire = b and (b:FindFirstChild('GunFire') or b:FindFirstChild('Fire') or b:FindFirstChild('Shoot'))
end
print('[光环V3] ' .. TXT.LOG_GUNFIRE .. tostring(GunFire and GunFire:GetFullName() or '缺失')
    .. TXT.LOG_GUNHIT .. tostring(GunHit and GunHit:GetFullName() or '缺失'))
local dir, char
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
    for _, k in ipairs({'Id', 'ID', 'ZombieId', 'NpcId', 'cId'}) do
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
local FALLBACK_INTERNAL = 'BloodPistol'
genv.__zNameMap = genv.__zNameMap or { ['血之手枪'] = 'BloodPistol' }
local originOffset = genv.__zOriginOffset or Vector3.new(0, 0, 0)
local function curInternal()
    local n = curToolName()
    if not n then return FALLBACK_INTERNAL end
    if genv.__zNameMap[n] then return genv.__zNameMap[n] end
    if not n:find('[\128-\255]') and n:match('^[%a_][%w_]*$') then return n end
    return FALLBACK_INTERNAL
end
-- ---------- 5. hook：只学游戏自己发的包，排除自发包 ----------
if not genv.__zHookedV9 then
    genv.__zHookedV9 = true
    pcall(function()
        local ncc = newcclosure or (syn and syn.newcclosure) or function(f) return f end
        local ro = setreadonly or (syn and syn.set_readonly) or function() end
        local gm = getnamecallmethod or (syn and syn.getnamecallmethod)
        local mt = getrawmetatable and getrawmetatable(game) or nil
        if not (mt and gm) then
            print('[光环V3] ' .. TXT.LOG_HOOK_FAIL)
            return
        end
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
                                print('[光环V3] ' .. TXT.LOG_MAP .. tn .. ' -> ' .. a[1])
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
                        if not genv.__zFireSeenV9 then
                            genv.__zFireSeenV9 = true
                            print('[光环V3] ' .. TXT.LOG_FIRE_SEEN .. tostring(a[1])
                                .. ' 起点偏移=' .. tostring(originOffset))
                        end
                    elseif self == GunHit and not genv.__zHitSeenV9 then
                        genv.__zHitSeenV9 = true
                        local n = select('#', ...)
                        print('[光环V3] ' .. TXT.LOG_HIT_SEEN .. tostring(n))
                        for i = 1, n do
                            print('[光环V3]   #' .. tostring(i) .. ' ' .. type(a[i]) .. ' ' .. tostring(a[i]))
                        end
                    end
                end
            end
            return old(self, ...)
        end)
        ro(mt, true)
        print('[光环V3] ' .. TXT.LOG_HOOK)
    end)
end
-- ---------- 6. 换枪自动学名 ----------
local lastToolName, lastAutoLearn = nil, 0
local function maybeAutoLearn()
    local tn = curToolName()
    if not tn then return end
    if tn ~= lastToolName then
        lastToolName = tn
        print('[光环V3] ' .. TXT.LOG_TOOL .. tn .. ' -> 内部名：' .. curInternal())
    end
    if genv.__zNameMap[tn] then return end
    if tick() - lastAutoLearn < 3 then return end
    lastAutoLearn = tick()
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
        print('[光环V3] ' .. TXT.LOG_LEARN .. tn)
    end)
end
-- ---------- 7. GunClient 配置（两个独立值之一：武器射速）----------
local GUN = { client = nil }
local function resolveGun()
    local senv = getsenv or get_senv or (syn and syn.getsenv)
    if type(senv) ~= 'function' then return false end
    local ps = lp:FindFirstChild('PlayerScripts')
    if not ps then return false end
    for _, sc in ipairs(ps:GetDescendants()) do
        if sc:IsA('LocalScript') or sc:IsA('Script') then
            local ok, env = pcall(function() return senv(sc) end)
            if ok and type(env) == 'table' then
                local g = (env._G and env._G.GunClient) or env.GunClient
                if type(g) == 'table' and type(g.EquippedConfig) == 'table' then
                    GUN.client = g
                    return true
                end
            end
        end
    end
    return false
end
local function boostGun()
    if not Cfg.speedOn then return end
    if not GUN.client and not resolveGun() then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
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
boostGun()
task.spawn(function()
    while true do
        task.wait()
        pcall(function()
            if not GUN.client then resolveGun() boostGun() return end
            GUN.client.LastFireTime = 0
            if Cfg.speedOn then boostGun() end
        end)
    end
end)
-- ---------- 8. 宿主定位 / UIScale / 四向箭头 / 手机按钮 ----------
local toggleUI, applyScale, applyHiddenState, applyColors
local recordingKey = false
local floatBtn, floatGui, resizeHandle, resizeGui
local UI_KeyLbl, UI_RecBtn, UI_KeepState, UI_State1, UI_State2
local HOST, libScreen = nil, nil
local function findHost()
    local pools = {}
    if type(gethui) == 'function' then pcall(function() pools[#pools + 1] = gethui() end) end
    pcall(function() pools[#pools + 1] = game:GetService('CoreGui') end)
    pcall(function() pools[#pools + 1] = lp:FindFirstChild('PlayerGui') end)
    for _, c in ipairs(pools) do
        if c then
            local ok, kids = pcall(function() return c:GetChildren() end)
            if ok then
                for _, sg in ipairs(kids) do
                    if sg:IsA('ScreenGui') then
                        for _, d in ipairs(sg:GetDescendants()) do
                            if d:IsA('TextLabel') and tostring(d.Text):find(TXT.NOTIFY_TITLE, 1, true) then
                                return c, sg
                            end
                        end
                    end
                end
            end
        end
    end
    return nil, nil
end
HOST, libScreen = findHost()
local scaleObjs = {}
if libScreen then
    pcall(function()
        for _, ch in ipairs(libScreen:GetChildren()) do
            if ch:IsA('Frame') then
                local s = Instance.new('UIScale')
                s.Scale = 1
                s.Parent = ch
                scaleObjs[#scaleObjs + 1] = s
            end
        end
    end)
end
print('[光环V3] ' .. TXT.LOG_HOST .. tostring(HOST and HOST.Name or '未知') .. TXT.LOG_SCALE .. tostring(#scaleObjs))
applyScale = function()
    local v = math.max(0.6, math.min(1.6, Cfg.uiScale or 1))
    Cfg.uiScale = v
    for _, s in ipairs(scaleObjs) do pcall(function() s.Scale = v end) end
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
pcall(applyScale)
-- ---------- 8.1 右下角四向箭头（挂进主框架内部，随 UIScale 同步）----------
if libScreen then
    pcall(function()
        local mainFrame = nil
        for _, ch in ipairs(libScreen:GetChildren()) do
            if ch:IsA('Frame') then mainFrame = ch break end
        end
        if mainFrame then
            resizeHandle = Instance.new('TextButton')
            resizeHandle.Name = '缩放手柄'
            resizeHandle.Size = UDim2.new(0, 26, 0, 26)
            resizeHandle.Position = UDim2.new(1, -26, 1, -26)
            resizeHandle.AnchorPoint = Vector2.new(1, 1)
            resizeHandle.BackgroundColor3 = rgb(Cfg.colors.bg)
            resizeHandle.BorderColor3 = rgb(Cfg.colors.line)
            resizeHandle.BorderSizePixel = 2
            resizeHandle.Text = '↔↕'
            resizeHandle.TextColor3 = rgb(Cfg.colors.text)
            resizeHandle.Font = Enum.Font.Code
            resizeHandle.TextSize = 12
            resizeHandle.ZIndex = 60
            resizeHandle.Parent = mainFrame
            local rz, r0, s0 = false, nil, nil
            resizeHandle.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then
                    rz = true r0 = i.Position s0 = Cfg.uiScale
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
                    rz = false CfgSave()
                end
            end)
            print('[光环V3] ' .. TXT.LOG_HANDLE)
        end
    end)
end
-- ---------- 8.2 手机快捷按钮（固定46x46，永不隐藏）----------
if HOST then
    pcall(function()
        floatGui = Instance.new('ScreenGui')
        floatGui.Name = '杀戮光环_手机按钮'
        floatGui.ResetOnSpawn = false
        floatGui.DisplayOrder = 10001
        floatGui.IgnoreGuiInset = true
        floatGui.Enabled = true
        floatGui.Parent = HOST
        floatBtn = Instance.new('TextButton')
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
                fd = true mv = false d0 = i.Position p0 = floatBtn.Position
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
                    toggleUI()
                end
            end
        end)
        print('[光环V3] ' .. TXT.LOG_FLOAT)
    end)
end
pcall(applyColors)
print('[光环V3] ' .. TXT.LOG_UI)
-- ---------- 9. 控件辅助 ----------
local function notify(s, d)
    s = tostring(s)
    local ok = pcall(function() Library:Notify(s, d or 3) end)
    if not ok then pcall(function() Library:Notify(s) end) end
end
local function setLabel(o, t)
    if not o then return end
    pcall(function() o:Set(t) end)
    pcall(function() o.Text = t end)
end
local function tryAdd(tag, fn)
    local ok, err = pcall(fn)
    if not ok then print('[光环V3] 控件跳过 [' .. tag .. ']：' .. tostring(err)) end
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
-- ---------- 9.1 光环页：总开关 + 从属设置 ----------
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
        Callback = function(v)
            Cfg.speedOn = v CfgSave()
            if v then pcall(boostGun) end
        end,
    })
end)
addNum(Box, 'WeaponFireRate', {
    Text = TXT.WFR, Default = Cfg.weaponFireRate, Min = 0.001, Max = 1, Rounding = 3,
    Tooltip = TXT.WFR_TIP,
    Callback = function(v) Cfg.weaponFireRate = v CfgSave() pcall(boostGun) end,
}, 'weaponFireRate')
tryAdd('自动装备开关', function()
    Box:AddToggle('EquipOn', {
        Text = TXT.SW_EQUIP, Default = Cfg.equipOn, Tooltip = TXT.SW_EQUIP_TIP,
        Callback = function(v) Cfg.equipOn = v CfgSave() end,
    })
end)
-- ---------- 9.2 设置页左：自动注入（IY 6.5 同款）----------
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
    if ok then print('[光环V3] ' .. TXT.LOG_QUEUED .. ' | ' .. oneLine()) end
    return ok
end
local function applyKeep()
    if Cfg.keepAlive then
        enqueue()
    else
        print('[光环V3] ' .. TXT.LOG_KEEP_OFF)
    end
    setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
end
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
if not queueteleport then print('[光环V3] ' .. TXT.LOG_NO_QTP) end
applyKeep()
pcall(function()
    lp.OnTeleport:Connect(function(state)
        if Cfg.keepAlive and not teleportCheck and queueteleport then
            teleportCheck = true
            enqueue()
        end
    end)
end)
-- ---------- 9.3 设置页右：界面 ----------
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
        Callback = function(v) Cfg.hideHandle = v CfgSave() end,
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
            Cfg.equipOn, Cfg.keepAlive, Cfg.autoUrl = false, true, ''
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
            pcall(function() if floatBtn then floatBtn.Visible = true end end)
            notify(TXT.RESET_OK, 3)
        end,
    })
end)
tryAdd('诊断按钮', function()
    UiBox:AddButton({
        Text = TXT.DIAG_BTN,
        Func = function()
            print('[光环V3] === 诊断 ===')
            print('[光环V3] GunFire=' .. tostring(GunFire and GunFire:GetFullName() or '缺失')
                .. ' GunHit=' .. tostring(GunHit and GunHit:GetFullName() or '缺失'))
            print('[光环V3] 队列=' .. tostring(queueteleport ~= nil)
                .. ' 枪配置=' .. tostring(GUN.client ~= nil)
                .. ' 当前枪=' .. tostring(curToolName()) .. '->' .. curInternal())
            print('[光环V3] 光环间隔=' .. Cfg.auraInterval .. ' 武器射速=' .. Cfg.weaponFireRate
                .. ' 范围=' .. Cfg.range .. ' 冷却=' .. Cfg.zombieCd)
            notify(TXT.DIAG_TITLE .. ' 已输出到控制台', 3)
        end,
    })
end)
tryAdd('状态行1', function() UI_State1 = UiBox:AddLabel(TXT.ST1) end)
tryAdd('状态行2', function() UI_State2 = UiBox:AddLabel(TXT.ST2) end)
-- ---------- 10. 隐藏界面（默认只右ALT，可录制）----------
local uiHidden = false
applyHiddenState = function()
    pcall(function()
        if Cfg.hideHandle then
            if resizeHandle then resizeHandle.Visible = not uiHidden end
            UIS.MouseIconEnabled = not uiHidden
        else
            if resizeHandle then resizeHandle.Visible = true end
            UIS.MouseIconEnabled = true
        end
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
    if want and k == want then toggleUI() return end
    if gp then return end
end)
task.spawn(function()
    while true do
        task.wait(0.25)
        if uiHidden then pcall(applyHiddenState) end
    end
end)
-- ---------- 11. 自动装备所有武器（强行，不切换）----------
local equipConns = {}
local function forceEquipAll()
    local c = char or lp.Character
    local bp = lp:FindFirstChildOfClass('Backpack')
    if not c then return 0 end
    local n = 0
    local function grab(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA('Tool') then
                if t.Parent ~= c then pcall(function() t.Parent = c end) end
                n = n + 1
            end
        end
    end
    grab(c)
    grab(bp)
    return n
end
local function bindEquipHeal()
    for _, x in ipairs(equipConns) do pcall(function() x:Disconnect() end) end
    equipConns = {}
    local c = char or lp.Character
    local bp = lp:FindFirstChildOfClass('Backpack')
    pcall(function()
        if c then
            equipConns[#equipConns + 1] = c.ChildRemoved:Connect(function(o)
                if Cfg.equipOn and o:IsA('Tool') then
                    task.delay(0.05, function() pcall(function() o.Parent = (char or lp.Character) end) end)
                end
            end)
        end
        if bp then
            equipConns[#equipConns + 1] = bp.ChildAdded:Connect(function(o)
                if Cfg.equipOn and o:IsA('Tool') then
                    task.delay(0.05, function() pcall(function() o.Parent = (char or lp.Character) end) end)
                end
            end)
        end
    end)
end
lp.CharacterAdded:Connect(function(c)
    char = c
    task.delay(0.3, bindEquipHeal)
end)
bindEquipHeal()
task.spawn(function()
    while true do
        task.wait(1)
        if Cfg.equipOn then
            local n = forceEquipAll()
            print('[光环V3] 自动装备：本秒挂到角色 ' .. tostring(n) .. ' 把')
        end
    end
end)
-- ---------- 12. v8 核心：真链路杀戮光环 ----------
-- ★ 每批只发 1 个 GunFire（方向=真实相机朝向，绝不指向僵尸）
-- ★ GunHit 分帧发，第一参=Tool.Name，第三参=僵尸位置
-- ★ 本轮加：范围过滤 + 同一僵尸冷却 + 两个独立值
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
local cd, queue, qHead, acc = {}, {}, 1, 0
local statHit, statFire, statT, lastClean = 0, 0, tick(), tick()
Run.Heartbeat:Connect(function(dt)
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
        -- ★ 每批 1 发合法开火：方向恒为真实朝向（v8 修定住的核心）
        if GunFire then
            genv.__zSelf = true
            pcall(function()
                GunFire:FireServer(curInternal(), hr.CFrame.Position + originOffset, realDir())
            end)
            genv.__zSelf = false
            statFire = statFire + 1
        end
        local now = tick()
        for _, z in ipairs(dir:GetChildren()) do
            local zr, id = rootOf(z), zid(z)
            if zr and id then
                -- ★ 新增：同一僵尸重复攻击冷却
                if Cfg.zombieCd > 0 and cd[id] and (now - cd[id]) < Cfg.zombieCd then continue end
                -- ★ 新增：范围（0 = 全图，不过滤）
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
    -- ★ 分帧发 GunHit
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
            statHit = statHit + 1
        end
    else
        qHead = #queue + 1
    end
    if qHead > #queue and #queue > 0 then queue, qHead = {}, 1 end
    local now = tick()
    if now - statT > 5 then
        print(string.format('[光环V3] ' .. TXT.LOG_STAT,
            dir and #dir:GetChildren() or 0, statFire, statHit,
            tostring(curToolName()), curInternal(),
            Cfg.range == 0 and '全图' or tostring(Cfg.range), Cfg.zombieCd or 0))
        setLabel(UI_State1, '远程：' .. ((GunFire and GunHit) and '已连接' or '等待')
            .. '　目录：' .. (dir and '已连接' or '等待'))
        setLabel(UI_State2, '僵尸：' .. tostring(dir and #dir:GetChildren() or 0)
            .. '　本轮命中：' .. tostring(statHit))
        statHit, statFire, statT = 0, 0, now
    end
end)
-- ---------- 13. 收尾 ----------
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
print(string.format('[光环V3] ' .. TXT.LOG_START,
    Cfg.auraInterval, Cfg.weaponFireRate, Cfg.hitPerFrame,
    GUN.client and '已接管' or '未接管'))
notify(TXT.NOTIFY_OK, 6)
print('[光环V3] ' .. TXT.LOG_READY)
print('[光环V3] 自动注入=' .. tostring(Cfg.keepAlive) .. ' | ' .. keepState()
    .. ' | ' .. oneLine())
