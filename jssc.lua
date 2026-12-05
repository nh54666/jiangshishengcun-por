-- ============================================================
--  杀戮光环 V3  ·  带UI完整版 v11
--  ★ 本轮修复 / 新增清单
--    1. 缩放方块仍不在主UI右下角：v10 用「独立 ScreenGui + 每帧
--       AbsolutePosition 计算」，但窗口刚建时 AbsoluteSize=0 -> clamp 到(0,0)
--       左上角；且找到的「最大 Frame」常是全屏容器不是窗口本体。
--       v11 改成：找含标题 TextLabel 的【最近合格祖先 Frame】= winFrame，
--       手柄直接 Parent=winFrame，Position=UDim2.new(1,-26,1,-26)+
--       AnchorPoint(1,1)。scale 相对父级，必然在右下角，与 AbsoluteSize 无关；
--       UIScale 挂 winFrame，手柄触发范围随缩放自动同步。删掉每帧坐标循环，
--       改每 1 秒只检查 Parent 是否被清并重挂。
--    2. 退出到 Roblox 主界面再进不自动：这是硬边界。OnTeleport+queue 只在
--       同进程内传送生效（你已验证换服可用）。退出 experience = 新客户端实例，
--       旧进程队列全灭，任何 Luau 都做不到。v11 补第二通道：写一行
--       loadstring(HttpGet(固定URL)) 到 autoexec 文件，并明确提示必须把
--       【这一行】放进执行器「自动执行列表」（和 luarmor 那行同一个位置）。
--    3. 武器攻击速度改不了：v10 的 resolveGun 只在 3 秒加载里异步跑一次，
--       PlayerScripts 未就绪就永远 GUN.client=nil -> boostGun 直接 return。
--       v11 加 resolveGunNow 同步兜底 + speedOn 循环每秒重试 + 滑条改动
--       立即重写 FireRate + 「强制重新接管」按钮 + 状态栏显示已/未接管。
--    4. 每帧命中上限 Max 8 -> 100（主循环不夹 8）。
--    5. 自动装备改成「最后一个武器」：删掉伤害评估整段（也减轻大厅加载），
--       GetChildren 顺序最后一个 Tool，一次 EquipTool，不再全部挂角色。
--    6. 新增第三个栏目「自动瞄准」：自动把角色面向最近僵尸（只改朝向不改
--       位置）、映射攻击键持续开火；没有僵尸也持续攻击。抽出统一 fireDir()，
--       光环与持续攻击共用同一方向，避免服务端方向一致性校验判异常。
--    7. 浮动小方块文字「光环」->「攻击」；自动瞄准内控件名「持续攻击」。
--  ★ 保留：v8 真链路核心、蓝色 Linoria 原版格式、3 秒渐进加载、全静默
--    （print/warn 0 处）、中文文案前置 TXT、零空行、范围/冷却/两个独立值、
--    隐藏键右ALT可录、隐藏时手柄+系统光标收起、颜色独立存盘。
-- ============================================================
-- ---------- 头部：全部中文文案前置 ----------
local TXT = {
    LIB_FAIL = '× 界面库拉取失败：',
    LIB_OK = '界面库已载入（保留默认蓝色主题）',
    WIN_OK = '窗口已建立（三个栏位 / 蓝色）',
    TAB_MAIN = '光环',
    TAB_AIM = '自动瞄准',
    TAB_SET = '设置',
    GBOX_AURA = '杀戮光环',
    GBOX_AIM = '自动瞄准',
    GBOX_AIM_STATE = '瞄准状态',
    GBOX_SET = '参数设置',
    GBOX_UI = '界面',
    SW_AURA = '杀戮光环总开关',
    SW_AURA_TIP = '关掉只保留界面，不攻击',
    RANGE = '范围(0=全图，上限1000)',
    RANGE_TIP = '0 = 全图；填数字只打该半径内',
    AURA_IV = '光环间隔(秒)',
    AURA_IV_TIP = '★ 独立值1：只控制杀戮光环批次发包频率',
    ZCD = '同僵尸冷却(秒)',
    ZCD_TIP = '同一只僵尸两次攻击的最小间隔，0 = 不限制',
    HPF = '每帧命中上限(最高100)',
    HPF_TIP = '分帧发送；拉到 100 杀得最快但更容易触发服务端位置校验，定住就往回调',
    SW_SPEED = '改武器攻击速度',
    SW_SPEED_TIP = '开=写 EquippedConfig 并归零 LastFireTime；关=把武器数值调回原样',
    SPEED_MOD = '武器数值：已改写',
    SPEED_REST = '武器数值：已还原',
    GUN_OK = '枪配置：已接管',
    GUN_NO = '枪配置：未接管（点下面按钮重试）',
    GUN_RETRY = '强制重新接管武器',
    GUN_RETRY_TIP = '换枪 / 大厅刚进没扫到时点一下，同步重扫 PlayerScripts',
    WFR = '武器射速(FireRate)',
    WFR_TIP = '★ 独立值2：只写 EquippedConfig.FireRate，与光环间隔互不影响',
    SW_EQUIP = '自动装备最后一个武器',
    SW_EQUIP_TIP = '每 1 秒只装备武器列表里最后那一把，不再全部同时挂角色',
    LAST_OVERRIDE = '指定武器名(留空=最后一个)',
    LAST_OVERRIDE_TIP = '填了强制装备这把；留空自动取最后一个',
    LAST_NOW = '当前武器：',
    SW_AIM = '自动瞄准',
    SW_AIM_TIP = '自动把角色面向离自己最近的僵尸（只改朝向，不改位置）',
    SW_AIM_FIRE = '持续攻击',
    SW_AIM_FIRE_TIP = '映射攻击键：按间隔持续发一次合法开火；没有僵尸也照常攻击',
    AIM_IV = '攻击间隔(秒)',
    AIM_IV_TIP = '持续开火的间隔；别低于 0.08',
    AIM_RANGE = '瞄准范围(0=全图找最近)',
    AIM_RANGE_TIP = '0 = 全图里找最近一只；填数字只在该半径内找',
    SW_AIM_MOUSE = '改用模拟左键',
    SW_AIM_MOUSE_TIP = '默认发真链路 GunFire 更稳；开启后改按鼠标左键（部分执行器不支持）',
    AIM_ST1 = '目标：无',
    AIM_ST2 = '朝向：跟随相机',
    AIM_INFO1 = '有僵尸：转向最近一只并让开火方向跟着它',
    AIM_INFO2 = '没僵尸：不转向，但仍按间隔持续攻击',
    SW_KEEP = '自动注入(换服/传送后重跑)',
    SW_KEEP_TIP = 'Infinite Yield 6.5 同款：OnTeleport 排一行固定网址 loadstring',
    SW_AE = '写入自动执行入口文件',
    SW_AE_TIP = '额外写一行固定网址到 autoexec 目录，供执行器每次进游戏重跑',
    URL = '固定脚本网址',
    URL_TIP = '默认你的 GitHub raw 链接；换服后由执行器重新 HttpGet 最新版',
    KEEP_STATE = '状态：',
    KEEP_REQUEUE = '立即重新排队',
    AE_COPY = '复制入口到剪贴板',
    KEEP_INFO1 = '服务器内换服：已验证可用（OnTeleport 队列）',
    KEEP_INFO2 = '退出到 Roblox 主界面再进：队列随旧进程销毁，脚本层无解',
    KEEP_INFO3 = '必须把【这一行】放进执行器自动执行列表（和 luarmor 同一位置）',
    KEEP_INFO4 = 'luarmor 下载的是缓存文件，不是 autoexec；但那行仍靠执行器重跑',
    KEEP_INFO5 = '请先把本文件上传到你 Git 仓库的 jssc.lua 路径',
    SCALE = '界面缩放(0.6~1.6)',
    SCALE_TIP = '只改整体大小，不改控件排列与蓝色主题',
    SCALE_INFO = '右下角深色小方块可拖动改大小，已挂进主窗口内部',
    KEY_LBL = '隐藏键：',
    KEY_REC = '点击录制新快捷键',
    KEY_RECING = '请按任意键…',
    KEY_INFO = '左ALT已移除，默认只右ALT',
    KEY_SAVED = '快捷键已保存',
    KEY_SAVE_TIP = '隐藏界面 = ',
    SW_FLOAT = '手机快捷按钮(可拖动)',
    SW_FLOAT_TIP = '点一下显示/隐藏主界面；隐藏主UI时它不会隐藏',
    FLOAT_TXT = '攻击',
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
    NOTIFY_COPY_OK = '入口已复制，请粘进执行器自动执行列表',
    NOTIFY_COPY_FAIL = '当前执行器不支持剪贴板，请手动复制设置页那行网址',
    NOTIFY_GUN_OK = '武器已重新接管，速度可改了',
    NOTIFY_GUN_NO = '仍未找到 GunClient，请进游戏后再点一次',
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
local AE_FILE = 'autoexec/ZAV3_AutoExec.lua'
local STEP_WAIT = 0.5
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
-- ---------- 配置 ----------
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
    lastWeapon = '',
    aimOn = true,
    aimFire = true,
    aimInterval = 0.15,
    aimRange = 0,
    aimMouse = false,
    keepAlive = true,
    writeAE = true,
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
if (Cfg.cfgVer or 0) < 11 then
    Cfg.cfgVer = 11
    Cfg.autoUrl = DEFAULT_URL
    Cfg.lastWeapon = ''
end
CfgSave()
local function rgb(t)
    return Color3.fromRGB(tonumber(t[1]) or 30, tonumber(t[2]) or 33, tonumber(t[3]) or 39)
end
-- ---------- 共享前向声明 ----------
local Library, ThemeManager, SaveManager, Window, Tabs, Box, AimBox, AimStateBox, SetBox, UiBox
local HOST, libScreen, winFrame, scaleObj
local resizeHandle, floatGui, floatBtn
local splashGui, splashLbl
local UI_KeyLbl, UI_RecBtn, UI_KeepState, UI_State1, UI_State2
local UI_SpeedLbl, UI_GunLbl, UI_LastLbl, UI_AimSt1, UI_AimSt2
local toggleUI, applyScale, applyColors, applyHiddenState, setLabel, notify
local recordingKey, uiHidden = false, false
local dir, char, GunFire, GunHit
local GUN = { client = nil }
local savedCfg = nil
local aimTarget = nil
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
local function curChar()
    return char or lp.Character
end
local function curTool()
    local c = curChar()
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
local function myRoot()
    local c = curChar()
    return c and c:FindFirstChild('HumanoidRootPart') or nil
end
-- ★ 统一开火方向：自动瞄准开着且有目标 -> 指向目标（与角色已转的朝向一致）；
--   否则取相机/角色朝向的 XZ 单位向量。光环与持续攻击共用，方向不自相矛盾。
local function fireDir()
    if Cfg.aimOn and aimTarget then
        local hr = myRoot()
        if hr then
            local d = aimTarget - hr.Position
            local h = Vector3.new(d.X, 0, d.Z)
            if h.Magnitude > 1e-4 then return h.Unit end
        end
    end
    local cam = workspace.CurrentCamera
    local v = cam and cam.CFrame.LookVector or nil
    if not v then
        local hr = myRoot()
        v = hr and hr.CFrame.LookVector or Vector3.new(0, 0, -1)
    end
    local h = Vector3.new(v.X, 0, v.Z)
    if h.Magnitude < 1e-4 then return Vector3.new(0, 0, -1) end
    return h.Unit
end
local function nearestZombie()
    if not dir then return nil end
    local hr = myRoot()
    if not hr then return nil end
    local best, bd = nil, math.huge
    for _, z in ipairs(dir:GetChildren()) do
        local zr = rootOf(z)
        if zr then
            local d = (zr.Position - hr.Position).Magnitude
            if Cfg.aimRange > 0 and d > Cfg.aimRange then continue end
            if d < bd then best, bd = zr.Position, d end
        end
    end
    return best
end
-- ---------- 自动装备：最后一个武器 ----------
local function allTools()
    local c = curChar()
    local bp = lp:FindFirstChildOfClass('Backpack')
    local list = {}
    local function grab(cont)
        if not cont then return end
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA('Tool') then list[#list + 1] = t end
        end
    end
    grab(bp)
    grab(c)
    return list
end
local function pickLastTool()
    local list = allTools()
    if Cfg.lastWeapon ~= '' then
        for i = #list, 1, -1 do
            if list[i].Name == Cfg.lastWeapon or list[i].Name:find(Cfg.lastWeapon, 1, true) then
                return list[i]
            end
        end
    end
    return list[#list] or nil
end
-- ---------- GunClient：快照 / 改写 / 还原 / 强制接管 ----------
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
    if not GUN.client or not savedCfg then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    for _, k in ipairs(BOOST_KEYS) do
        if savedCfg[k] == nil then cfg[k] = nil else cfg[k] = savedCfg[k] end
    end
    for k, v in pairs(savedCfg) do cfg[k] = v end
end
-- ★ 同步兜底：不再依赖 3 秒加载里那一次异步扫描
local function resolveGunNow()
    local senv = getsenv or get_senv or (syn and syn.getsenv)
    if type(senv) ~= 'function' then return false end
    local ps = lp:FindFirstChild('PlayerScripts')
    if not ps then return false end
    local list = {}
    pcall(function() list = ps:GetDescendants() end)
    local n = 0
    for _, sc in ipairs(list) do
        if sc:IsA('LocalScript') or sc:IsA('Script') then
            local ok, env = pcall(function() return senv(sc) end)
            if ok and type(env) == 'table' then
                local g = (env._G and env._G.GunClient) or env.GunClient
                if type(g) == 'table' and type(g.EquippedConfig) == 'table' then
                    GUN.client = g
                    snapshotCfg()
                    return true
                end
            end
            n = n + 1
            if n >= 60 then break end
        end
    end
    return false
end
local function refreshGunLabel()
    setLabel(UI_GunLbl, GUN.client and TXT.GUN_OK or TXT.GUN_NO)
end
local function setSpeed(v)
    Cfg.speedOn = v
    CfgSave()
    if v then
        pcall(function()
            if not GUN.client then resolveGunNow() end
            snapshotCfg()
            boostGun()
        end)
        setLabel(UI_SpeedLbl, TXT.SPEED_MOD)
        refreshGunLabel()
    else
        pcall(restoreGun)
        setLabel(UI_SpeedLbl, TXT.SPEED_REST)
    end
end
-- ---------- 自动注入（IY 6.5 源码 6577-6583 行同款 + 第二通道）----------
local function oneLine()
    if Cfg.autoUrl ~= '' then
        return "loadstring(game:HttpGet('" .. Cfg.autoUrl .. "'))()"
    end
    return "loadstring(readfile('" .. MAIN_FILE .. "'))()"
end
local function writeAutoExec()
    if not FS_OK or not Cfg.writeAE then return false end
    pcall(function()
        if type(makefolder) == 'function' and type(isfolder) == 'function' then
            if not isfolder('autoexec') then makefolder('autoexec') end
        end
    end)
    return (pcall(function() writefile(AE_FILE, oneLine() .. '\n') end))
end
local function keepState()
    if not queueteleport then return '不支持传送队列' end
    return Cfg.keepAlive and '已开启（换服可用）' or '已关闭'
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
    writeAutoExec()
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
local function addNum(box, idx, opts, key, onChanged)
    local o = {}
    for k, v in pairs(opts) do o[k] = v end
    local oldCb = o.Callback
    o.Callback = function(v)
        Cfg[key] = v
        CfgSave()
        if oldCb then oldCb(v) end
        if onChanged then onChanged(v) end
    end
    local made = tryAdd(idx, function() box:AddSlider(idx, o) end)
    if made then return end
    tryAdd(idx .. '(降级)', function()
        box:AddInput(idx, {
            Text = o.Text, Default = tostring(o.Default), Numeric = true,
            Finished = true, Tooltip = o.Tooltip,
            Callback = function(v)
                local n = tonumber(v)
                if n then
                    if o.Min then n = math.max(o.Min, n) end
                    if o.Max then n = math.min(o.Max, n) end
                    Cfg[key] = n CfgSave()
                    if oldCb then oldCb(n) end
                    if onChanged then onChanged(n) end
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
-- ---------- 宿主定位：含标题 TextLabel 的最近合格祖先 Frame ----------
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
                        local titleLbl = nil
                        pcall(function()
                            for _, d in ipairs(sg:GetDescendants()) do
                                if d:IsA('TextLabel') and tostring(d.Text):find(TXT.NOTIFY_TITLE, 1, true) then
                                    titleLbl = d
                                    break
                                end
                            end
                        end)
                        if titleLbl then
                            -- 向上找第一个「像窗口本体」的 Frame：有实际像素宽度
                            local p = titleLbl.Parent
                            while p and p ~= sg do
                                if p:IsA('Frame') then
                                    local w = p.Size.X.Offset
                                    local h = p.Size.Y.Offset
                                    if w >= 200 or (p.Size.X.Scale >= 0.2 and p.AbsoluteSize.X >= 200) or h >= 150 then
                                        return c, sg, p
                                    end
                                end
                                p = p.Parent
                            end
                            -- 兜底：ScreenGui 下最大的 Frame
                            local best, ba = nil, -1
                            pcall(function()
                                for _, f in ipairs(sg:GetChildren()) do
                                    if f:IsA('Frame') then
                                        local a = f.AbsoluteSize.X * f.AbsoluteSize.Y
                                        if a > ba then ba, best = a, f end
                                    end
                                end
                            end)
                            return c, sg, best
                        end
                    end
                end
            end
        end
    end
    return nil, nil, nil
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
-- ---------- ★ 右下角四向箭头：直接挂进 winFrame 内部 ----------
local function buildHandle()
    if not winFrame then return end
    pcall(function()
        resizeHandle = Instance.new('TextButton')
        resizeHandle.Name = '缩放手柄'
        resizeHandle.Size = UDim2.new(0, 26, 0, 26)
        resizeHandle.AnchorPoint = Vector2.new(1, 1)
        resizeHandle.Position = UDim2.new(1, -6, 1, -6)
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
        resizeHandle.Parent = winFrame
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
-- 每 1 秒只检查是否被摘除（不再每帧算坐标）
local function startHandleGuard()
    task.spawn(function()
        while true do
            task.wait(1)
            if resizeHandle and winFrame and winFrame.Parent then
                if resizeHandle.Parent ~= winFrame then
                    pcall(function() resizeHandle.Parent = winFrame end)
                end
                pcall(function()
                    resizeHandle.AnchorPoint = Vector2.new(1, 1)
                    resizeHandle.Position = UDim2.new(1, -6, 1, -6)
                end)
            end
        end
    end)
end
-- ---------- 手机快捷按钮（文字「攻击」，固定 46x46，永不隐藏）----------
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
        floatBtn.Text = TXT.FLOAT_TXT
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
    -- ===== 光环栏目 =====
    tryAdd('光环总开关', function()
        Box:AddToggle('Enabled', {
            Text = TXT.SW_AURA, Default = Cfg.enabled, Tooltip = TXT.SW_AURA_TIP,
            Callback = function(v) Cfg.enabled = v CfgSave() end,
        })
    end)
    addNum(Box, 'Range', {
        Text = TXT.RANGE, Default = Cfg.range, Min = 0, Max = 1000, Rounding = 0,
        Tooltip = TXT.RANGE_TIP,
    }, 'range')
    addNum(Box, 'AuraInterval', {
        Text = TXT.AURA_IV, Default = Cfg.auraInterval, Min = 0.05, Max = 1, Rounding = 2,
        Tooltip = TXT.AURA_IV_TIP,
    }, 'auraInterval')
    addNum(Box, 'ZombieCd', {
        Text = TXT.ZCD, Default = Cfg.zombieCd, Min = 0, Max = 2, Rounding = 2,
        Tooltip = TXT.ZCD_TIP,
    }, 'zombieCd')
    addNum(Box, 'HitPerFrame', {
        Text = TXT.HPF, Default = Cfg.hitPerFrame, Min = 1, Max = 100, Rounding = 0,
        Tooltip = TXT.HPF_TIP,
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
    tryAdd('枪配置状态', function()
        UI_GunLbl = Box:AddLabel(GUN.client and TXT.GUN_OK or TXT.GUN_NO)
    end)
    tryAdd('强制接管按钮', function()
        Box:AddButton({
            Text = TXT.GUN_RETRY, Tooltip = TXT.GUN_RETRY_TIP,
            Func = function()
                local ok = false
                pcall(function() ok = resolveGunNow() end)
                if ok then
                    pcall(function() snapshotCfg() if Cfg.speedOn then boostGun() end end)
                    notify(TXT.NOTIFY_GUN_OK, 3)
                else
                    notify(TXT.NOTIFY_GUN_NO, 3)
                end
                refreshGunLabel()
            end,
        })
    end)
    addNum(Box, 'WeaponFireRate', {
        Text = TXT.WFR, Default = Cfg.weaponFireRate, Min = 0.001, Max = 1, Rounding = 3,
        Tooltip = TXT.WFR_TIP,
    }, 'weaponFireRate', function()
        if Cfg.speedOn then
            pcall(function()
                if not GUN.client then resolveGunNow() end
                boostGun()
            end)
            refreshGunLabel()
        end
    end)
    tryAdd('自动装备开关', function()
        Box:AddToggle('EquipOn', {
            Text = TXT.SW_EQUIP, Default = Cfg.equipOn, Tooltip = TXT.SW_EQUIP_TIP,
            Callback = function(v) Cfg.equipOn = v CfgSave() end,
        })
    end)
    tryAdd('指定武器名', function()
        Box:AddInput('LastWeapon', {
            Text = TXT.LAST_OVERRIDE, Default = Cfg.lastWeapon, Numeric = false, Finished = true,
            Tooltip = TXT.LAST_OVERRIDE_TIP,
            Callback = function(v) Cfg.lastWeapon = v CfgSave() end,
        })
    end)
    tryAdd('当前武器状态', function()
        UI_LastLbl = Box:AddLabel(TXT.LAST_NOW .. '检测中')
    end)
    -- ===== 自动瞄准栏目 =====
    tryAdd('自动瞄准开关', function()
        AimBox:AddToggle('AimOn', {
            Text = TXT.SW_AIM, Default = Cfg.aimOn, Tooltip = TXT.SW_AIM_TIP,
            Callback = function(v)
                Cfg.aimOn = v CfgSave()
                if not v then aimTarget = nil end
            end,
        })
    end)
    tryAdd('持续攻击开关', function()
        AimBox:AddToggle('AimFire', {
            Text = TXT.SW_AIM_FIRE, Default = Cfg.aimFire, Tooltip = TXT.SW_AIM_FIRE_TIP,
            Callback = function(v) Cfg.aimFire = v CfgSave() end,
        })
    end)
    addNum(AimBox, 'AimInterval', {
        Text = TXT.AIM_IV, Default = Cfg.aimInterval, Min = 0.08, Max = 2, Rounding = 2,
        Tooltip = TXT.AIM_IV_TIP,
    }, 'aimInterval')
    addNum(AimBox, 'AimRange', {
        Text = TXT.AIM_RANGE, Default = Cfg.aimRange, Min = 0, Max = 1000, Rounding = 0,
        Tooltip = TXT.AIM_RANGE_TIP,
    }, 'aimRange')
    tryAdd('模拟左键开关', function()
        AimBox:AddToggle('AimMouse', {
            Text = TXT.SW_AIM_MOUSE, Default = Cfg.aimMouse, Tooltip = TXT.SW_AIM_MOUSE_TIP,
            Callback = function(v) Cfg.aimMouse = v CfgSave() end,
        })
    end)
    tryAdd('瞄准说明1', function() AimBox:AddLabel(TXT.AIM_INFO1) end)
    tryAdd('瞄准说明2', function() AimBox:AddLabel(TXT.AIM_INFO2) end)
    tryAdd('瞄准状态1', function() UI_AimSt1 = AimStateBox:AddLabel(TXT.AIM_ST1) end)
    tryAdd('瞄准状态2', function() UI_AimSt2 = AimStateBox:AddLabel(TXT.AIM_ST2) end)
    -- ===== 设置页左：自动注入 =====
    tryAdd('自动注入开关', function()
        SetBox:AddToggle('KeepAlive', {
            Text = TXT.SW_KEEP, Default = Cfg.keepAlive, Tooltip = TXT.SW_KEEP_TIP,
            Callback = function(v) Cfg.keepAlive = v CfgSave() applyKeep() end,
        })
    end)
    tryAdd('入口文件开关', function()
        SetBox:AddToggle('WriteAE', {
            Text = TXT.SW_AE, Default = Cfg.writeAE, Tooltip = TXT.SW_AE_TIP,
            Callback = function(v) Cfg.writeAE = v CfgSave() applyKeep() end,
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
    tryAdd('复制入口', function()
        SetBox:AddButton({
            Text = TXT.AE_COPY,
            Func = function()
                local ok = false
                pcall(function()
                    if type(setclipboard) == 'function' then
                        setclipboard(oneLine())
                        ok = true
                    elseif toclipboard then
                        toclipboard(oneLine())
                        ok = true
                    end
                end)
                notify(ok and TXT.NOTIFY_COPY_OK or TXT.NOTIFY_COPY_FAIL, 4)
            end,
        })
    end)
    -- ===== 设置页右：界面 =====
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
                Cfg.equipOn, Cfg.lastWeapon = false, ''
                Cfg.aimOn, Cfg.aimFire, Cfg.aimInterval = true, true, 0.15
                Cfg.aimRange, Cfg.aimMouse = 0, false
                Cfg.keepAlive, Cfg.writeAE, Cfg.autoUrl = true, true, DEFAULT_URL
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
                        if Toggles.AimOn then Toggles.AimOn:SetValue(true) end
                        if Toggles.AimFire then Toggles.AimFire:SetValue(true) end
                        if Toggles.AimMouse then Toggles.AimMouse:SetValue(false) end
                        if Toggles.KeepAlive then Toggles.KeepAlive:SetValue(true) end
                        if Toggles.WriteAE then Toggles.WriteAE:SetValue(true) end
                        if Toggles.FloatOn then Toggles.FloatOn:SetValue(true) end
                        if Toggles.HideHandle then Toggles.HideHandle:SetValue(true) end
                    end
                    if Options then
                        if Options.Range then Options.Range:SetValue(0) end
                        if Options.AuraInterval then Options.AuraInterval:SetValue(0.15) end
                        if Options.ZombieCd then Options.ZombieCd:SetValue(0) end
                        if Options.HitPerFrame then Options.HitPerFrame:SetValue(4) end
                        if Options.WeaponFireRate then Options.WeaponFireRate:SetValue(0.01) end
                        if Options.AimInterval then Options.AimInterval:SetValue(0.15) end
                        if Options.AimRange then Options.AimRange:SetValue(0) end
                        if Options.UiScale then Options.UiScale:SetValue('1') end
                    end
                end)
                setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
                setLabel(UI_KeyLbl, TXT.KEY_LBL .. 'RightAlt（仅此一个）')
                setLabel(UI_SpeedLbl, TXT.SPEED_MOD)
                refreshGunLabel()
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
                    '内部名', curInternal(), '队列', tostring(queueteleport ~= nil),
                    '入口', oneLine())
                notify(TXT.DIAG_LINE, 4)
            end,
        })
    end)
    tryAdd('状态行1', function() UI_State1 = UiBox:AddLabel(TXT.ST1) end)
    tryAdd('状态行2', function() UI_State2 = UiBox:AddLabel(TXT.ST2) end)
end
-- ---------- hook（只学游戏自己发的包）----------
local function installHook()
    if genv.__zHookedV11 then return end
    genv.__zHookedV11 = true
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
                            local hr = myRoot()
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
-- ---------- 主循环 ----------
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
local function doFireOnce()
    if not GunFire then GunFire = findRemote('NetRemotes', 'GunFire') end
    local hr = myRoot()
    if not (GunFire and hr) then return end
    genv.__zSelf = true
    pcall(function()
        GunFire:FireServer(curInternal(), hr.CFrame.Position + originOffset, fireDir())
    end)
    genv.__zSelf = false
end
local function doMouseFire()
    pcall(function()
        if type(mouse1press) == 'function' and type(mouse1release) == 'function' then
            mouse1press()
            task.delay(0.04, function() pcall(mouse1release) end)
        else
            local vu = game:FindService('VirtualUser')
            if vu then
                vu:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                task.delay(0.04, function()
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
        -- ① 隐藏状态自愈
        uacc = uacc + dt
        if uacc >= 0.25 then
            uacc = 0
            if uiHidden then pcall(applyHiddenState) end
        end
        -- ② 自动瞄准：转向最近僵尸（只改朝向，Position 完全不动）
        hacc = hacc + dt
        if hacc >= 0.08 then
            hacc = 0
            if Cfg.aimOn then
                local t = nearestZombie()
                aimTarget = t
                if t then
                    local hr = myRoot()
                    if hr then
                        pcall(function()
                            local p = hr.Position
                            local flat = Vector3.new(t.X, p.Y, t.Z)
                            if (flat - p).Magnitude > 1e-4 then
                                hr.CFrame = CFrame.lookAt(p, flat)
                            end
                        end)
                    end
                end
                pcall(function()
                    setLabel(UI_AimSt1, '目标：' .. (t and '已锁定' or '无'))
                    setLabel(UI_AimSt2, '朝向：' .. (t and '指向最近僵尸' or '跟随相机'))
                end)
            else
                aimTarget = nil
            end
        end
        -- ③ 杀戮光环（v8 真链路 + 范围 / 冷却 / 独立间隔）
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
            local hr = myRoot()
            if not (dir and hr and (GunFire or GunHit)) then return end
            -- ★ 每批只发 1 发合法开火，方向用统一 fireDir
            if GunFire then doFireOnce() end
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
                for k, tt in pairs(cd) do if now - tt > 5 then cd[k] = nil end end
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
        -- 状态栏（UI，不是日志）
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
    -- ④ 武器速度：每秒重试接管；只在 speedOn 时归零+改写（关掉完全不碰）
    task.spawn(function()
        while true do
            task.wait(1)
            if Cfg.speedOn then
                pcall(function()
                    if not GUN.client then
                        if resolveGunNow() then
                            refreshGunLabel()
                            notify(TXT.NOTIFY_GUN_OK, 3)
                        end
                    end
                    if GUN.client then
                        snapshotCfg()
                        GUN.client.LastFireTime = 0
                        boostGun()
                    end
                end)
            end
        end
    end)
    -- ⑤ 持续攻击：没有僵尸也照常按间隔开火
    task.spawn(function()
        while true do
            local w = math.max(0.08, Cfg.aimInterval or 0.15)
            task.wait(w)
            if not Cfg.aimFire then continue end
            if Cfg.aimMouse then doMouseFire() else doFireOnce() end
        end
    end)
    -- ⑥ 自动装备最后一个武器（每 1 秒）
    task.spawn(function()
        while true do
            task.wait(1)
            if Cfg.equipOn then
                local c = curChar()
                local hum = c and c:FindFirstChildOfClass('Humanoid')
                local t = pickLastTool()
                if t and hum then
                    pcall(function()
                        if t.Parent ~= c then t.Parent = c end
                        local cur = c:FindFirstChildOfClass('Tool')
                        if cur ~= t then hum:EquipTool(t) end
                    end)
                    pcall(function()
                        setLabel(UI_LastLbl, TXT.LAST_NOW .. tostring(t.Name))
                    end)
                end
            end
        end
    end)
    -- ⑦ 一次性把旧版「全部挂角色」的其余工具放回背包
    task.spawn(function()
        task.wait(2)
        if not Cfg.equipOn then return end
        local c = curChar()
        local bp = lp:FindFirstChildOfClass('Backpack')
        if not (c and bp) then return end
        local keep = pickLastTool()
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA('Tool') and t ~= keep then pcall(function() t.Parent = bp end) end
        end
    end)
end
-- ---------- 隐藏键 ----------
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
    Tabs = {
        Main = Window:AddTab(TXT.TAB_MAIN),
        Aim = Window:AddTab(TXT.TAB_AIM),
        Settings = Window:AddTab(TXT.TAB_SET),
    }
    Box = Tabs.Main:AddLeftGroupbox(TXT.GBOX_AURA)
    AimBox = Tabs.Aim:AddLeftGroupbox(TXT.GBOX_AIM)
    AimStateBox = Tabs.Aim:AddRightGroupbox(TXT.GBOX_AIM_STATE)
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
    HOST, libScreen, winFrame = findHost()
    if winFrame then
        pcall(function()
            scaleObj = winFrame:FindFirstChildOfClass('UIScale')
            if not scaleObj then
                scaleObj = Instance.new('UIScale')
                scaleObj.Scale = 1
                scaleObj.Parent = winFrame
            end
        end)
    end
    pcall(applyScale)
    buildHandle()
    startHandleGuard()
    buildFloat()
    pcall(applyColors)
    pcall(applyHiddenState)
    installKeys()
    log('宿主定位完成', tostring(HOST and HOST.Name or '未知'), tostring(winFrame ~= nil))
end
steps[6] = function()
    splashShow(6, 6)
    installHook()
    pcall(function()
        if resolveGunNow() then
            snapshotCfg()
            if Cfg.speedOn then boostGun() end
        end
    end)
    refreshGunLabel()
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
