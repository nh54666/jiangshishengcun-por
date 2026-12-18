-- ============================================================
--  杀戮光环 V3  ·  带UI完整版 v20
--  ★ 本轮改动（逐条对应用户反馈）
--    1. 【每秒打同一僵尸上限】整个功能删除：控件、文案、Cfg 字段、
--       迁移、按自然秒计数 hitSec/hitCount、发送时的 cap 判断、状态栏、
--       恢复默认全部清零，正文里 sameZombieCap 引用 0 处。
--    2. 【每帧命中上限】统一改成 15：滑条 Max 40->15、默认 40->15、
--       主循环硬夹 15（不再绑「改武器攻击速度」开关，去掉 v19 的
--       条件分支），恢复默认 15，状态栏显示实际值。
--       ★ cfgVer<20 时强制把老存档的 4 / 40 覆盖成 15，
--         否则读档深合并会保留旧值、界面还是显示 4/40。
--    3. 理由：截图里滑块是 4/40，40 太猛容易撞服务端位置校验导致
--       「角色定住」，15 是 8 与 40 之间的折中；删掉每秒上限后
--       光环分组少一层控件，逻辑也回到单一上限。
--  ★ 原「同僵尸冷却(秒)」滑条保留不动。
-- ============================================================
--  v18 原始改动说明（保留作历史）
--  ★ 本轮改动（逐条对应用户反馈）
--    1. 删掉「持续上升 / 持续下降」两个控件与全部相关字段/逻辑。
--       飞行改成【自动往相机面对的方向飞】：位移 = Camera.CFrame.LookVector
--       * step（含俯仰，抬头就升、低头就降），不依赖移动键/摇杆、不用空格Shift，
--       手机转视角即可。保留 v16 的悬停力 + BodyGyro + PlatformStand，
--       所以不会再「弹弹的飞不起来」。
--    2. 去掉自定义 ALT 隐藏键（含录制快捷键控件）。真因比「ALT 冲突」更深一层：
--       a) UI watchdog 每秒执行 libScreen.Enabled=false -> true，库用右SHIFT
--          刚隐藏就被脚本强行打开，所以 UI/鼠标都藏不住；
--       b) applyHiddenState 又自己写 UIS.MouseIconEnabled，和库自带的鼠标
--          渐隐逻辑互相抢。
--       v18：watchdog 只挂回 Parent，绝不碰 Enabled；鼠标完全交给库自带
--       右SHIFT（UI 和鼠标一起慢慢隐藏）；隐藏状态改由右SHIFT/浮动按钮
--       显式翻转 + 轮询只补明确的隐藏信号，只用来收起四向箭头，
--       浮动按钮永不隐藏。
--    3. 「自动点左键移到上面」：从「自动」分组移到光环页第一个分组
--       「杀戮光环」里，紧跟光环总开关下面（说明文字一起搬）。
--  ★ 光环发包主体与 v16/v17 逐字相同（GunFire/GunHit 各 1 处、分帧、上限夹 8）。
-- ============================================================
--  v17 原始改动说明（保留作历史）
--  ★ 本轮改动（逐条对应用户反馈）
--    A. 飞行加回「上升 / 下降」（不加回反向飞行），并叠加相机俯仰升降：
--       抬头推摇杆上升、低头推摇杆下降；v16 已有悬停力所以不会再弹。
--    B. 修「改键位不显示新键」：Linoria 的 AddButton 返回的是表对象，
--       直接 o.Text / o:Set 都改不到内部 TextLabel。setLabel 增强多路径
--       兼容（SetText / .Button.Text / .Label.Text / .Text / :Set），
--       并给每个槽位额外加一个独立 Label 显示当前键（Label 一定可靠）。
--    C. 「每个自动按键后面单独控制点击间隔」：新增 slotIv[E/R/Q/F/C/V]
--       六张独立间隔表，每槽位开关+键位按钮+键位显示+独立间隔滑块；
--       循环改成按各自 next 时间独立触发，不再全局 wait。
--    D. 新增「自动长按攻击键左键」：按住不放（不是点击），多签名
--       VirtualInputManager / mouse1press 兜底，关闭与停止时确保 release。
--    E. 修「关了又开自动注入后不行」：v16 关闭时 queueteleport('') 会
--       污染执行器队列状态，重新打开后排队被忽略。本版移除空串覆盖，
--       改为关闭只删入口；打开时清冷却+立即重排+重写全部入口；
--       另加「强制重建自动注入」按钮与入口文件实际数量自检。
--  ★ 光环发包主体与 v16 相同（GunFire/GunHit 各 1 处、分帧、上限夹 8）。
-- ============================================================
--  v16 原始改动说明（保留作历史）
--  ★ 本轮改动（逐条对应用户反馈）
--    1. 删掉「反向飞行 / 持续上升 / 持续下降」三个控件与全部相关逻辑。
--    2. 修飞行「弹弹的飞不起来」：v15 有两处物理冲突 ——
--       a) 禁用全部 16 个 HumanoidState 之后又 ChangeState(Swimming)，
--          而 Swimming 本身刚被禁用，引擎每帧回退状态 -> 一跳一跳；
--       b) 没有任何悬停力，TranslateBy 推 1 stud 后下一帧被重力/碰撞拉回；
--          且 n 个并发 Heartbeat 同帧重复平移，抖动叠加。
--       v16 改成：单个 Heartbeat + BodyVelocity(velocity恒0) 纯悬停 +
--       BodyGyro 锁姿态 + PlatformStand，位移一步 md*step，去掉
--       ChangeState(Swimming)，不再弹、能真正起飞。
--    3. 「自动注入不能关」是真 bug：关掉总开关后 applyKeep 仍无条件
--       writeAutoExec()，5 个入口文件还在、守护每 5 秒还重写 -> 下次进服
--       照样注入。修：keepAlive=false 时删除全部入口文件（含本地备用），
--       守护同步停止，状态栏显示「已关闭（入口已清除）」。
--    4. 「有时候加载不出来」：step2 库重试 6->10 次；启动器末尾若
--       ZAV3_READY 仍为 false，清构建锁后自举重新执行入口（最多 3 次）。
--    5. 每帧命中上限：滑条 Max 100->8，主循环再 clamp 8（老存档存的
--       100 也不会生效），降低服务端位置校验触发的「角色定住」。
--    6. 新增防挂机：Idled -> VirtualUser Button2Down/Up，默认开，
--       放在光环页「通用功能」分组；去掉用户给的 print，保持全文零日志，
--       SetCore 屏幕通知保留（通知不是日志）。
--  ★ 保留：v8 真链路核心（GunFire/GunHit 各 1 处、分帧、第一参 Tool.Name、
--    第三参僵尸位置）、蓝色 Linoria 原版格式、3 秒渐进加载、全静默
--    （print/warn 0 处）、中文文案前置 TXT、零空行、范围/冷却/两个独立值、
--    自动装备最后一把、武器速度强制接管+关时还原、光环页「自动」分组、
--    跳波、穿墙、枪无后坐力、缩放手柄挂主窗口右下角、库自带右SHIFT隐藏、
--    颜色独立存盘、一行短 payload + 网址自检 + 入口守护。
-- ============================================================
-- ---------- 头部：全部中文文案前置 ----------
local TXT = {
    LIB_FAIL = '× 界面库拉取失败：',
    LIB_OK = '界面库已载入（保留默认蓝色主题）',
    WIN_OK = '窗口已建立（两个栏位 / 蓝色 / 光环页四个分组，含「自动」）',
    TAB_MAIN = '光环',
    TAB_SET = '设置',
    GBOX_AURA = '杀戮光环',
    GBOX_GEN = '通用功能',
    GBOX_WAVE = '跳波',
    GBOX_AUTO = '自动',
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
    HPF = '每帧命中上限(最高15)',
    HPF_TIP = '分帧发送，硬夹 15；默认 15。调太高容易触发服务端位置校验导致角色定住',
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
    -- 通用功能
    SW_FLY = '飞行(朝视角面对方向)',
    SW_FLY_TIP = '自动朝相机 LookVector 持续飞，抬头升/低头降；转视角即改方向，手机可用，无需按移动键',
    FLY_SPEED = '飞行速度(每帧位移)',
    FLY_SPEED_TIP = '1~20，默认 2（约 120 stud/秒）；带悬停力，不会弹跳',
    FLY_CLEAN = '清理残留飞行并恢复角色',
    FLY_CLEAN_TIP = '销毁角色下所有 BodyMover、恢复全部 Humanoid 状态，解决别人视角定住',
    FLY_CLEAN_OK = '已清理残留飞行体并恢复角色',
    FLY_CONFLICT = '警告：检测到其他飞行控制器，请二选一，别同时开两套',
    SW_AFK = '防挂机',
    SW_AFK_TIP = 'Idled 事件用 VirtualUser 模拟右键按下/抬起，防止被踢；默认开',
    AFK_OK = '防挂机已开启',
    SW_NOCLIP = '穿墙',
    SW_NOCLIP_TIP = '每帧把角色所有部件 CanCollide 关掉，关闭时逐件还原',
    SW_NORECOIL = '枪无后坐力',
    SW_NORECOIL_TIP = '把 EquippedConfig 里 recoil/kick/punch/sway 类数值置 0，关闭时还原',
    GEN_ST = '通用功能：待命',
    GEN_INFO1 = '飞行自动朝视角方向持续飞；抬头升、低头降，转视角即改方向',
    GEN_INFO2 = '★ 不要同时注入另一份独立飞行GUI，两套物理控制器会导致角色定住',
    -- 自动分组
    AUTO_MASTER = '自动按键总开关',
    AUTO_MASTER_TIP = '开启后按间隔依次触发下面已勾选的动作',
    AUTO_IV = '自动按键间隔(秒)',
    AUTO_IV_TIP = '默认 0.5 秒一轮；别低于 0.2，太快会被服务端限流',
    AUTO_SLOT_E = '自动按 E',
    AUTO_SLOT_R = '自动按 R',
    AUTO_SLOT_Q = '自动按 Q',
    AUTO_SLOT_F = '自动按 F',
    AUTO_SLOT_C = '自动升级血量 C',
    AUTO_SLOT_V = '自动升级 V',
    AUTO_SLOT_TIP = '每个动作独立开关，互不干扰；默认键见右侧映射',
    AUTO_MAP_LBL = ' · 当前键：',
    AUTO_MAP_BTN = '录制键位',
    AUTO_MAP_GO = '请按下要绑定的键…',
    AUTO_MAP_OK = '键位已保存：',
    AUTO_MAP_TIP = '点一下再按任意键盘按键，自动存盘；换枪/换图不会丢',
    AUTO_KEY_LBL = '当前键：',
    AUTO_KEY_LBL_TIP = '改键后这一行会实时更新（独立 Label，不依赖按钮文字）',
    AUTO_SLOT_IV = ' · 单独点击间隔(秒)',
    AUTO_SLOT_IV_TIP = '每个按键各自计时，互不等待；0.1~5 秒，默认 0.5',
    AUTO_INFO1 = 'E/R/Q/F 与 C/V 分开开关；键位可逐个重新映射',
    AUTO_INFO2 = '模拟按键优先 VirtualInputManager，失败自动退 keypress',
    AUTO_INFO3 = '每个动作后面跟自己的间隔滑块，改哪个只影响那一个',
    AUTO_ST = '自动按键：待命',
    SW_HOLD_LMB = '自动长按攻击键(左键)',
    SW_HOLD_LMB_TIP = '按住鼠标左键不放，不是点击；关闭时自动抬起，不会卡住左键',
    HOLD_LMB_INFO = '优先 VirtualInputManager，失败自动退 mouse1press/mouse1release',
    -- 跳波
    SW_WAVE = '跳波(重复投票跳过)',
    SW_WAVE_TIP = '开启时按间隔重复 WaveRemotes.SkipVote:FireServer(true)',
    WAVE_IV = '跳波间隔(秒)',
    WAVE_IV_TIP = '默认 0.5 秒一次；别低于 0.2，会被服务端限流',
    WAVE_ST = '跳波：待命',
    WAVE_INFO1 = '远程 = ReplicatedStorage.Remotes.WaveRemotes.SkipVote',
    WAVE_INFO2 = '固定参数 true，与你给的代码一字不差',
    -- 自动注入
    SW_KEEP = '自动注入(换服/传送后重跑)',
    SW_AIM = '自动瞄准最近僵尸',
    SW_AIM_TIP = '开启：每发开火方向指向离你最近的僵尸，不会一直打同一个方向；关闭：方向恒取相机朝向（旧行为）',
    SW_KEEP_TIP = 'Infinite Yield 6.5 同款：OnTeleport 排一行固定网址 loadstring',
    SW_AE = '写入自动执行入口文件',
    SW_AE_TIP = '额外把一行固定网址写到 4 个常见自动执行路径，供执行器每次进游戏重跑',
    URL = '固定脚本网址',
    URL_TIP = '默认你的 GitHub raw 链接；换服后由执行器重新 HttpGet 最新版',
    KEEP_STATE = '状态：',
    AE_STATE = '入口文件：',
    KEEP_REQUEUE = '立即重新排队',
    AE_COPY = '复制入口到剪贴板',
    KEEP_INFO1 = '服务器内换服：每次传送重新排队，payload 自带 6 次重试',
    KEEP_INFO2 = '退出到 Roblox 主界面再进 = 新客户端进程，旧队列全灭，脚本层无解',
    KEEP_INFO3 = '必须把【这一行】放进执行器自动执行列表（和 luarmor 那行同一位置）',
    KEEP_INFO4 = 'luarmor 下载的是缓存文件不是 autoexec，但那行仍靠执行器重跑',
    KEEP_INFO5 = '自检：手动执行那一行若能出UI=网址正常，剩下全是执行器配置',
    KEEP_INFO6 = '请先把本文件上传覆盖你 Git 仓库的 jssc.lua 路径',
    -- 界面
    SCALE = '界面缩放(0.6~1.6)',
    SCALE_TIP = '只改整体大小，不改控件排列与蓝色主题',
    SCALE_INFO = '右下角深色小方块已挂进主窗口内部，位置随缩放同步',
    KEY_LBL = '隐藏界面：右SHIFT（库自带）',
    KEY_INFO = '按右SHIFT，UI 与鼠标一起渐隐；自定义 ALT 键已移除，不再冲突',
    KEY_SAVED = '快捷键已保存',
    SW_FLOAT = '手机快捷按钮(可拖动)',
    SW_FLOAT_TIP = '点一下显示/隐藏主界面；隐藏主UI时它不会隐藏',
    FLOAT_TXT = '攻击',
    FLOAT_INFO1 = '按住可拖到顺手位置，自动保存',
    FLOAT_INFO2 = '深色方块，固定46x46，不随主UI缩放',
    SW_HIDE_HANDLE = '隐藏主UI时连四向箭头一起隐藏',
    SW_HIDE_HANDLE_TIP = '开启后按右SHIFT 隐藏主界面时，一并收起右下角缩放手柄（鼠标由库自己渐隐）',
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
    DIAG_LINE = '状态已写入内存表，控制台保持静默',
    NOTIFY_TITLE = '杀戮光环 V3',
    NOTIFY_OK = '注入成功 | 右SHIFT 隐藏界面与鼠标 | 配置已载入',
    NOTIFY_CFG = '配置',
    NOTIFY_RESET = '已恢复默认',
    NOTIFY_KEEP = '自动注入',
    NOTIFY_COPY_OK = '入口已复制，请粘进执行器自动执行列表（和 luarmor 同一位置）',
    NOTIFY_COPY_FAIL = '当前执行器不支持剪贴板，请手动复制设置页那行网址',
    NOTIFY_GUN_OK = '武器已重新接管，速度可改了',
    NOTIFY_GUN_NO = '仍未找到 GunClient，请进游戏后再点一次',
    LOADING = '加载中',
    LOG_QUEUED = '自动注入：已排队（一行固定网址，换服/传送生效）',
    LOG_NO_QTP = '传送队列 API 不可用（执行器不支持 queue_on_teleport）',
    LOG_KEEP_OFF = '自动注入：已关闭',
    LIB_RETRY = '界面库拉取失败，正在重试',
    LIB_GIVEUP = '界面库拉取失败：请检查网络后重新执行入口那一行',
    UI_GONE = '界面被移除，正在重新挂载',
    UI_MANUAL = '加载未完成：请手动重新执行入口那一行',
    AE_CHECK = '自检脚本网址',
    AE_CHECK_OK = '网址正常，字节数：',
    AE_CHECK_UNIT = '（小于1000说明拉到的是404页面）',
    AE_CHECK_FAIL = '网址拉取失败：请检查网络或仓库是否公开',
    AE_CHECK_TIP = '只做 HttpGet 长度检查，不重新执行、不打印任何内容',
    KEEP_INFO7 = '本版队列/入口已回归一行短 loadstring，避免长 payload 被截断',
    KEEP_INFO8 = '关闭自动注入会删除全部入口文件；下次进服不再自动执行',
    KEEP_INFO9 = '关了又开失效时点「强制重建自动注入」；关闭期间若退出过游戏需手动注入一次',
    KEEP_OFF_STATE = '已关闭（入口已清除）',
    BOOT_RETRY = '加载未完成，正在自动重试',
    KEEP_REBUILD = '强制重建自动注入',
    KEEP_REBUILD_TIP = '清队列冷却 + 重新排队 + 重写全部入口文件，修「关了又开」后失效',
    KEEP_REBUILD_OK = '已重建：入口 ',
    KEEP_REBUILD_UNIT = ' 处；队列 ',
    KEEP_CHECK = '入口实际存在：',
    KEEP_CHECK_UNIT = ' 处',
    KEEP_CHECK_BTN = '检测入口文件数量',
}
-- ---------- 常量 ----------
local DEFAULT_URL = 'https://raw.githubusercontent.com/nh54666/jiangshishengcun-por/refs/heads/main/jssc.lua'
local LOG_ENABLED = false
local CFG_FILE = 'ZombieAuraV3_Config.json'
local COLOR_FILE = 'ZombieAuraV3_Colors.json'
local MAIN_FILE = 'ZombieAuraV3.lua'
local AE_PATHS = {
    'autoexec/ZAV3_AutoExec.lua',
    'autoexecute/ZAV3_AutoExec.lua',
    'AutoExecute/ZAV3_AutoExec.lua',
    'ZAV3_AutoExec.lua',
}
local LOCAL_AE = 'autoexec/ZAV3_Local.lua'
local STEP_WAIT = 0.5
local BOOST_KEYS = {'Damage','FireRate','BulletSpeed','MaxRange','BlastPower','PelletCount','SpreadAngle','Penetration','SoundCooldown','TracerWidth'}
local RECOIL_WORDS = {'recoil','kick','punch','sway','bob','shake'}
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
local zNow = tick()
-- ★ v22：照 Infinite Yield 6.5 源码 6577-6583 的防重入写法。IY 用模块级
--   IY_LOADED 标记（sendnotice 里 genv.IY_LOADED=true）防重复加载；这里同构。
if genv.ZAV3_LOADED and genv.ZAV3_JOBID == game.JobId then
    genv.ZAV3_REINJECT = (genv.ZAV3_REINJECT or 0) + 1
    -- ★ 二次注入：完整停机替换旧实例，而不是直接 return 留两套并存
    pcall(function()
        local old = genv.ZAV3_STOP
        if type(old) == 'function' then pcall(old, 'reinject') end
    end)
    task.wait(0.35)
