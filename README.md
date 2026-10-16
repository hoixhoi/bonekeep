# BONEKEEP — v24.0.0（正式關卡採用回應戰鬥）

TEST STAGE 的回應技能、預警、成功提示、實際落地退步與 Boss 演出，現在套用至全部十二個正式關卡。正式冒險使用玩家保存的四人隊伍、永久升級與選項，保留每關原有道路、波次、怪物組合、Boss 外觀、HP、普攻傷害及通關獎勵。

這次整合改變正式關卡的特殊攻擊與回應玩法：普通怪物新增依種類決定的蓄力招式，Fenfang 使用四招固定循環，後續 Boss 在可回應的預警後釋放各自原有技能。正式關卡的特殊攻擊依關卡數值結算，不使用測試關的固定傷害或 4,200 HP Boss。

## 開始遊戲

以 Godot **4.7.2** Compatibility 開啟根目錄 `project.godot`，按 F5。在 Camp 按 CONTINUE CAMPAIGN（全通關後為 REPLAY FINAL STAGE），或在 Campaign 選擇已解鎖的關卡，按 ENTER BATTLE → START JOURNEY。主選單已移除 TEST STAGE 路線。Heroes 可選擇八位英雄中的四位並升級；戰鬥按保存的隊伍順序顯示。

正式入口為 `scenes/campaign_battle.tscn`，啟用 `campaign_mode`。原有測試場景保留供回歸檢查，詳見 [docs/campaign_reactions_v24.md](docs/campaign_reactions_v24.md)。存檔格式與技能升級 ID 沿用原有結構。

## 操作與隊伍

角色自動前進、普攻及選敵。每位英雄左側為普通技能，右側為回應技能；鍵盤依隊伍位置分配 1／2、3／4、5／6、7／8，偶數鍵永遠操作右側回應。點敵人不切換目標。

| 英雄 | 左側普通技能 | 右側回應 |
|---|---|---|
| Warrior | Power Slash | Guard |
| Wizard | Fireball | Disrupt |
| Cleric | Holy Shield | Recover |
| Ranger | Multi Shot | Sidestep |
| Paladin | Holy Smite | Guard |
| Rogue | Swift Strike | Sidestep |
| Druid | Nature's Wrath | Recover |
| Gunner | Buckshot | Disrupt |

- 每位英雄最多兩次回應充能；Guard／Disrupt／Recover／Sidestep 每次恢復分別為 11／11／12／10 秒，回應不消耗 MP。普通技能使用原有 MP、冷卻及技能升級。
- PREPARE → NOW 提示建議的在隊回應英雄及剩餘時間；實際成功才顯示 SUCCESS。缺少對應英雄時，提示會說明回應不可用；可防禦／閃避的攻擊會優先尋找可用替代角色。
- Guard 可減傷；Perfect Guard 及 Sidestep 可避開對應攻擊傷害。Disrupt 取消可打斷的蓄力。Recover 治療／復活並支援受重傷後的恢復窗口。
- Auto／A、×2／F、暫停／Space 或 Esc。Auto、預設速度、傷害顯示與 Reduce Motion 沿用保存的選項。
- 回應成功後保留兩倍退步距離；倒地、起身及後續步行從實際落地位置繼續。成功提示保留 1.3 秒實際時間，×2 下仍可閱讀；暫停凍結提示。

Guard 與 Sidestep 使用固定時機，升級不增加防禦時間或閃避時間。Disrupt 傷害及 Recover 治療使用原有技能 ID 的升級倍率；Heroes 頁面顯示對應效果與充能說明。

## 關卡與演出

第一關保留正式道路及原有波次，Fenfang 依 Slam → Howl → Pounce → Rend 循環。特殊攻擊基礎傷害為 `敵人 damage × 招式 damage / 82 × 1.8`，狂暴另乘 1.12；這項公式也適用於普通怪物。後續十一位 Boss 保留原有範圍傷害、投射物、位移、護盾及階段技能，在對應的 Guard／Disrupt／Sidestep 預警後結算。詳細對照與數值範圍見 [v24 實作說明](docs/campaign_reactions_v24.md)。

沿用既有 Boss 登場、40% HP 狂暴、擊敗提示、Perfect 定格、3D 預警與回應特效。狼形敵人沿用 v23 蓄力／出手火焰及 Fenfang 紅焰覺醒；其他 Boss 保留自己的外觀及動畫。Pause、×2 與 Reduce Motion 使用現有時計。這次沒有新增素材、音效、影片、匯出版本或 ZIP。

## 素材與歷史文件

角色原始圖集、透明像素、裁切、腳底錨點及 10／16 姿勢資料均保留。`assets/catalog.json` 是正式素材對照來源；`assets/characters/`、`assets/ui/` 與 `assets/environments/` 存放遊戲素材，`art_source/` 保留原始與停用版本。共用 UI 使用 nearest 像素取樣及原有技能圖示。

v23 狼怪演出見 [docs/wolf_presentation_v23.md](docs/wolf_presentation_v23.md)，v21 Boss 特效見 [docs/reaction_trial_v21.md](docs/reaction_trial_v21.md)，v20 時計與輸入見 [docs/reaction_trial_v20.md](docs/reaction_trial_v20.md)。歷史 handoff 與驗證存於 `docs/art/history/`，v23 靜態畫面存於 `previews/v23/`。`MANIFEST.json` 仍記錄原始 v20 ZIP；本次為 Git 版本更新。

## 重跑檢查

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v24
python3 tools/build_assets.py --check
```

不指定 `--suite` 時，runner 執行全部十五組檢查，包括新的正式關卡整合及既有戰鬥、動畫、UI、道路、Boss／狼怪特效回歸。檢查使用隔離的暫存存檔，不改動玩家進度。`build_assets.py --check` 需要 Pillow，驗證素材及產生資料的一致性。

實際結果見 [VALIDATION.md](VALIDATION.md) 與 `docs/qa/v24/`。七張本版實際 Compatibility 渲染 PNG 及擷取紀錄見 `previews/v24/`，涵蓋重排隊伍、混合怪物波次、Shardbreaker 預警／Perfect Guard、Regent 登場／狂暴及三星獎勵。這些畫面以固定情境擷取，並非完整通關影片。全關卡 Auto smoke check 使用已升級隊伍，不能代表未升級隊伍的難度或手機實機效能；本次沒有 Web 或手機驗證。
