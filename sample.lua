-- test_ui_sample.lua
-- サンプル: GitHub doihi/test_ui の library.lua (Liquid Glass edition) を使う
-- 実行環境: Roblox executor / Studio (loadstring + game:HttpGet が使える環境)
-- ライブラリの実際の API のみを使用しています。

local Library

do
    local URL = "https://raw.githubusercontent.com/doihi/test_ui/main/library.lua"
    local Source = game:HttpGet(URL)

    -- このライブラリはトップレベルで return しない (loadstring(Source)() は nil を返す)。
    -- 読み込むと getgenv().Library を設定するので、そちらから取得する。
    loadstring(Source)()
    Library = (getgenv and getgenv().Library) or (shared and shared.Library)
    assert(Library ~= nil, "library.lua の読み込みに失敗しました (URL/ネットワーク/HttpGet を確認)")
end

--// ---------- テーマ (任意。スキーム色を変えてから UpdateColorsUsingRegistry) ----------
-- Library.Scheme.BackgroundColor = Color3.fromRGB(14, 16, 22)      -- 既定値
-- Library.Scheme.MainColor = Color3.fromRGB(32, 36, 46)            -- 既定値
-- Library.Scheme.AccentColor = Color3.fromRGB(125, 85, 255)        -- 既定値 (violet)
-- Library.Scheme.SecondaryAccentColor = Color3.fromRGB(180, 200, 255)
-- Library.Scheme.OutlineColor = Color3.fromRGB(62, 68, 84)
-- Library.Scheme.FontColor = Color3.new(1, 1, 1)
-- Library.Scheme.Font = Font.fromEnum(Enum.Font.Gotham)            -- 既定値
-- Library.Scheme.RedColor = Color3.fromRGB(255, 50, 50)
-- Library.Scheme.BlueColor = Color3.fromRGB(80, 155, 255)
-- Library.IsLightTheme = false
-- Library:UpdateColorsUsingRegistry()

--// ---------- Window ----------
-- WindowInfo の主な項目 (Library:Validate で Templates.Window にマージ):
--   Title="No Title", SplashTitle=nil, Footer="No Footer", CopyableFooter=true,
--   Position=UDim2.fromOffset(6,6), Size=UDim2.fromOffset(720,600) (最小 480x360, Center で中央),
--   Icon=nil, IconSize=UDim2.fromOffset(30,30), AutoShow=true, Center=true, Resizable=true,
--   Minimizable=true, MinimizedWidth=300, MinimizedSubtitle="",
--   CornerRadius=16 (最大20), PanelTransparency=0.9, NotifySide="Right",
--   DisableSearch=false, SearchbarSize=UDim2.fromScale(1,1), GlobalSearch=false,
--   FuzzySearch=true, SearchValues=true, SearchKeybind=Enum.KeyCode.F, DisableSearchKeybind=false,
--   DisableNotificationBell=false, ShowCustomCursor=true, ToggleKeybind=Enum.KeyCode.RightControl,
--   Snapping=false, SnapDistance=28, SnapMargin=8, SnapAvoidCoreGui=true,
--   EnableSidebarResize=false, EnableCompacting=true, SidebarCompacted=false, MinContainerWidth=256,
--   MinSidebarWidth=128, SidebarCompactWidth=48, SidebarCollapseThreshold=0.5,
--   Shadow=true, ShadowTransparency=0.5, ShadowSize=26, ShadowOffset=Vector2.new(0,6), ShadowColor="DarkColor",
--   Glow=false, Gradient=false, BackgroundImage="", BackgroundVideo=nil,
--   FullscreenBackground=false, Font=Enum.Font.Gotham,
--   TabTransitionTime=0.22, TabSwipeOffset=26, TabSwipeFrom="right",
--   TabButtonsStyle={ Gap=4, Padding=6, CornerRadius=12, Indicator=false, ... },
--   Animations={ ToggleWindow=true, TabSwitch=false, Groupbox=false, Dropdown=false, KeyPicker=false, ButtonClick=true, SubTabUnderline=true }
local Window = Library:CreateWindow({
    Title = "Liquid Glass",          -- タイトルバーのテキスト (TextSize 20)
    Footer = "glass edition",        -- フッター (TextSize 14; 文字列 or { {Text=, Copyable=, CopyText=}, ... })
    Icon = "layers",                 -- 任意。Lucide アイコン名 / rbxassetid:// / URL など
    Size = UDim2.fromOffset(720, 600),
    Center = true,
    CornerRadius = 16,
    PanelTransparency = 0.9,         -- 3パネル共通 (Window:SetPanelTransparency でも変更可)
    NotifySide = "Right",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Minimizable = true,
    Resizable = true,
})