end
-- 同服多入口并发时只让第一个跑；15 秒后锁过期，失败仍能重新执行入口重试
if genv.ZAV3_BUILD_JOB == game.JobId and (zNow - (genv.ZAV3_BUILD_T or 0)) < 15 then return end
genv.ZAV3_BUILD_JOB = game.JobId
genv.ZAV3_BUILD_T = zNow
genv.ZAV3_LOADED = true
genv.ZAV3_READY = false
genv.ZAV3_JOBID = game.JobId
-- ★ 二次注入标记：>1 表示本次是替换注入，跳过 3 秒渐进加载动画
genv.ZAV3_REINJECT = genv.ZAV3_REINJECT or 1
local UI_Errs = {}
local REINJECT = (genv.ZAV3_REINJECT > 1)
local MANUAL_FIRST = (genv.ZAV3_INJCOUNT <= 1)
genv.ZAV3_INJCOUNT = (genv.ZAV3_INJCOUNT or 0) + 1
Cfg.injCount = genv.ZAV3_INJCOUNT
local queueteleport = (type(queue_on_teleport) == 'function' and queue_on_teleport)
    or (syn and type(syn.queue_on_teleport) == 'function' and syn.queue_on_teleport)
    or (fluxus and type(fluxus.queue_on_teleport) == 'function' and fluxus.queue_on_teleport)
    or nil
