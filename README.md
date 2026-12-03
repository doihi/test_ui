# test_ui_sample — doihi/test_ui `library.lua` サンプル

Roblox 用 UI ライブラリ **[doihi/test_ui](https://github.com/doihi/test_ui)** の
`library.lua`(**Liquid Glass edition**。Obsidian 系をベースにした `Library.*` API)を使う最小サンプルです。

- ライブラリ本体: <https://github.com/doihi/test_ui/blob/main/library.lua>
  (`https://raw.githubusercontent.com/doihi/test_ui/main/library.lua`, 単一ファイル ~811KB。読み込み時に `getgenv().Library` も設定されます)
- サンプル本体: [`sample.lua`](./sample.lua)

> **注意**: このライブラリは Roblox 環境向けです。`game`, `Instance`, `Color3`, `UDim2`, `Enum`, `Font`,
> `game:HttpGet`, `loadstring` が必要で、Roblox Studio または executor で実行してください。
> (ヘッドレス実行は `lune` + モック環境。元リポジトリの `test-ui.lua` 同梱テスト `test_ui_glass/run.lua` が参考になります)

## 使い方

### Roblox Studio

1. `sample.lua` の内容を `Script`(ServerScriptService)または `LocalScript` に貼り付ける
2. 実行する

`game:HttpGet` は Studio では `HttpService.HttpEnabled = true` が必要な場合があります。
オフライン環境では `library.lua` をプロジェクトに同梱し、次のように読み込んでください:

```lua
local Library = require(script.Parent.library)   -- ModuleScript 化した場合
-- または
local Library = loadstring(script.Parent.library.Source)()  -- Script 化した場合
```

### Executor

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/doihi/test_ui/main/library.lua"))()
```

### ローカル確認(executor 内)

```lua
loadstring(readfile("library.lua"))()
loadstring(readfile("test_ui_sample/sample.lua"))()
```

## サンプルが示す API(すべて `library.lua` 内で確認済み)

### ライブラリ

| API | 説明 |
| --- | --- |
| `Library:CreateWindow(WindowInfo)` | ウィンドウ作成。返り値 `Window` |
| `Library:Notify({ Title=, Description=, Type=, Time=, Closable= })` / `Library:Notify(text, time)` | 通知。`Type`: `"Info"` / `"Success"` / `"Warning"` / `"Error"` |
| `Library:UpdateSearch(text)` | 全タブのフィルタ検索(あいまい検索) |
| `Library:SetDPIScale(percent)` | UI スケール(例 `100`) |
| `Library:ToggleNotificationHistory()` | 通知履歴パネル |
| `Library:CreatePopup({...})` / `Window:AddDialog(id, {...})` | ポップアップ / ダイアログ |
| `Library:CreateLoading({ Title=, TotalSteps= })` | ローディングウィンドウ(`SetMessage` / `SetCurrentStep` / `Destroy`) |
| `Library:Unload()` | 全破棄 |
| `Library.Toggles[id]` / `Library.Options[id]` | 生成した要素を取得(`SetValue` など) |
| `Library.Scheme.*` + `Library:UpdateColorsUsingRegistry()` | テーマ色変更(`AccentColor`, `BackgroundColor`, `MainColor`, `OutlineColor`, `FontColor`, `Font`, …) |
| `Library.IsLightTheme` | ライトテーマ切替 |
| `Library.ToggleKeybind` | ウィンドウ開閉キー(既定 `Enum.KeyCode.RightControl`) |

### CreateWindow(WindowInfo)

`Library:Validate(WindowInfo, Templates.Window)` でマージされる主な項目:

```lua
{
    Title = "No Title", SplashTitle = nil, Footer = "No Footer", CopyableFooter = true,
    -- Footer は文字列 or { { Text=, Copyable=, CopyText= }, ... }
    Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(720, 600), -- 最小 480x360
    Icon = nil, IconSize = UDim2.fromOffset(30, 30),  -- Lucide 名 / rbxassetid:// / URL
    AutoShow = true, Center = true, Resizable = true, Minimizable = true,
    MinimizedWidth = 300, MinimizedSubtitle = "",
    CornerRadius = 16,             -- 最大 20
    PanelTransparency = 0.9,       -- タイトル/コンテンツ/タブの3パネル共通
    NotifySide = "Right", DisableNotificationBell = false, ShowCustomCursor = true,
    DisableSearch = false, SearchbarSize = UDim2.fromScale(1, 1), GlobalSearch = false,
    FuzzySearch = true, SearchValues = true, SearchKeybind = Enum.KeyCode.F, DisableSearchKeybind = false,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Snapping = false, SnapDistance = 28, SnapMargin = 8, SnapAvoidCoreGui = true,
    EnableSidebarResize = false, EnableCompacting = true, SidebarCompacted = false, MinContainerWidth = 256,
    MinSidebarWidth = 128, SidebarCompactWidth = 48, SidebarCollapseThreshold = 0.5,
    Shadow = true, ShadowTransparency = 0.5, ShadowSize = 26, ShadowOffset = Vector2.new(0, 6), ShadowColor = "DarkColor",
    Glow = false, Gradient = false, BackgroundImage = "", BackgroundVideo = nil,
    FullscreenBackground = false, Font = Enum.Font.Gotham,
    TabTransitionTime = 0.22, TabSwipeOffset = 26, TabSwipeFrom = "right",
    TabButtonsStyle = { Gap = 4, Padding = 6, CornerRadius = 12, Indicator = false },
    Animations = { ToggleWindow = true, TabSwitch = false, Groupbox = false, Dropdown = false, KeyPicker = false, ButtonClick = true, SubTabUnderline = true },
}
```

### Window

- `Window:AddTab(Name, Icon, Description)` / `Window:AddTab({ Name=, Icon=, Description=, Tooltip=, Order=, Layout="Dual"|"Single" })`
  (アイコンのみの下部ピル型タブ。`AddSpecialTab` 互換あり。互換ラッパーが `AddSpecialTab` → `AddTab` に委譲)
- `Window:AddKeyTab(Name, Icon)` + `Tab:AddKeyBox(Callback)`
- `Window:Toggle(Value?)`, `Window:SetMinimized`, `Window:SetPanelTransparency`, `Window:SetCornerRadius`,
  `Window:SetShadow`, `Window:SetGlow`, `Window:SetGradient`, `Window:SetBackgroundImage`, `Window:SetBackgroundImageEnabled`, …

### Tab / Tabbox / SubTab

- `Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)` / `Tab:AddRightGroupbox(...)`
- `Tab:AddGroupbox({ Side = 1|2, Name=, IconName=, Description=, Visible=, Collapsed=, DisableCollapsing=, PopOut= })`
- `Tab:AddLeftTabbox(Name)` / `Tab:AddRightTabbox(Name)` → `Tabbox:AddTab(name)`, `SubTab:Show()`
- `Tab:AddSubTab(Name)` → `SubTab:AddLeftGroupbox(...)` 等、`SubTab:Show()`
- `Tab:AddDialog(id, { Title=, Description=, FooterButtons={ Ok={Text=,Variant=,Callback=}, ... } })`

### グループボックスの要素(Groupbox / Tabbox のサブタブ共通 `Funcs`)

| 要素 | 例 | 備考 |
| --- | --- | --- |
| Toggle | `GB:AddToggle("id", { Text=, Default=, Risky=, Disabled=, Tooltip=, Callback=, Changed=, Visible= })` | 32x18 ピルスイッチ。ON=アクセント色+白ボール。`Risky`=赤ラベル。`ForceCheckbox` でチェックボックス化 |
| アドオン | `Toggle:AddKeyPicker("id", { Default="E", Mode="Toggle", ... })`, `Toggle:AddColorPicker("id", { Default=Color3.new(1,1,1) })` | `Mode`: `"Always"`/`"Toggle"`/`"Hold"`。`Library.ToggleKeybind` とは別物 |
| Slider | `GB:AddSlider("id", { Text=, Default=, Min=, Max=, Rounding=, Prefix=, Suffix=, Compact=, Disabled=, Callback= })` | 16px トラック + 白ボール、右上に値表示、`AllowRightClickInput` で数値入力 |
| Input | `GB:AddInput("id", { Text=, Default=, Placeholder=, Numeric=, Finished=, ClearTextOnFocus=, ClearTextOnBlur=, AllowEmpty=, EmptyReset=, Callback= })` | 21px フィールド |
| Button | `GB:AddButton({ Text=, Func=, Tooltip=, Risky=, Disabled=, Visible= })` / `GB:AddButton(text, func)` | `:AddButton(...)` で同じ行に追加。21px、角丸8、押下でスケールアニメ |
| Divider | `GB:AddDivider("section")` / `GB:AddDivider({ Text=, MarginTop=, MarginBottom= })` | 中央ラベル+罫線 |
| Label | `GB:AddLabel(text, doesWrap)` / `GB:AddLabel({ Text=, DoesWrap=, Size=14, Badge= })` | `Label:SetText(...)` |
| Dropdown | `GB:AddDropdown("id", { Text=, Values=, Default=, Multi=, Searchable=, DisabledValues=, MaxVisibleDropdownItems=8, ... Callback= })` | `SpecialType="Player"|"Team"` 対応 |
| その他 | `GB:AddCheckbox`, `GB:AddPriorityDropdown`, `GB:AddViewport`, `GB:AddImage`, `GB:AddPlayerInfo`, `GB:AddVideo`, `GB:AddUIPassthrough`, `GB:AddDependencyBox`, `GB:AddKeyPicker`, `GB:AddColorPicker`(ラベル上), `GB:SetCollapsed`, `GB:SetPoppedOut`, … | ライブラリ内 `Funcs` を参照 |

要素の `SetValue`, `OnChanged`, `Update`, `Disabled`, `Visible`, `SetText` などで実行時更新できます。

## 見た目(Liquid Glass; `library.lua` から抽出)

- **構成**: 透明な論理ルート + **3つの独立したパネル**: タイトル(48px) / コンテンツ / 下部アイコンタブの丸ピル(52px)。隙間 6px
- **パネル**: 角丸 `CornerRadius`(既定16、最大20、タブピルは完全丸)、**90% 透明ガラス**(`PanelTransparency=0.9`)、
  色 `BackgroundColor rgb(14,16,22)`、縦ポリッシュグラデーション(白→`rgb(222,227,238)`)、
  **1px スペキュラ白リム**(透明度~0.45/0.55)+外側ダークストローク(黒~0.62、1.6px)、パネルごとのソフト影(`Shadow`、既定サイズ22→実装22/26、オフセット(0,6)、~0.5 黒)。
  (ファイル冒頭コメントの「斜めシーン」は実装上 `ApplyGlassSweep` が無効。縦グラデのみ)
- **配色**(`Library.Scheme`): `BackgroundColor #0E1016`、`MainColor #20242E`、`AccentColor #7D55FF`(violet)、
  `SecondaryAccentColor #B4C8FF`、`OutlineColor #3E4454`、`FontColor #FFFFFF`、`RedColor #FF3232`、`BlueColor #509BFF`、
  `DestructiveColor #DC2626`、`DarkColor #000000`、`WhiteColor #FFFFFF`