--// ---------- タブ ----------
-- アイコンのみの下部ピル型タブストリップ。Window:AddTab(Name, Icon, Description)
-- または Window:AddTab({ Name=, Icon=, Description=, Tooltip=, Order=, Layout="Dual"/"Single" })
local MainTab = Window:AddTab("Main", "home", "primary tab")
local VisualsTab = Window:AddTab("Visuals", "eye")
local MiscTab = Window:AddTab({ Name = "Misc", Icon = "settings", Description = "miscellaneous" })

--// ---------- グループボックス ----------
-- 2カラム (Side=1 左 / Side=2 右)。Name, IconName, Visible, Collapsed, DisableCollapsing
local Combat = MainTab:AddLeftGroupbox("Combat", "sword")
local CombatRight = MainTab:AddRightGroupbox("Info", "info")

--// Toggle (トグル = 32x18 ピルスイッチ; ON 時アクセント色 + 白ボール)
local Aimbot = Combat:AddToggle("Aimbot", {
    Text = "Aimbot",
    Default = true,
    Risky = false,          -- true でラベルが赤 (RedColor)
    Disabled = false,
    Tooltip = "近くの敵を自動で攻撃します",  -- 任意
    Callback = function(Value)
        print("Aimbot:", Value)
    end,
    Changed = function(Value) end,           -- 任意
})

Combat:AddToggle("DisabledToggle", { Text = "Disabled toggle", Disabled = true })
Combat:AddToggle("RiskyToggle", { Text = "Risky toggle", Risky = true })

--// アドオン: KeyPicker / ColorPicker (トグルの右側に追加)
Aimbot:AddKeyPicker("AimbotKey", {
    Default = "E",              -- キー名 (MB1/MB2/MB3, LCtrl, LShift, ... も可)
    Mode = "Toggle",            -- "Always" | "Toggle" | "Hold"
    SyncToggleState = false,
    Callback = function(Value) end,
    ChangedCallback = function(Value, Mode) end,
})
Aimbot:AddColorPicker("AimbotColor", {
    Default = Color3.fromRGB(255, 80, 80),
    Callback = function(Value) end,   -- Color3
})

--// Slider
local FOV = Combat:AddSlider("FOV", {
    Text = "FOV",
    Default = 90,
    Min = 10,
    Max = 120,
    Rounding = 0,               -- 小数点以下桁数
    Prefix = "",
    Suffix = " deg",            -- 値の右側に表示
    Compact = false,            -- true で 1行コンパクト + 値はバー内中央
    Disabled = false,
    AllowRightClickInput = true,-- 右クリックで数値入力
    Callback = function(Value) end,
})
Combat:AddSlider("Compact", { Text = "Compact", Default = 5, Min = 0, Max = 10, Compact = true })

--// Input (テキストボックス; Numeric / Finished / Placeholder / ClearTextOnFocus ...)
local NameInput = Combat:AddInput("NameInput", {
    Text = "Name",
    Default = "hello",
    Placeholder = "type here",
    Numeric = false,
    Finished = false,           -- true で Enter/focus out 時のみ Callback
    ClearTextOnFocus = true,
    ClearTextOnBlur = false,
    AllowEmpty = true,
    EmptyReset = "---",
    Callback = function(Value) end,
})
Combat:AddInput("NumericInput", { Text = "Numeric", Default = "10", Numeric = true, Finished = true })

--// Button (21px; CornerRadius/2=8; MainColor 65% + 1px枠; Risky で赤文字; Disabled で dim)
Combat:AddButton({ Text = "Run", Tooltip = "Run the thing", Func = function() end })
Combat:AddButton({ Text = "Dual", Func = function() end })
    :AddButton({ Text = "Sub", Func = function() end })   -- 同じ行に2つ並ぶ