-- ---------- 平台探测 ----------
local MOBILE = false
pcall(function()
	local UIS2 = game:GetService('UserInputService')
	local okT, okK = pcall(function() return UIS2.TouchEnabled end), pcall(function() return UIS2.KeyboardEnabled end)
	local t = okT and UIS2.TouchEnabled or false
	local k = okK and UIS2.KeyboardEnabled or true
	MOBILE = (t and not k) or (t and (tostring(lp.PlatformName or ''):lower():match('console|mobile|phone|tablet|ios|android')) ~= nil)
end)
genv.ZAV3_MOBILE = MOBILE
-- ---------- 配置 ----------
local Cfg = {
    cfgVer = 0,
    enabled = true,
    range = 0,
    auraInterval = 0.15,
    zombieCd = 0,
    hitPerFrame = (MOBILE and 6) or 15,
    speedOn = true,
    weaponFireRate = (MOBILE and 0.05) or 0.01,
    equipOn = false,
    lastWeapon = '',
    flyOn = false,
    flySpeed = 2,
    afkOn = true,
    autoKeyOn = false,
    autoKeyInterval = 0.5,
    keyMap = { E = 'E', R = 'R', Q = 'Q', F = 'F', C = 'C', V = 'V' },
    slotOn = { E = true, R = true, Q = true, F = true, C = true, V = true },
    slotIv = { E = 0.5, R = 0.5, Q = 0.5, F = 0.5, C = 0.5, V = 0.5 },
    holdLMB = false,
    noclipOn = false,
    noRecoilOn = false,
    waveOn = false,
    waveInterval = 0.5,
    keepAlive = true,
    writeAE = true,          -- v23 起与 keepAlive 合并：UI 上只留一个总开关
    autoAim = true,          -- 自动瞄准最近僵尸（开火方向指向最近僵尸）
    autoUrl = DEFAULT_URL,
    uiScale = 1.0,
    autoFit = true,
    autoFitMin = (MOBILE and 0.32) or 0.45,
    injCount = 0,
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
        return Http:JSONEncode({ colors = Cfg.colors, uiScale = Cfg.uiScale, autoFit = Cfg.autoFit,
            fx = Cfg.fx, fy = Cfg.fy, floatOn = Cfg.floatOn })
    end)
    local b = false
    if ok2 then b = pcall(function() writefile(COLOR_FILE, js2) end) end
    return a or b
end
loadOne(CFG_FILE, Cfg, true)
loadOne(COLOR_FILE, Cfg, false)
if (Cfg.cfgVer or 0) < 14 then
    Cfg.cfgVer = 14
    if Cfg.autoUrl == '' then Cfg.autoUrl = DEFAULT_URL end
    if type(Cfg.keyMap) ~= 'table' then Cfg.keyMap = {} end
    if type(Cfg.slotOn) ~= 'table' then Cfg.slotOn = {} end
    local dm = { E = 'E', R = 'R', Q = 'Q', F = 'F', C = 'C', V = 'V' }
    local ds = { E = true, R = true, Q = true, F = true, C = true, V = true }
    for k, v in pairs(dm) do if Cfg.keyMap[k] == nil then Cfg.keyMap[k] = v end end
    for k, v in pairs(ds) do if Cfg.slotOn[k] == nil then Cfg.slotOn[k] = v end end
end
if (Cfg.cfgVer or 0) < 15 then
    Cfg.cfgVer = 15
    if type(Cfg.flySpeed) ~= 'number' or Cfg.flySpeed < 1 or Cfg.flySpeed > 20 then
        Cfg.flySpeed = 2
    end
end
if (Cfg.cfgVer or 0) < 16 then
    Cfg.cfgVer = 16
    -- 三个开关已删除：Cfg 里不再有这些键，keysOnly 合并会忽略老存档残留
    if type(Cfg.flySpeed) ~= 'number' or Cfg.flySpeed < 1 or Cfg.flySpeed > 20 then
        Cfg.flySpeed = 2
    end
    if Cfg.afkOn == nil then Cfg.afkOn = true end
    if type(Cfg.hitPerFrame) ~= 'number' or Cfg.hitPerFrame > 15 then Cfg.hitPerFrame = 15 end
    if Cfg.hitPerFrame < 1 then Cfg.hitPerFrame = 1 end
end
if (Cfg.cfgVer or 0) < 17 then
    Cfg.cfgVer = 17
    -- 每个槽位独立间隔：键位表/开关表也顺带补齐缺项
    if type(Cfg.slotIv) ~= 'table' then Cfg.slotIv = {} end
    if type(Cfg.keyMap) ~= 'table' then Cfg.keyMap = {} end
    if type(Cfg.slotOn) ~= 'table' then Cfg.slotOn = {} end
    for _, k in ipairs({'E','R','Q','F','C','V'}) do
        if type(Cfg.slotIv[k]) ~= 'number' then Cfg.slotIv[k] = 0.5 end
        if Cfg.keyMap[k] == nil then Cfg.keyMap[k] = k end
        if Cfg.slotOn[k] == nil then Cfg.slotOn[k] = true end
    end
    if Cfg.holdLMB == nil then Cfg.holdLMB = false end
end
if (Cfg.cfgVer or 0) < 18 then
    Cfg.cfgVer = 18
    -- 删除上升/下降与自定义隐藏键：Cfg 不再有这些键，keysOnly 合并会忽略老存档残留
end
if (Cfg.cfgVer or 0) < 19 then
    Cfg.cfgVer = 19
    -- v19 曾加过每秒上限，v20 已整体删除；此处不再写 any 字段
end
if (Cfg.cfgVer or 0) < 20 then
    Cfg.cfgVer = 20
    -- ★ 强制覆盖老存档：截图里是 4/40，深合并会保留旧值导致界面不生效
    --   老存档里残留的每秒上限字段 Cfg 表已无此键，keysOnly 合并会自动忽略
    Cfg.hitPerFrame = 15
end
if (Cfg.cfgVer or 0) < 21 then
    Cfg.cfgVer = 21
    if type(Cfg.autoAim) ~= 'boolean' then Cfg.autoAim = true end
    if Cfg.keepAlive == false then Cfg.writeAE = false end
end
CfgSave()
local function rgb(t)
    return Color3.fromRGB(tonumber(t[1]) or 30, tonumber(t[2]) or 33, tonumber(t[3]) or 39)
end
-- ---------- 共享前向声明 ----------
local Library, ThemeManager, SaveManager, Window, Tabs, Box, GenBox, WaveBox, AutoBox, SetBox, UiBox
local HOST, libScreen, winFrame, scaleObj
local resizeHandle, floatGui, floatBtn
local splashGui, splashLbl
local UI_KeepState, UI_AEState, UI_State1, UI_State2
local UI_SpeedLbl, UI_GunLbl, UI_LastLbl, UI_GenSt, UI_WaveSt, UI_AutoSt
local UI_MapBtns, UI_MapLbls = {}, {}
local slotNext = {}
local toggleUI, applyScale, applyColors, applyHiddenState, setLabel, notify, autoFitFactor
local function autoFitFactor()
    local vp = camera.ViewportSize
    local w, h = vp.X, vp.Y
    if w < 1 or h < 1 then return 1 end
    local short = math.min(w, h)
    local s
    if short <= 500 then s = 0.5
    elseif short <= 700 then s = 0.5 + (short - 500) / 200 * 0.2
    elseif short <= 900 then s = 0.7 + (short - 700) / 200 * 0.15
    elseif short <= 1200 then s = 0.85 + (short - 900) / 300 * 0.15
    else s = 1.0 end
    if w < 760 and h > w then s = s * 0.9 end
    return s
end
local UI_BASE_W = 560
local recordingSlot, uiHidden = nil, false
local VIM = nil
pcall(function() VIM = game:GetService('VirtualInputManager') end)
local dir, char, GunFire, GunHit, SkipVote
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
SkipVote = findRemote('WaveRemotes', 'SkipVote')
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
-- ★ v8 原样：开火方向恒取相机/角色朝向的 XZ 单位向量（自动瞄准已删）
local function fireDir()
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
-- ★ v22：「自动经常朝一个方向打」——旧版方向恒取相机朝向，人不动视角就永远
--   打同一侧。开启自动瞄准后，开火方向指向【最近的僵尸】。
--   朝向本身不强制转向（转向由服务端位置校验管，动 CFrame 会定住），
--   只改这一发 GunFire 的方向向量。
local function zombieDir()
    if not dir then dir = WS:FindFirstChild('Zombies_Local') end
    return dir
end
local function nearestZombie()
    local hr = myRoot()
    if not hr then return nil end
    local d = zombieDir()
    if not d then return nil end
    local p0 = hr.CFrame.Position
    local best, bestD = nil, nil
    local lim = (Cfg.range and Cfg.range > 0) and Cfg.range or nil
    for _, z in ipairs(d:GetChildren()) do
        local zr = z:FindFirstChild('HumanoidRootPart') or z.PrimaryPart
        if zr then
            local pp = zr.CFrame.Position
            local dist = (pp - p0).Magnitude
            if dist > 0.01 and (not lim or dist <= lim) then
                if not bestD or dist < bestD then best, bestD = zr, dist end
            end
        end
    end
    return best
end
local function aimDir()
    if not Cfg.autoAim then return fireDir() end
    local zr = nearestZombie()
    if not zr then return fireDir() end
    local hr = myRoot()
    if not hr then return fireDir() end
    local v = zr.CFrame.Position - hr.CFrame.Position
    local h = Vector3.new(v.X, 0, v.Z)
    if h.Magnitude < 1e-4 then return fireDir() end
    return h.Unit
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
-- ---------- 枪无后坐力（独立快照，关时还原）----------
local recoilSaved = {}
local function isRecoilKey(k)
    local lk = tostring(k):lower()
    for _, w in ipairs(RECOIL_WORDS) do
        if lk:find(w, 1, true) then return true end
    end
    return false
end
local function applyNoRecoil()
    if not Cfg.noRecoilOn or not GUN.client then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    for k, v in pairs(cfg) do
        if type(v) == 'number' and isRecoilKey(k) then
            if recoilSaved[k] == nil then recoilSaved[k] = v end
            cfg[k] = 0
        end
    end
end
local function restoreNoRecoil()
    if not GUN.client then return end
    local cfg = GUN.client.EquippedConfig
    if type(cfg) ~= 'table' then return end
    for k, v in pairs(recoilSaved) do cfg[k] = v end
    recoilSaved = {}
end
local function setNoRecoil(v)
    Cfg.noRecoilOn = v
    CfgSave()
    if v then pcall(applyNoRecoil) else pcall(restoreNoRecoil) end