- **フォント**: `Enum.Font.Gotham`。タイトル20、見出し15/16、本文14、小12/11。RichText 有効
- **タイトルバー**: 左アイコン(30px)+タイトル、タブ情報、右側 `Search`(MainColor 70%・角丸・1px枠・search アイコン)、
  通知ベル(bell, 未読バッジ 14px アクセント)、マイナス(Minimizable)、`move` アイコン。下端に淡い罫線
- **グループボックス**: 半透明(~50%)ガラス、角丸16、1px明罫線+ダーク、縦グラデ、見出しアイコン 22px(アクセント)、
  `chevron-up` 折りたたみ、1px 区切り、内側余白7px・間隔8px、左右2カラム(6px gutter)
- **要素スタイル**: トグル32x18 + 白ボール + ON時アクセント + ブルーム。スライダー16px + `#616676→#2E323E` + アクセント塗り +
  白18px ボール。ボタン21px 角丸8 MainColor 65% + 1px枠 + hover 0.15 + 押下スケール 0.965→1。
  入力/ドロップダウン21px MainColor 70% + 1px枠 + 角丸8 + 14pxラベル(計39px) + シェブロン。`Disabled` は全体 dim。
- **フッター/ボトム**: 20px ストリップ、淡い罫線、14px 50% テキスト、`CopyableFooter` 時は青 `#509BFF` + `copy` アイコン、
  右下 `move-diagonal-2` リサイズ。コンテンツ下端は少し明るい背景
