# v21.0.0-test1 — Boss 戰特效

用戶批准 V21 實作計畫。以 v20 工作區為基礎，將三欄 Boss VFX mockup 的三種狀態加入第一關 Fenfang。實際遊戲保持原縱向畫面與原 HUD；三欄並非新的操作版面。

| 狀態 | 表現 | 真正觸發點 |
|---|---|---|
| Attack Warning | 立體紅橙三重地面環與短立柱、三道蓄力光弧；Guard 邊框同步增亮 | Boss slam／rend 蓄力。地面環與按鈕讀取同一份 remaining／NOW／highlight 狀態；不是另一套倒數。 |
| Perfect Guard | 凸面金盾六角線紋、白金接觸光點、十二道火花及地面衝擊環／五塊小碎石 | `_resolve_threat()` 真正判定 Perfect Guard。按下按鈕、普通 Guard、Perfect Sidestep／Disrupt 均不生成這套接觸爆發。 |
| Boss Enrage | 一次覺醒地面爆發、持續低密度紅色氣場、地面分支裂紋、貼合原姿勢透明輪廓的身體裂紋；血條外框與 ENRAGED 提示強化 | 原有 40% HP 狂暴轉換。血條顯示真實 HP，保持 40% 門檻刻度與 THE ALPHA AWAKENS。 |

## 時間、錨點與清理

預警直接讀取原 windup 進度；氣場與接觸爆發使用戰鬥模擬時計，Pause／Perfect hitstop 凍結、×2 同步加速。覺醒爆發直接讀取 v20 的 0.85 秒 presentation shot age，在安全凍結戰鬥期間仍可播放，×2 下保持實際播放長度。不新增停格、傷害、位移或 RNG。

地面環與氣場跟隨 Boss 真正世界腳底；盾沿用受保護英雄錨點。火花與衝擊波固定在成功瞬間的位置。世界繪圖使用 v20 render camera，繪圖後還原 logical camera；HUD 與操作區固定。威脅被打斷、release 或死亡後清除預警；死亡、reset、戰敗及結算清除持續氣場與 Boss 接觸爆發。

Reduce Motion 保留靜態預警、盾、淡出接觸標記、裂紋、血條與文字；關閉蓄力光弧掃動、氣場脈動／流動、飛行火花與碎石，衝擊波改為固定淡出。切換設定立即反映在繪圖。

## 實作與渲染預算

- `boss_effects.gd` 只管理單一 Fenfang 的 2D 裝飾狀態，不擁有戰鬥判定。身體裂紋由原姿勢 alpha 在記憶體中裁切，使用原圖集裁切與相同腳底 transform；每姿勢快取重用，原 PNG 不變。
- `reaction_effects_3d.gd` 沿用既有兩個透明正交 SubViewport；預警有一個獨立更新 slot、前後各兩個 mesh，不占四個回應事件額度。四個預警 mesh 資源及六角線紋快取重用。
- 僅顯示預警時，兩個既有 viewport 使用 432×480、關閉 MSAA，以 nearest 放大到原世界繪圖區；回應事件存在時恢復原 864×960／MSAA 2×。無特效時停止 viewport 更新。不新增 render target 或 HDR bloom。
- `reaction_effects_2d.gd` 沿用十二事件上限；每次 Boss Perfect 的火花、衝擊波與碎石合併為一個 0.48 秒事件，使用 Boss ID／threat ID 去重。盾沿用 0.62 秒生命週期，火花於 0.27 秒內消失。

## 保留與驗證

所有原圖、圖集、腳底錨點、catalog、共享 battle／Fighter／rules 及玩家存檔結構維持。固定 Boss 循環、傷害、冷卻、充能、Perfect 窗口、狂暴倍率、兩倍退步與落地後起身前進不變。v20 登場、狂暴、擊敗演出、鏡頭回饋及輸入暫存保持。

八組套件共 435 項通過，包括新增 59 項 V21 檢查與完整第一關 Auto／手動開關特效對照。十二張實際 Compatibility PNG 包含 PREPARE／NOW、Guard 不可用、Pause、Perfect 接觸／衝擊波、狂暴／持續氣場／死亡清理與三種 Reduce Motion 狀態。結果與桌面 frame-time 觀察見 `VALIDATION.md`、`docs/qa/v21`、`previews/v21`。

依後續要求錄製了 Boss 特效示範 MP4，見 `recordings/bonekeep-v21-boss-effects-demo.mp4`；示範場景使用固定位置，格擋、狂暴及擊敗皆由實際戰鬥控制器觸發。沒有新 ZIP；`MANIFEST.json` 是原 v20 ZIP 清單。手機硬體及 Web export 尚未驗證。