end
-- ---------- 飞行（v16：单连接 + 悬停力，修「弹弹的飞不起来」）----------
-- v15 弹跳的两个真因：① 禁用全部状态后又 ChangeState(Swimming)，而
-- Swimming 刚被禁用 -> 引擎每帧回退状态机；② 没有悬停力，TranslateBy
-- 推一下就被重力/碰撞拉回，且 n 个并发 Heartbeat 同帧重复平移。
-- v16：单个 Heartbeat、BodyVelocity 恒 0 纯悬停（不覆盖水平方向）、
-- BodyGyro 只锁旋转、位移一步 md*step，不再 ChangeState(Swimming)。
local FLY_STATES = {'Climbing','FallingDown','Flying','Freefall','GettingUp',
    'Jumping','Landed','Physics','PlatformStanding','Ragdoll','Running',
    'RunningNoPhysics','Seated','StrafingNoPhysics','Swimming'}
local flyConn, flyBV, flyBG = nil, nil, nil
local function restoreHumanoid()
    pcall(function()
        local c = curChar()
        if not c then return end
        local h = c:FindFirstChildOfClass('Humanoid')
        if h then
            for _, n in ipairs(FLY_STATES) do
                local st = Enum.HumanoidStateType[n]
                if st then pcall(function() h:SetStateEnabled(st, true) end) end
            end
            pcall(function() h:ChangeState(Enum.HumanoidStateType.RunningNoPhysics) end)
            pcall(function() h.PlatformStand = false end)
            pcall(function()
                for _, tr in ipairs(h:GetPlayingAnimationTracks()) do
                    pcall(function() tr:AdjustSpeed(1) end)
                end
            end)
            local ac = h:FindFirstChildOfClass('Animator')
            if ac then
                pcall(function()
                    for _, tr in ipairs(ac:GetPlayingAnimationTracks()) do
                        pcall(function() tr:AdjustSpeed(1) end)
                    end
                end)
            end
        end
        local an = c:FindFirstChild('Animate')
        if an then an.Disabled = false end
        -- ★ 销毁角色下【所有】BodyMover，包括另一份飞行GUI残留的
        for _, b in ipairs(c:GetDescendants()) do
            if b:IsA('BodyGyro') or b:IsA('BodyVelocity') or b:IsA('BodyPosition')
                or b:IsA('BodyAngularVelocity') or b:IsA('BodyForce') then
                pcall(function() b:Destroy() end)
            end
        end
    end)
end
local function stopFly()
    if flyConn then pcall(function() flyConn:Disconnect() end) flyConn = nil end
    genv.__zFlyWalk = false
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    restoreHumanoid()
end
local function startFly()
    stopFly()
    if not Cfg.flyOn then return end
    local c = curChar()
    local hr = c and (c:FindFirstChild('HumanoidRootPart') or c.PrimaryPart)
    local h = c and c:FindFirstChildOfClass('Humanoid')
    if not (c and hr and h) then return end
    pcall(function()
        for _, n in ipairs(FLY_STATES) do
            local st = Enum.HumanoidStateType[n]
            if st then pcall(function() h:SetStateEnabled(st, false) end) end
        end
        -- ★ 不再 ChangeState(Swimming)：该状态刚被禁用，强制切会每帧回退
        pcall(function() h.PlatformStand = true end)
        local an = c:FindFirstChild('Animate')
        if an then an.Disabled = true end
        pcall(function()
            for _, tr in ipairs(h:GetPlayingAnimationTracks()) do
                pcall(function() tr:AdjustSpeed(0) end)
            end
        end)
        local ac = h:FindFirstChildOfClass('Animator')
        if ac then
            pcall(function()
                for _, tr in ipairs(ac:GetPlayingAnimationTracks()) do
                    pcall(function() tr:AdjustSpeed(0) end)
                end
            end)
        end
        -- 悬停力：Velocity 恒 0，只抵消重力，不覆盖水平移动方向
        flyBV = Instance.new('BodyVelocity')
        flyBV.Name = 'ZAV3_悬停'
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.new(0, 0, 0)
        flyBV.Parent = hr
        flyBG = Instance.new('BodyGyro')
        flyBG.Name = 'ZAV3_姿态'
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 9e4
        flyBG.CFrame = hr.CFrame
        flyBG.Parent = hr
        local step = math.max(1, math.min(20, math.floor(Cfg.flySpeed or 2)))
        genv.__zFlyWalk = true
        -- ★ 单个 Heartbeat：朝相机 LookVector 一步 dir*step（含俯仰），无需移动键
        flyConn = Run.Heartbeat:Connect(function()
            if not Cfg.flyOn or not genv.__zFlyWalk then return end
            local ch = curChar()
            local hu = ch and ch:FindFirstChildOfClass('Humanoid')
            local r = ch and (ch:FindFirstChild('HumanoidRootPart') or ch.PrimaryPart)
            if not (ch and hu and hu.Parent and r) then return end
            local cam = workspace.CurrentCamera
            -- ★ v18：自动朝【相机面对的方向】持续飞，含俯仰（抬头升/低头降）
            --   不需要移动键或摇杆，转视角即改方向，手机可用。
            local dir = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
            local move = dir * step
            if move.Magnitude > 1e-4 then
                pcall(function() ch:TranslateBy(move) end)
            end
            pcall(function()
                if flyBV and flyBV.Parent == r then flyBV.Velocity = Vector3.new(0, 0, 0) end
                if flyBG and flyBG.Parent == r and cam then
                    flyBG.CFrame = CFrame.new(r.Position) * (cam.CFrame - cam.CFrame.Position)
                end
            end)
        end)
    end)
end
local function cleanFlyResidue()
    stopFly()
    Cfg.flyOn = false
    CfgSave()
    pcall(function()
        if Toggles and Toggles.FlyOn then Toggles.FlyOn:SetValue(false) end
    end)
    notify(TXT.FLY_CLEAN_OK, 3)
end
-- ---------- 穿墙 ----------
local noclipConn, noclipOrig = nil, {}
local function stopNoclip()
    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
    pcall(function()
        for part, v in pairs(noclipOrig) do
            if part and part.Parent then part.CanCollide = v end
        end
    end)
    noclipOrig = {}
end
local function startNoclip()
    stopNoclip()
    if not Cfg.noclipOn then return end
    pcall(function()
        noclipConn = Run.Stepped:Connect(function()
            if not Cfg.noclipOn then stopNoclip() return end
            local c = curChar()
            if not c then return end
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA('BasePart') then
                    if noclipOrig[d] == nil then noclipOrig[d] = d.CanCollide end
                    d.CanCollide = false
                end
            end
        end)
    end)
end
-- ---------- 角色重生：重绑 char + 重新应用飞行/穿墙 ----------
lp.CharacterAdded:Connect(function(c)
    char = c
    task.delay(0.4, function()
        pcall(function()
            if Cfg.flyOn then startFly() end
            if Cfg.noclipOn then startNoclip() end
        end)
    end)
end)
-- ---------- 自动按键：模拟输入 + 键位映射 ----------
local function sendKey(down, kc)
    if not VIM then return false end
    local a = pcall(function() VIM:SendKeyEvent(down, kc, false, game) end)
    if a then return true end
    return (pcall(function() VIM:SendKeyEvent(down, kc, false, nil) end))
end
local function tapKey(name)
    if type(name) ~= 'string' or name == '' then return false end
    local kc = Enum.KeyCode[name]
    if not kc then return false end
    local okVim = false
    pcall(function()
        okVim = sendKey(true, kc)
        if okVim then
            task.delay(0.06, function() pcall(function() sendKey(false, kc) end) end)
        end
    end)
    if okVim then return true end
    -- 老执行器兜底：keypress / keyrelease
    return (pcall(function()
        if type(keypress) == 'function' then
            keypress(kc)
            task.delay(0.06, function()
                pcall(function()
                    if type(keyrelease) == 'function' then keyrelease(kc) end
                end)
            end)
        end
    end))
end
local function mapBtnText(slot)
    return slot .. TXT.AUTO_MAP_LBL .. tostring(Cfg.keyMap[slot] or '?')
end
local function refreshMapBtns()
    for slot, b in pairs(UI_MapBtns) do
        pcall(function() setLabel(b, mapBtnText(slot)) end)
    end
    -- ★ 额外刷新独立 Label：按钮文字若因库版本改不动，这行仍然显示新键
    for slot, l in pairs(UI_MapLbls) do
        pcall(function()
            setLabel(l, TXT.AUTO_KEY_LBL .. tostring(Cfg.keyMap[slot] or '?'))
        end)
    end
end
-- ---------- 自动长按左键（按住不放，不是点击）----------
local function sendLMB(down)
    local ok = false
    pcall(function()
        if VIM then
            ok = (pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, down, game, 0) end))
            if not ok then ok = (pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, down, nil, 0) end)) end
            if not ok then ok = (pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, down) end)) end
        end
    end)
    if ok then return true end
    pcall(function()
        if down and type(mouse1press) == 'function' then
            ok = (pcall(function() mouse1press() end))
        elseif (not down) and type(mouse1release) == 'function' then
            ok = (pcall(function() mouse1release() end))
        end
    end)
    return ok
end
local function setHoldLMB(v)
    Cfg.holdLMB = v
    CfgSave()
    if not v then pcall(function() sendLMB(false) end) end
end
-- ---------- 自动注入（IY 6.5 源码 6577-6583 行同款 + 第二通道）----------
-- 简单一行：给剪贴板 / 执行器自动执行列表用，人能看懂
local function oneLine()
    if Cfg.autoUrl ~= '' then
        return "loadstring(game:HttpGet('" .. Cfg.autoUrl .. "'))()"
    end
    return "loadstring(readfile('" .. MAIN_FILE .. "'))()"
end
-- ★ v14 关键修复：队列 / 入口 payload 回归 Infinite Yield 6.5 原样的
--   【一行短字符串】。v13 那段带 6 次循环的长 payload 在部分执行器的
--   queue_on_teleport / autoexec 里会被截断或转义失败，换服后执行半截
--   代码 -> 什么都没有，这就是「自动加载没了」最可能的原因。
--   重试逻辑全部放回主脚本内部（step2 已有 6 次 HttpGet 重试 + 浮层提示）。
local function autoPayload()
    return oneLine()
end
local function localPayload()
    return "loadstring(readfile('" .. MAIN_FILE .. "'))()"