- **アイコン**: **Lucide** を実行時にオンライン取得(`notpoiu/lucide-roblox-direct`)。`home`, `eye`, `settings`, `sword`,
  `search`, `bell`, `minus`, `move`, `move-diagonal-2`, `chevron-up`, `copy`, `key`, `shield-alert`, `info`, …。
  `rbxassetid://` / `rbxasset://` / URL も可。`rbxassetid://` の自前テクスチャは実機アセット
- **資産**: `Obsidian/assets/...`(TransparencyTexture, SaturationMap, LoadingIcon, CheckIcon, GlowTexture)を
  ダウンロード保存して使用。`BaseURL` は `deividcomsono/Obsidian` + `doihi/obsidian`
- **その他**: `Gotham`、`ZIndexBehavior.Sibling`、`DisplayOrder=998`、ScreenGui 名 `Obsidian`、
  ドラッグ移動、リサイズ、スナップ、DPI スケール、独自カーソル、スムーズスクロール、各種トゥイーン、通知履歴、キーバインド表示、ポップアウト、ダイアログ、ローディング、ミニ化カード、モバイル対応

## 出典

- ライブラリ: [doihi/test_ui `library.lua`](https://github.com/doihi/test_ui/blob/main/library.lua)
- ベース: `doihi_Library.lua` / Obsidian (`deividcomsono/Obsidian`, `doihi/obsidian`)
- アイコン: `notpoiu/lucide-roblox-direct` (Lucide)