Combat:AddButton({ Text = "Disabled button", Disabled = true })
Combat:AddButton("Simple", function() end)                -- 簡易形式

--// Divider / Label
Combat:AddDivider("section")                              -- または { Text=, MarginTop=, MarginBottom= }
Combat:AddDivider()                                       -- テキスト無しの罫線
Combat:AddLabel("a plain label")                          -- または { Text=, DoesWrap=, Size=14, Badge="NEW" }
local StatusLabel = Combat:AddLabel({ Text = "status", DoesWrap = true })
StatusLabel:SetText("ready")                              -- Label:SetText で更新

--// Dropdown (display 21px; 8/4 padding; chevron; CornerRadius/2=8)
local Mode = Combat:AddDropdown("Mode", {
    Text = "Mode",
    Values = { "A", "B", "C" },
    Default = "A",              -- 値 or 1始まりのindex or (Multi時) table
    Multi = false,
    Searchable = false,
    MaxVisibleDropdownItems = 8,
    Disabled = false,
    Callback = function(Value) end,
})
Combat:AddDropdown("Multi", { Text = "Multi", Values = { "X", "Y", "Z" }, Multi = true })
Combat:AddDropdown("Searchable", { Text = "Searchable", Values = { "one", "two", "three" }, Searchable = true })

--// 右カラムにプレーン文
CombatRight:AddLabel("Liquid Glass UI library sample.", true)

--// ---------- Tabbox (グループボックス内のサブタブ) ----------
local SettingsTabbox = MainTab:AddRightTabbox("Settings")
local General = SettingsTabbox:AddTab("General")
General:AddToggle("TabboxToggle", { Text = "Tabbox toggle", Default = true })
General:AddSlider("TabboxSlider", { Text = "Tabbox slider", Default = 3, Min = 0, Max = 10 })
local Advanced = SettingsTabbox:AddTab("Advanced")
Advanced:AddButton({ Text = "Tabbox button", Func = function() end })
General:Show()                                            -- アクティブなサブタブを選択

--// ---------- サブタブ (タブ内のさらに下の階層) ----------
local Alpha = VisualsTab:AddSubTab("Alpha")
local AlphaGroup = Alpha:AddLeftGroupbox("Alpha group", "circle")
AlphaGroup:AddToggle("AlphaToggle", { Text = "Alpha toggle" })
AlphaGroup:AddSlider("AlphaSlider", { Text = "Alpha slider", Default = 2, Min = 0, Max = 5 })
local Beta = VisualsTab:AddSubTab("Beta")
local BetaGroup = Beta:AddRightGroupbox("Beta group", "square")
BetaGroup:AddButton({ Text = "Beta button", Func = function() end })
Alpha:Show()

--// ---------- キータブ ----------
local KeyTab = Window:AddKeyTab("Key", "key")
KeyTab:AddKeyBox(function(Key)
    print("key entered:", Key)
end)

--// ---------- 通知 ----------
Library:Notify({
    Title = "Hello",            -- 省略可。Library:Notify("plain notification", 4) 簡易形式も可
    Description = "Liquid glass",
    Type = "Info",              -- "Info" | "Success" | "Warning" | "Error"
    Time = 4,                   -- 秒
    Closable = true,            -- 任意
})

--// ---------- 便利API (抜粋) ----------
-- Window:SetPanelTransparency(0.9) / Window:SetCornerRadius(16) / Window:SetShadow(true, { Size = 30 })
-- Window:SetGlow(true) / Window:SetGradient(true) / Window:SetBackgroundImage(...) / Window:SetMinimized(true)
-- Window:Toggle(true|false) / Library:Unload()
-- Library.Toggles["Aimbot"]:SetValue(false) / Library.Options["FOV"]:SetValue(60)
-- Library:UpdateSearch("aim") / Library:SetDPIScale(100) / Library:ToggleNotificationHistory()
-- Library:CreatePopup({ Title=, Description=, ... }) / Window:AddDialog("id", { Title=, Description=, FooterButtons={...} })
-- Library:CreateLoading({ Title="Loading", TotalSteps=3 }) → SetMessage / SetCurrentStep / Destroy