end
local function clearAutoExec()
    if not FS_OK then return end
    local paths = {}
    for _, p in ipairs(AE_PATHS) do paths[#paths + 1] = p end
    paths[#paths + 1] = LOCAL_AE
    for _, p in ipairs(paths) do
        pcall(function()
            if not isfile(p) then return end
            if type(delfile) == 'function' then
                delfile(p)
            else
                -- 执行器没有 delfile：写空文件，入口执行等于什么都没做
                writefile(p, '')
            end
        end)
    end
end
local function writeAutoExec()
    if not FS_OK then return 0 end
    -- ★ 修「自动注入不能关」：总开关关闭时必须删除全部入口文件，
    --   否则 autoexec 里那一行还在，下次进服照样被注入器执行。
    if not Cfg.keepAlive or not Cfg.writeAE then
        clearAutoExec()
        return 0
    end
    local n = 0
    for _, p in ipairs(AE_PATHS) do
        local folder = p:match('^(.+)/[^/]+$')
        if folder then
            pcall(function()
                if type(makefolder) == 'function' and type(isfolder) == 'function' then
                    if not isfolder(folder) then makefolder(folder) end
                end
            end)
        end
        if pcall(function() writefile(p, autoPayload() .. '\n') end) then n = n + 1 end
    end
    -- 本地备用入口：即使 GitHub 没上传 / 网址 404，也能靠工作目录里的主脚本起来
    pcall(function()
        if type(makefolder) == 'function' and type(isfolder) == 'function' then
            if not isfolder('autoexec') then makefolder('autoexec') end
        end
    end)
    if pcall(function() writefile(LOCAL_AE, localPayload() .. '\n') end) then n = n + 1 end
    return n
end
-- ★ v22：照 IY 6.5 源码 6577-6583 合并成一套（TeleportCheck 防重 +
--   KeepInfYield 总开关 + updatesaves 存盘）。IY 原文：
--     Players.LocalPlayer.OnTeleport:Connect(function(State)
--       if KeepInfYield and (not TeleportCheck) and queueteleport then
--         TeleportCheck = true
--         queueteleport("loadstring(game:HttpGet('...source'))()")
--       end
--     end)
--   这里把「传送队列」与「写 autoexec 入口」两个开关合并为 keepAlive 一个，
--   队列每次传送都重排（冷却 2 秒），不再用永久标志位锁死。
local TeleportCheck = false
local function keepState()
    if not Cfg.keepAlive then return TXT.KEEP_OFF_STATE end
    if not queueteleport then return '已开启（仅入口文件，执行器不支持传送队列）' end
    return '已开启（换服/传送可用）'
end
local function updatesaves()
    CfgSave()
end
local function setKeepAlive(v)
    Cfg.keepAlive = v and true or false
    Cfg.writeAE = Cfg.keepAlive     -- 两开关合并：开则都开，关则都清
    if Cfg.keepAlive then TeleportCheck = false end
    pcall(applyKeep)
    pcall(updatesaves)
end
genv.ZAV3_SetKeepAlive = setKeepAlive
-- 传送触发：IY 同构（每次传送都排，2 秒冷却防同一次多回调）
local function onTeleportIY(_)
    if not Cfg.keepAlive then return end
    if TeleportCheck then return end
    if not queueteleport then return end
    local now = tick()
    if (now - (genv.__zLastQueue or 0)) < 2 then return end
    genv.__zLastQueue = now
    TeleportCheck = true
    enqueue()
    -- IY 的 TeleportCheck 是永久标志；这里 3 秒后解锁，保证下一次传送还能排
    task.delay(3, function() TeleportCheck = false end)
end
local function enqueue()
    if not queueteleport then return false end
    local p = autoPayload()
    local ok = pcall(function() queueteleport(p) end)
    if not ok then ok = pcall(function() queueteleport(p, 'ZAV3') end) end
    if not ok then ok = pcall(function() queueteleport(p, 'ZAV3', true) end) end
    log(TXT.LOG_QUEUED, p)
    return ok
end
-- 统计入口文件实际存在几个（给状态栏 / 自检按钮用）
local function aeCount()
    if not FS_OK then return 0 end
    local n = 0
    local ps = {}
    for _, p in ipairs(AE_PATHS) do ps[#ps + 1] = p end
    ps[#ps + 1] = LOCAL_AE
    for _, p in ipairs(ps) do
        pcall(function()
            if isfile(p) then
                local ok, c = pcall(function() return readfile(p) end)
                if ok and type(c) == 'string' and #c > 20 then n = n + 1 end
            end
        end)
    end
    return n
end
-- ★ 修「关了又开就不行」：v16 关闭时 queueteleport('') 会污染执行器
--   队列状态（部分执行器把空串当成已消费/禁用，之后重排被忽略）。
--   v17 关闭只删入口文件，绝不再写空队列；打开时清冷却 + 立即重排 +
--   重写全部入口，一步不漏。
local function forceRebuildAuto()
    Cfg.keepAlive = true
    Cfg.writeAE = true
    CfgSave()
    genv.__zLastQueue = 0
    local okQ = enqueue()
    local n = writeAutoExec()
    local real = aeCount()
    setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
    setLabel(UI_AEState, TXT.AE_STATE .. TXT.KEEP_CHECK .. tostring(real) .. TXT.KEEP_CHECK_UNIT)
    notify(TXT.KEEP_REBUILD_OK .. tostring(real) .. TXT.KEEP_REBUILD_UNIT
        .. (okQ and '成功' or '不可用'), 5)
    return real
end
local function applyKeep()
    if Cfg.keepAlive then
        -- 重新打开时一定要清掉 2 秒冷却，否则紧接着的传送会被跳过
        genv.__zLastQueue = 0
        enqueue()
    else
        log(TXT.LOG_KEEP_OFF)
        -- 不调用 queueteleport('')：空串会让部分执行器后续排队失效
    end
    local n = writeAutoExec()
    setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
    setLabel(UI_AEState, TXT.AE_STATE .. (n > 0 and ('已写入 ' .. tostring(n) .. ' 处')
        or (Cfg.keepAlive and '未写入' or '已清除')))
end
-- ---------- UI 辅助 ----------
notify = function(s, d)
    s = tostring(s)
    local ok = pcall(function() Library:Notify(s, d or 3) end)
    if not ok then pcall(function() Library:Notify(s) end) end
end
setLabel = function(o, t)
    if not o then return end
    t = tostring(t)
    -- ★ 修「改键位不显示」：Linoria 的 AddButton / AddLabel 返回的是表对象，
    --   内部 TextLabel 藏在 .Button / .Label / .Main 下，直接 .Text 无效。
    --   多路径全试一遍，任一成功即可；失败也不抛错。
    pcall(function() o:Set(t) end)
    pcall(function() o:SetText(t) end)
    pcall(function() o.Text = t end)
    for _, k in ipairs({'Button','Label','Main','TextLabel','Title','Frame','Object'}) do
        pcall(function()
            local c = o[k]
            if c ~= nil and (type(c) == 'table' or type(c) == 'userdata') then
                pcall(function() c.Text = t end)
            end
        end)
    end
    pcall(function()
        if type(o) == 'table' then
            for _, v in pairs(o) do
                if (type(v) == 'userdata' or type(v) == 'table') then
                    pcall(function() v.Text = t end)
                end
            end
        end
    end)
end
local function tryAdd(tag, fn)
    local ok, err = pcall(fn)
    if not ok then log('控件跳过', tag, err) end
    return ok
end
local function putCfg(key, v)
    if type(key) == 'function' then key(v) else Cfg[key] = v end
end
local function addNum(box, idx, opts, key, onChanged)
    local o = {}
    for k, v in pairs(opts) do o[k] = v end
    local oldCb = o.Callback
    o.Callback = function(v)
        putCfg(key, v)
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
                    putCfg(key, n) CfgSave()
                    if oldCb then oldCb(n) end
                    if onChanged then onChanged(n) end
                end
            end,
        })
    end)
end
-- ---------- 加载浮层 ----------
local function splashShow(i, total)
    -- ★ 二次注入不显示加载动画
    if REINJECT or not MANUAL_FIRST then return end
    if not splashGui then
        pcall(function()
            local host = (type(gethui) == 'function' and gethui())
                or lp:FindFirstChild('PlayerGui') or game:GetService('CoreGui')
            splashGui = Instance.new('ScreenGui')
            splashGui.Name = 'ZAV3_加载浮层'
pcall(function() splashGui:SetAttribute('ZAV3_OWNED', true) end)            splashGui.ResetOnSpawn = false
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
    if Cfg.autoFit ~= false then
        local ok, f = pcall(autoFitFactor)
        if ok and type(f) == 'number' then v = math.max((Cfg.autoFitMin or 0.45), math.min(1.6, f)) end
    end
    Cfg.uiScale = v
    if scaleObj then pcall(function() scaleObj.Scale = v end) end
    if Cfg.autoFit ~= false and scaleObj and winFrame then
        pcall(function()
            local ax = (winFrame.AbsoluteSize.X or 0)
            if ax > 1 then
                local s2 = math.min(1.6, (UI_BASE_W or 560) / ax) * (Cfg.uiScale or 1)
                scaleObj.Scale = s2
            end
        end)
    end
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
        -- ★ 鼠标完全交给库自带的右SHIFT 渐隐逻辑，脚本不再写
        --   UIS.MouseIconEnabled（之前两边抢着设，正是光标藏不住的原因之一）
        if resizeHandle then resizeHandle.Visible = (not uiHidden) or (not Cfg.hideHandle) end
        if floatBtn then floatBtn.Visible = Cfg.floatOn end
    end)
end
-- ★ 库是「透明度渐变」隐藏，ScreenGui.Enabled 未必变 false，所以不能靠
--   轮询去猜显示状态。改成：输入/按钮【显式翻转】，轮询只补明确的隐藏信号。
local function markHidden(v)
    if uiHidden == v then return end
    uiHidden = v
    pcall(applyHiddenState)
end
local function syncHiddenFromLib()
    local hard = nil
    pcall(function() if libScreen then hard = (libScreen.Enabled == false) end end)
    pcall(function()
        if hard ~= true and winFrame and winFrame.Visible == false then hard = true end
    end)
    -- 只在库明确把界面关掉时补一次；不反向强制改回，避免渐变期间被拉回
    if hard == true and not uiHidden then markHidden(true) end
end
toggleUI = function()
    -- 浮动按钮点按：调库 + 显式翻转（库负责 UI/鼠标渐隐，我们只管箭头）
    local ok = pcall(function() Library:ToggleUI() end)
    if not ok then
        pcall(function()
            local g = Library.ScreenGui or (Library.Window and Library.Window.ScreenGui) or libScreen
            if g then g.Enabled = not g.Enabled end
        end)
    end
    markHidden(not uiHidden)
    task.delay(0.35, function() pcall(applyHiddenState) end)
end
-- ---------- 右下角四向箭头：直接挂进 winFrame 内部 ----------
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
-- ---------- UI watchdog：Linoria 的 ScreenGui 被清/禁用时自动挂回 ----------
local function startUIWatchdog()
    task.spawn(function()
        while true do
            task.wait(1)
            if genv.ZAV3_READY and libScreen and HOST then
                pcall(function()
                    if libScreen.Parent ~= HOST then
                        local ok = pcall(function() libScreen.Parent = HOST end)
                        if not ok then
                            -- 已被 Destroy，Parent 锁死：清标记让下次执行入口能重建
                            genv.ZAV3_READY = false
                            return
                        end
                    end
                    -- ★ 绝不碰 Enabled：库用右SHIFT 隐藏后，旧版 watchdog
                    --   每秒把它强行打开，UI 和鼠标就永远藏不住。
                    --   这里只挂回 Parent，显示/隐藏完全由库自己管。
                end)
                pcall(syncHiddenFromLib)
            end
        end
    end)
end
-- ---------- 手机快捷按钮（文字「攻击」，固定 46x46，永不隐藏）----------
local function buildFloat()
    if not HOST then return end
    pcall(function()
        floatGui = Instance.new('ScreenGui')
pcall(function() floatGui:SetAttribute('ZAV3_OWNED', true) end)        floatGui.Name = 'ZAV3_手机按钮'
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
    -- ===== 光环页 分组1：杀戮光环 =====
    tryAdd('光环总开关', function()
        Box:AddToggle('Enabled', {
            Text = TXT.SW_AURA, Default = Cfg.enabled, Tooltip = TXT.SW_AURA_TIP,
            Callback = function(v) Cfg.enabled = v CfgSave() end,
        })
    end)
    -- ★ 「自动点左键」移到最上面：光环页第一个分组、总开关正下方
    tryAdd('自动长按左键开关', function()
        Box:AddToggle('HoldLMB', {
            Text = TXT.SW_HOLD_LMB, Default = Cfg.holdLMB, Tooltip = TXT.SW_HOLD_LMB_TIP,
            Callback = function(v) setHoldLMB(v) end,
        })
    end)
    tryAdd('长按左键说明', function() Box:AddLabel(TXT.HOLD_LMB_INFO) end)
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
        Text = TXT.HPF, Default = Cfg.hitPerFrame, Min = 1, Max = 15, Rounding = 0,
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
    -- ===== 光环页 分组2：通用功能 =====
    tryAdd('飞行开关', function()
        GenBox:AddToggle('FlyOn', {
            Text = TXT.SW_FLY, Default = Cfg.flyOn, Tooltip = TXT.SW_FLY_TIP,
            Callback = function(v)
                Cfg.flyOn = v CfgSave()
                if v then pcall(startFly) else pcall(stopFly) end
            end,
        })
    end)
    addNum(GenBox, 'FlySpeed', {
        Text = TXT.FLY_SPEED, Default = Cfg.flySpeed, Min = 1, Max = 20, Rounding = 0,
        Tooltip = TXT.FLY_SPEED_TIP,
    }, 'flySpeed', function() if Cfg.flyOn then pcall(startFly) end end)
    tryAdd('防挂机开关', function()
        GenBox:AddToggle('AfkOn', {
            Text = TXT.SW_AFK, Default = Cfg.afkOn, Tooltip = TXT.SW_AFK_TIP,
            Callback = function(v) Cfg.afkOn = v CfgSave() end,
        })
    end)
    tryAdd('清理残留飞行按钮', function()
        GenBox:AddButton({
            Text = TXT.FLY_CLEAN, Tooltip = TXT.FLY_CLEAN_TIP,
            Func = function() cleanFlyResidue() end,
        })
    end)
    tryAdd('穿墙开关', function()
        GenBox:AddToggle('NoclipOn', {
            Text = TXT.SW_NOCLIP, Default = Cfg.noclipOn, Tooltip = TXT.SW_NOCLIP_TIP,
            Callback = function(v)
                Cfg.noclipOn = v CfgSave()
                if v then pcall(startNoclip) else pcall(stopNoclip) end
            end,
        })
    end)
    tryAdd('枪无后坐力开关', function()
        GenBox:AddToggle('NoRecoilOn', {
            Text = TXT.SW_NORECOIL, Default = Cfg.noRecoilOn, Tooltip = TXT.SW_NORECOIL_TIP,
            Callback = function(v) setNoRecoil(v) end,
        })
    end)
    tryAdd('通用状态', function() UI_GenSt = GenBox:AddLabel(TXT.GEN_ST) end)
    tryAdd('通用说明1', function() GenBox:AddLabel(TXT.GEN_INFO1) end)
    tryAdd('通用说明2', function() GenBox:AddLabel(TXT.GEN_INFO2) end)
    -- ===== 光环页 分组3：跳波 =====
    tryAdd('跳波开关', function()
        WaveBox:AddToggle('WaveOn', {
            Text = TXT.SW_WAVE, Default = Cfg.waveOn, Tooltip = TXT.SW_WAVE_TIP,
            Callback = function(v) Cfg.waveOn = v CfgSave() end,
        })
    end)
    addNum(WaveBox, 'WaveInterval', {
        Text = TXT.WAVE_IV, Default = Cfg.waveInterval, Min = 0.2, Max = 5, Rounding = 2,
        Tooltip = TXT.WAVE_IV_TIP,
    }, 'waveInterval')
    tryAdd('跳波状态', function() UI_WaveSt = WaveBox:AddLabel(TXT.WAVE_ST) end)
    tryAdd('跳波说明1', function() WaveBox:AddLabel(TXT.WAVE_INFO1) end)
    tryAdd('跳波说明2', function() WaveBox:AddLabel(TXT.WAVE_INFO2) end)
    -- ===== 光环页 分组4：自动（E/R/Q/F + 升级血量C + 升级V）=====
    tryAdd('自动按键总开关', function()
        local tryAdd = function(nm, fn)
    local okR, v = pcall(fn)
    if not okR then UI_Errs[#UI_Errs + 1] = nm end
    return okR and v or nil
end
AutoBox:AddToggle('AutoKeyOn', {
            Text = TXT.AUTO_MASTER, Default = Cfg.autoKeyOn, Tooltip = TXT.AUTO_MASTER_TIP,
            Callback = function(v) Cfg.autoKeyOn = v CfgSave() end,
        })
    end)
    addNum(AutoBox, 'AutoKeyInterval', {
        Text = TXT.AUTO_IV, Default = Cfg.autoKeyInterval, Min = 0.2, Max = 5, Rounding = 2,
        Tooltip = TXT.AUTO_IV_TIP,
    }, 'autoKeyInterval')
    local slots = {
        { s = 'E', t = TXT.AUTO_SLOT_E },
        { s = 'R', t = TXT.AUTO_SLOT_R },
        { s = 'Q', t = TXT.AUTO_SLOT_Q },
        { s = 'F', t = TXT.AUTO_SLOT_F },
        { s = 'C', t = TXT.AUTO_SLOT_C },
        { s = 'V', t = TXT.AUTO_SLOT_V },
    }
    for _, it in ipairs(slots) do
        local slot = it.s
        tryAdd('自动动作开关 ' .. slot, function()
            AutoBox:AddToggle('Slot_' .. slot, {
                Text = it.t, Default = (Cfg.slotOn[slot] ~= false), Tooltip = TXT.AUTO_SLOT_TIP,
                Callback = function(v) Cfg.slotOn[slot] = v CfgSave() end,
            })
        end)
        tryAdd('键位映射 ' .. slot, function()
            UI_MapBtns[slot] = AutoBox:AddButton({
                Text = mapBtnText(slot), Tooltip = TXT.AUTO_MAP_TIP,
                Func = function()
                    recordingSlot = slot
                    pcall(function() setLabel(UI_MapBtns[slot], TXT.AUTO_MAP_GO) end)
                    pcall(function()
                        if UI_MapLbls[slot] then setLabel(UI_MapLbls[slot], TXT.AUTO_MAP_GO) end
                    end)
                    notify(TXT.AUTO_MAP_GO, 3)
                end,
            })
        end)
        -- ★ 独立 Label：按钮文字改不动时，这一行一定显示改后的键
        tryAdd('键位显示 ' .. slot, function()
            UI_MapLbls[slot] = AutoBox:AddLabel(TXT.AUTO_KEY_LBL .. tostring(Cfg.keyMap[slot] or '?'))
        end)
        -- ★ 每个动作后面跟自己的间隔滑块（setter 写 slotIv[slot]）
        addNum(AutoBox, 'SlotIv_' .. slot, {
            Text = slot .. TXT.AUTO_SLOT_IV, Default = Cfg.slotIv[slot] or 0.5,
            Min = 0.1, Max = 5, Rounding = 2, Tooltip = TXT.AUTO_SLOT_IV_TIP,
        }, function(v) Cfg.slotIv[slot] = v end)
    end
    tryAdd('自动瞄准', function()
        Box:AddToggle('AutoAim', {
            Text = TXT.SW_AIM, Default = Cfg.autoAim, Tooltip = TXT.SW_AIM_TIP,
            Callback = function(v) Cfg.autoAim = v and true or false CfgSave() end,
        })
    end)
    tryAdd('自动状态', function() UI_AutoSt = tryAdd('st', function() return AutoBox:AddLabel(TXT.AUTO_ST) end) end)
    tryAdd('自动说明1', function() tryAdd('i1', function() return AutoBox:AddLabel(TXT.AUTO_INFO1) end) end)
    tryAdd('自动说明2', function() tryAdd('i2', function() return AutoBox:AddLabel(TXT.AUTO_INFO2) end) end)
    tryAdd('自动说明3', function() tryAdd('i3', function() return AutoBox:AddLabel(TXT.AUTO_INFO3) end) end)
    -- ===== 设置页左：自动注入 =====
    tryAdd('自动注入开关', function()
        SetBox:AddToggle('KeepAlive', {
            Text = TXT.SW_KEEP, Default = Cfg.keepAlive, Tooltip = TXT.SW_KEEP_TIP,
            Callback = function(v) pcall(function() setKeepAlive(v) end) end,
        })
    end)
    tryAdd('入口文件开关', function()
        SetBox:AddToggle('WriteAE', {
            Text = TXT.SW_AE, Default = Cfg.writeAE, Tooltip = TXT.SW_AE_TIP,
            Callback = function(v) pcall(function() setKeepAlive(v) end) end,
        })
    end)
    tryAdd('自动注入状态', function()
        UI_KeepState = SetBox:AddLabel(TXT.KEEP_STATE .. keepState())
    end)
    tryAdd('入口文件状态', function()
        UI_AEState = SetBox:AddLabel(TXT.AE_STATE .. '检测中')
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
    tryAdd('注入说明6', function() SetBox:AddLabel(TXT.KEEP_INFO6) end)
    tryAdd('注入说明7', function() SetBox:AddLabel(TXT.KEEP_INFO7) end)
    tryAdd('注入说明8', function() SetBox:AddLabel(TXT.KEEP_INFO8) end)
    tryAdd('注入说明9', function() SetBox:AddLabel(TXT.KEEP_INFO9) end)
    tryAdd('网址自检', function()
        SetBox:AddButton({
            Text = TXT.AE_CHECK, Tooltip = TXT.AE_CHECK_TIP,
            Func = function()
                local ok, r = pcall(function() return game:HttpGet(Cfg.autoUrl) end)
                if ok and type(r) == 'string' then
                    notify(TXT.AE_CHECK_OK .. tostring(#r) .. TXT.AE_CHECK_UNIT, 6)
                else
                    notify(TXT.AE_CHECK_FAIL, 6)
                end
            end,
        })
    end)
    tryAdd('强制重建自动注入', function()
        SetBox:AddButton({
            Text = TXT.KEEP_REBUILD, Tooltip = TXT.KEEP_REBUILD_TIP,
            Func = function() forceRebuildAuto() end,
        })
    end)
    tryAdd('入口数量自检', function()
        SetBox:AddButton({
            Text = TXT.KEEP_CHECK_BTN,
            Func = function()
                local n = aeCount()
                setLabel(UI_AEState, TXT.AE_STATE .. TXT.KEEP_CHECK .. tostring(n) .. TXT.KEEP_CHECK_UNIT)
                notify(TXT.KEEP_CHECK .. tostring(n) .. TXT.KEEP_CHECK_UNIT, 4)
            end,
        })
    end)
    tryAdd('重新排队', function()
        SetBox:AddButton({
            Text = TXT.KEEP_REQUEUE,
            Func = function()
                genv.__zLastQueue = 0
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
    tryAdd('隐藏方式说明1', function() UiBox:AddLabel(TXT.KEY_LBL) end)
    tryAdd('隐藏方式说明2', function() UiBox:AddLabel(TXT.KEY_INFO) end)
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
                Cfg.zombieCd, Cfg.hitPerFrame = 0, 15
                Cfg.speedOn, Cfg.weaponFireRate = true, 0.01
                Cfg.equipOn, Cfg.lastWeapon = false, ''
                Cfg.flyOn, Cfg.flySpeed = false, 2
                Cfg.afkOn = true
                Cfg.autoKeyOn, Cfg.autoKeyInterval = false, 0.5
                Cfg.slotIv = { E = 0.5, R = 0.5, Q = 0.5, F = 0.5, C = 0.5, V = 0.5 }
                Cfg.holdLMB = false
                pcall(function() sendLMB(false) end)
                slotNext = {}
                Cfg.keyMap = { E = 'E', R = 'R', Q = 'Q', F = 'F', C = 'C', V = 'V' }
                Cfg.slotOn = { E = true, R = true, Q = true, F = true, C = true, V = true }
                Cfg.noclipOn, Cfg.noRecoilOn = false, false
                Cfg.waveOn, Cfg.waveInterval = false, 0.5
                Cfg.keepAlive, Cfg.writeAE, Cfg.autoUrl = true, true, DEFAULT_URL
                Cfg.uiScale, Cfg.hideHandle = 1.0, true
                Cfg.floatOn, Cfg.fx, Cfg.fy = true, 0.02, 0.72
                Cfg.colors = { bg = {30, 33, 39}, line = {52, 58, 68},
                    text = {198, 246, 132}, accent = {56, 128, 160} }
                stopFly() stopNoclip() restoreNoRecoil()
                CfgSave() applyKeep() pcall(applyScale) pcall(applyColors) pcall(boostGun)
                pcall(function()
                    if Toggles then
                        if Toggles.Enabled then Toggles.Enabled:SetValue(true) end
                        if Toggles.SpeedOn then Toggles.SpeedOn:SetValue(true) end
                        if Toggles.EquipOn then Toggles.EquipOn:SetValue(false) end
                        if Toggles.FlyOn then Toggles.FlyOn:SetValue(false) end
                        if Toggles.AfkOn then Toggles.AfkOn:SetValue(true) end
                        if Toggles.AutoKeyOn then Toggles.AutoKeyOn:SetValue(false) end
                        if Toggles.HoldLMB then Toggles.HoldLMB:SetValue(false) end
                        for _, s in ipairs({'E','R','Q','F','C','V'}) do
                            if Toggles['Slot_' .. s] then Toggles['Slot_' .. s]:SetValue(true) end
                        end
                        if Toggles.NoclipOn then Toggles.NoclipOn:SetValue(false) end
                        if Toggles.NoRecoilOn then Toggles.NoRecoilOn:SetValue(false) end
                        if Toggles.WaveOn then Toggles.WaveOn:SetValue(false) end
                        if Toggles.KeepAlive then Toggles.KeepAlive:SetValue(true) end
                        if Toggles.WriteAE then Toggles.WriteAE:SetValue(true) end
                        if Toggles.FloatOn then Toggles.FloatOn:SetValue(true) end
                        if Toggles.HideHandle then Toggles.HideHandle:SetValue(true) end
                    end
                    if Options then
                        if Options.Range then Options.Range:SetValue(0) end
                        if Options.AuraInterval then Options.AuraInterval:SetValue(0.15) end
                        if Options.ZombieCd then Options.ZombieCd:SetValue(0) end
                        if Options.HitPerFrame then Options.HitPerFrame:SetValue(15) end
                        if Options.WeaponFireRate then Options.WeaponFireRate:SetValue(0.01) end
                        if Options.FlySpeed then Options.FlySpeed:SetValue(2) end
                        if Options.AutoKeyInterval then Options.AutoKeyInterval:SetValue(0.5) end
                        for _, s2 in ipairs({'E','R','Q','F','C','V'}) do
                            if Options['SlotIv_' .. s2] then Options['SlotIv_' .. s2]:SetValue(0.5) end
                        end
                        if Options.WaveInterval then Options.WaveInterval:SetValue(0.5) end
                        if Options.UiScale then Options.UiScale:SetValue('1') end
                    end
                end)
                setLabel(UI_KeepState, TXT.KEEP_STATE .. keepState())
                setLabel(UI_SpeedLbl, TXT.SPEED_MOD)
                refreshGunLabel()
                refreshMapBtns()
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
                    'SkipVote', tostring(SkipVote and SkipVote:GetFullName() or '缺失'),
                    '枪配置', tostring(GUN.client ~= nil), '当前枪', tostring(curToolName()),
                    '自动按键', tostring(Cfg.autoKeyOn), '队列', tostring(queueteleport ~= nil),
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
    if genv.__zHookedJob == game.JobId then return end
    genv.__zHookedJob = game.JobId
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
        GunFire:FireServer(curInternal(), hr.CFrame.Position + originOffset, aimDir())
    end)
    genv.__zSelf = false
end
local function startLoops()
    local cd, queue, qHead, acc = {}, {}, 1, 0
    local uacc, lastClean, lastHit = 0, tick(), 0
    Run.Heartbeat:Connect(function(dt)
        uacc = uacc + dt
        if uacc >= 0.25 then
            uacc = 0
            if uiHidden then pcall(applyHiddenState) end
        end
        -- ★ 杀戮光环（v8 真链路 + 范围 / 冷却 / 独立间隔）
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
            -- ★ v20：统一硬夹 15，不再绑「改武器攻击速度」开关
            local lim = math.max(1, math.min(15, math.floor(Cfg.hitPerFrame or 15)))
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
                    .. '　本轮命中：' .. tostring(lastHit)
                    .. '　每帧上限：' .. tostring(math.max(1, math.min(15, math.floor(Cfg.hitPerFrame or 15)))))
                setLabel(UI_GenSt, '飞行：' .. (Cfg.flyOn and '朝视角方向' or '关')
                    .. '　防挂机：' .. (Cfg.afkOn and '开' or '关')
                    .. '　穿墙：' .. (Cfg.noclipOn and '开' or '关')
                    .. '　无后坐：' .. (Cfg.noRecoilOn and '开' or '关'))
                setLabel(UI_WaveSt, '跳波：' .. (Cfg.waveOn and '开' or '关')
                    .. '　间隔：' .. tostring(Cfg.waveInterval))
                setLabel(UI_AutoSt, '自动按键：' .. (Cfg.autoKeyOn and '开' or '关')
                    .. '　长按左键：' .. (Cfg.holdLMB and '开' or '关')
                    .. '　各槽位独立间隔')
            end)
            lastHit = 0
        end
    end)
    -- 武器速度：每秒重试接管；只在 speedOn 时归零+改写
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
            if Cfg.noRecoilOn then pcall(applyNoRecoil) end
        end
    end)
    -- ★ 跳波：开启时按间隔重复 SkipVote:FireServer(true)
    task.spawn(function()
        while true do
            task.wait(math.max(0.2, Cfg.waveInterval or 0.5))
            if not Cfg.waveOn then continue end
            if not SkipVote then SkipVote = findRemote('WaveRemotes', 'SkipVote') end
            if not SkipVote then continue end
            genv.__zSelf = true
            pcall(function() SkipVote:FireServer(true) end)
            genv.__zSelf = false
        end
    end)
    -- 自动装备最后一个武器（每 1 秒）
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
                    pcall(function() setLabel(UI_LastLbl, TXT.LAST_NOW .. tostring(t.Name)) end)
                end
            end
        end
    end)
    -- 一次性把旧版「全部挂角色」的其余工具放回背包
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
    -- ★ 自动按键：每个槽位按【自己的】slotIv 独立计时，互不等待
    task.spawn(function()
        while true do
            task.wait(0.05)
            if not Cfg.autoKeyOn then continue end
            local now = tick()
            for _, slot in ipairs({'E','R','Q','F','C','V'}) do
                if Cfg.slotOn[slot] then
                    local iv = math.max(0.1, tonumber(Cfg.slotIv[slot]) or 0.5)
                    if now >= (slotNext[slot] or 0) then
                        slotNext[slot] = now + iv
                        pcall(function() tapKey(Cfg.keyMap[slot]) end)
                    end
                end
            end
        end
    end)
    -- ★ 自动长按左键：按住不放，每 0.4 秒补一次 down，绝不发 up
    task.spawn(function()
        while true do
            task.wait(0.4)
            if Cfg.holdLMB then
                pcall(function() sendLMB(true) end)
            end
        end
    end)
    -- ★ 防挂机：Idled 时用 VirtualUser 模拟右键按下/抬起（全文零 print）
    pcall(function()
        if genv.__zAfkHooked then return end
        genv.__zAfkHooked = true
        local vu = game:GetService('VirtualUser')
        lp.Idled:Connect(function()
            if not Cfg.afkOn then return end
            pcall(function()
                local cam = workspace.CurrentCamera
                local cf = cam and cam.CFrame
                vu:Button2Down(Vector2.new(0, 0), cf)
                task.wait(1)
                vu:Button2Up(Vector2.new(0, 0), cf)
            end)
        end)
        if Cfg.afkOn then
            pcall(function()
                game:GetService('StarterGui'):SetCore('SendNotification', {
                    Title = TXT.AFK_OK, Text = TXT.SW_AFK_TIP, Duration = 5,
                })
            end)
        end
    end)
    -- 入口文件守护：被注入器清掉就立刻重写（只写一行短代码）
    task.spawn(function()
        while true do
            task.wait(5)
            if Cfg.keepAlive and Cfg.writeAE and FS_OK then
                pcall(function()
                    local p = AE_PATHS[1]
                    if not isfile(p) then writefile(p, oneLine() .. '\n') end
                end)
            end
        end
    end)
end
-- ---------- 输入：键位录制 + 跟随库自带右SHIFT ----------
local function installKeys()
    UIS.InputBegan:Connect(function(inp, gp)
        local k = inp.KeyCode
        -- 槽位键位映射录制
        if recordingSlot then
            if inp.UserInputType == Enum.UserInputType.Keyboard and k and k.Name and k.Name ~= 'Unknown' then
                Cfg.keyMap[recordingSlot] = k.Name
                local done = recordingSlot
                recordingSlot = nil
                CfgSave()
                refreshMapBtns()
                notify(TXT.AUTO_MAP_OK .. done .. ' -> ' .. k.Name, 3)
            end
            return
        end
        -- ★ 右SHIFT 由库自己处理（UI + 鼠标渐隐）。这里【不 toggle、不吞输入】，
        --   只把我们的隐藏状态跟着翻一次，用来收起四向箭头。
        if k == Enum.KeyCode.RightShift then
            markHidden(not uiHidden)
            task.delay(0.35, function() pcall(applyHiddenState) end)
            task.delay(0.8, function() pcall(syncHiddenFromLib) end)
            return
        end
        if gp then return end
    end)
    -- 任何方式（库快捷键 / 设置页 / 浮动按钮）隐藏都能跟上
    task.spawn(function()
        while true do
            task.wait(0.25)
            pcall(syncHiddenFromLib)
        end
    end)
end
-- ---------- 3 秒分阶段加载（大厅不卡）----------
local steps = {}
steps[1] = function()
    if MANUAL_FIRST then splashShow(1, 6) end
end
steps[2] = function()
    local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
    for attempt = 1, 10 do
        splashShow(2, 6)
        local okLib, lib = pcall(function()
            return loadstring(game:HttpGet(repo .. 'Library.lua'))()
        end)
        if okLib and type(lib) == 'table' then
            Library = lib
            pcall(function() ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))() end)
            pcall(function() SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))() end)
            log(TXT.LIB_OK)
            return
        end
        -- ★ 屏幕文字，不是 print / warn；全静默下也能看见失败原因
        pcall(function()
            if splashLbl then splashLbl.Text = TXT.LIB_RETRY .. ' ' .. tostring(attempt) .. '/10' end
        end)
        log(TXT.LIB_FAIL, lib, '次数', attempt)
        task.wait(1.2)
    end
    pcall(function()
        if splashLbl then splashLbl.Text = TXT.LIB_GIVEUP end
    end)
end
steps[3] = function()
    splashShow(3, 6)
    if not Library then return end
    local function safeBuild()
    Window = Library:CreateWindow({
        Title = TXT.NOTIFY_TITLE,
        Center = true,
        AutoShow = true,
        TabPadding = 8,
        MenuFadeTime = 0.2,
    })
    Tabs = {
        Main = Window:AddTab(TXT.TAB_MAIN),
        Settings = Window:AddTab(TXT.TAB_SET),
    }
    -- ★ 都在光环栏目里：杀戮光环 / 通用功能 / 跳波 / 自动（新增）
    Box = Tabs.Main:AddLeftGroupbox(TXT.GBOX_AURA)
    GenBox = Tabs.Main:AddLeftGroupbox(TXT.GBOX_GEN)
    WaveBox = Tabs.Main:AddRightGroupbox(TXT.GBOX_WAVE)
    AutoBox = Tabs.Main:AddRightGroupbox(TXT.GBOX_AUTO)
    SetBox = Tabs.Settings:AddLeftGroupbox(TXT.GBOX_SET)
    UiBox = Tabs.Settings:AddRightGroupbox(TXT.GBOX_UI)
    -- ★ 只有窗口真的建出来，才允许后面的入口执行被防重挡掉
    -- ★ v22：注册停机函数，供「二次注入替换旧实例」与设置页按钮调用
    genv.ZAV3_STOP = function(reason)
        pcall(function()
            local conns = genv.ZAV3_CONNS
            if type(conns) == 'table' then
                for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            end
            genv.ZAV3_CONNS = {}
        end)
        pcall(function()
            for _, g in ipairs({ 'ZAV3_加载浮层', 'ZAV3_手柄', 'ZAV3_浮动按钮' }) do
                local pools = {}
                pcall(function() pools[#pools + 1] = gethui() end)
                pools[#pools + 1] = game:GetService('CoreGui')
                pools[#pools + 1] = lp:FindFirstChild('PlayerGui')
                for _, pp in ipairs(pools) do
                    pcall(function()
                        local o = pp and pp:FindFirstChild(g)
                        if o then o:Destroy() end
                    end)
                end
            end
        end)
        pcall(function() if Library and Library.Destroy then Library:Destroy() end end)
        pcall(function() if winFrame then winFrame:Destroy() end end)
pcall(function()
	local svc = game:GetService
	for _,cg in ipairs({svc('CoreGui'), svc('Players').LocalPlayer:WaitForChild('PlayerGui')}) do
		for _,g in ipairs(cg:GetChildren()) do
			if g:IsA('ScreenGui') then
				local nm = tostring(g.Name or '')
				local kill = nm:find('ZAV3') or g:GetAttribute('ZAV3_OWNED')
				if not kill and nm == 'main' then
					for _,d in ipairs(g:GetDescendants()) do
						if d:IsA('TextLabel') and tostring(d.Text or ''):find('杀戮光环') then kill = true break end
					end
				end
				if kill then pcall(function() g:Destroy() end) end
			end
		end
	end
	for _,o in ipairs(workspace.CurrentCamera:GetChildren()) do
		if o:IsA('UIScale') or tostring(o.Name or ''):find('ZAV3') then pcall(function() o:Destroy() end) end
	end
end)        if reason ~= 'reinject' then
            pcall(function() genv.KillAuraEnabled = false end)
            pcall(function()
                local c = curChar()
                if c then
                    local h = c:FindFirstChildOfClass('Humanoid')
                    if h then pcall(function() h.PlatformStand = false end) end
                    local an = c:FindFirstChild('Animate')
                    if an then an.Disabled = false end
                    for _, b in ipairs(c:GetDescendants()) do
                        if b:IsA('BodyVelocity') or b:IsA('BodyGyro') or b:IsA('BodyPosition') then
                            pcall(function() b:Destroy() end)
                        end
                    end
                end
            end)
            genv.ZAV3_LOADED = false
            genv.ZAV3_REINJECT = 0
        end
    end
    genv.ZAV3_READY = true
    log(TXT.WIN_OK)
    end
    local okB, errB = pcall(safeBuild)
    if not okB then
        genv.ZAV3_UI_ERR = tostring(errB)
        pcall(splashHide)
        pcall(function() notify('UI 构建异常', '核心功能仍在运行', 6) end)
    elseif #UI_Errs > 0 then
        genv.ZAV3_UI_SKIP = table.concat(UI_Errs, ',')
    end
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
    startUIWatchdog()
    buildFloat()
    pcall(applyColors)
    pcall(applyHiddenState)
    installKeys()
    log('宿主定位完成', tostring(HOST and HOST.Name or '未知'), tostring(winFrame ~= nil))
end
steps[6] = function()
    if not Library then
        pcall(function()
            if splashLbl then splashLbl.Text = TXT.UI_MANUAL end
        end)
        return
    end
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
        if Cfg.flyOn then startFly() end
        if Cfg.noclipOn then startNoclip() end
        if Cfg.noRecoilOn then applyNoRecoil() end
    end)
    pcall(function()
        lp.OnTeleport:Connect(onTeleportIY)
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
genv.ZAV3_CONNS = genv.ZAV3_CONNS or {}
local waitStep = (REINJECT or not MANUAL_FIRST) and 0.05 or STEP_WAIT
task.spawn(function()
    for i, fn in ipairs(steps) do
        local ok, err = pcall(fn)
        if not ok then log('加载段失败', i, err) end
        if i < #steps then task.wait(waitStep) end
    end
    -- ★ 「有时候加载不出来」：6 段跑完仍未 READY（库拉取失败 / 窗口没建出来）
    --   就清掉构建锁，延迟 3 秒自举重新执行入口那一行，最多 3 次。
    --   入口本身仍是一行短 loadstring，不会被执行器截断。
    pcall(function()
        if genv.ZAV3_READY then return end
        genv.__zBootTry = (genv.__zBootTry or 0) + 1
        if genv.__zBootTry > 3 then return end
        if splashLbl then splashLbl.Text = TXT.BOOT_RETRY .. ' ' .. tostring(genv.__zBootTry) .. '/3' end
        task.delay(3, function()
            pcall(function()
                if genv.ZAV3_READY then return end
                genv.ZAV3_BUILD_JOB = nil
                genv.ZAV3_BUILD_T = 0
                local r = game:HttpGet(Cfg.autoUrl)
                if type(r) == 'string' and #r > 1000 then
                    local f = loadstring(r)
                    if f then pcall(f) end
                end
            end)
        end)
    end)
end)
