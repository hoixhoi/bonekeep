# V21 Boss 戰特效實作計畫

狀態：已依計畫實作並通過 435 項檢查；交付行為與實際證據見 `reaction_trial_v21.md`、根目錄 `VALIDATION.md`、`previews/v21`。基礎為 v20.0.0-test1，驗證環境 Godot 4.7.2 / Compatibility。以下保留原實作規劃。

## 目標與範圍

依三欄 mockup，提升第一關 Fenfang 的攻擊預警、Perfect Guard 接觸回饋與狂暴辨識。三欄代表同一場戰鬥的不同狀態；實際遊戲維持目前單一戰鬥畫面、版面與右側回應技能。

保留原人物圖集、腳底錨點、nearest 取樣、既有戰鬥數值、固定 Boss 循環、40% HP 狂暴門檻、存檔格式及 v20 時計／輸入規則。Mockup 的血量數字與全滿狂暴血條僅為視覺示意；正式 HUD 顯示真實 HP。不加入音效、音樂、其他關卡或全介面重設。

## 三款效果

| 狀態 | 實作表現 | 觸發及結束 | 驗收 |
|---|---|---|---|
| Attack Warning | Boss 腳底透視紅橙雙環、短立體外緣與少量蓄力光弧；Guard 邊框同步亮起 | Fenfang 的 slam／rend 蓄力開始；release、打斷、死亡或狀態退出立即清除 | 預警跟隨 Boss；PREPARE → NOW 與按鈕同一倒數，未就緒顯示原 unavailable 狀態 |
| Perfect Guard | 既有凸面金盾加入六角線紋、白金接觸光點、短放射火花及地面衝擊環 | `_resolve_threat()` 確認 guarded 且 perfect 後；沿用盾的 0.62 秒生命週期，火花／衝擊波較早結束 | 每個攻擊結果只生成一次主接觸爆發；普通 Guard 維持較弱效果，按下 Guard 本身不觸發 Perfect |
| Boss Enrage | 一次覺醒爆發、持續低密度紅色氣場、地面發光裂紋、貼合身體的少量裂紋，以及強化血條外框／ENRAGED 標示 | 既有 `_try_enemy_special()` 狂暴狀態翻轉；演出沿用 0.85 秒，後續氣場持續到死亡／重置 | 狂暴演出每個 Boss 一次；血條仍顯示真實 HP 與 40% 刻度；THE ALPHA AWAKENS 不遮住技能區 |

Howl 與 Pounce 保留原 Disrupt／Sidestep 提示，不能讓 Guard 光效誤導玩家。Guard 已啟用、角色死亡、沒有充能或不可施放時，沿用 `_combat_hint()` 的 active／available／highlight 判斷。

## 架構與修改位置

- `scripts/reaction_battle.gd`：串接既有威脅、成功結果、狂暴事件；建立每畫格共用的 VFX 狀態（Boss ID、threat ID、招式、剩餘時間、蓄力進度、NOW、可用性）。按鈕與場景使用同一份狀態。以 render camera 繪製世界特效，HUD 維持固定。
- `scripts/reaction_effects_3d.gd`：沿用兩個透明正交 SubViewport，增加預警環／立體外緣，擴充 Perfect shield 的六角線紋。持續預警採獨立單一可更新 slot，避免每畫格 spawn，也避免排擠既有四個回應事件。
- `scripts/reaction_effects_2d.gd`：擴充接觸火花、固定世界位置的衝擊環與低密度碎石；每次 Boss Perfect Guard 以 threat ID 去重。沿用十二事件上限，主爆發合併為一個事件。
- 建議新增 `scripts/boss_effects.gd`：管理單一 Fenfang 的氣場、蓄力光弧與地面裂紋；只讀戰鬥狀態，不持有傷害／位移／RNG／獎勵。既有 v20 字卡與凍結仍由 `boss_presentation.gd` 負責。
- 身體裂紋：先用腳底錨定的局部幾何驗證；若無法貼合原圖輪廓，使用原 sprite alpha 遮罩的局部 shader，沿用相同圖集區域與 actor transform。禁止將矩形裂紋貼片畫到角色外或修改原 PNG。
- `tools/boss_effects_v21_check.gd`、`tools/capture_boss_effects_v21.gd`：新增事件／時計／清理檢查與 PNG fixture；接入現有 `tools/run_checks.py`。

## 分層、時計與效能

1. 地面遠半環／地面裂紋 → 人物 → 近半環／盾／接觸火花 → HUD／提示。氣場從 Boss 後方發出，前景密度受限，英雄輪廓與攻擊姿勢保持可讀。
2. 持續特效位置每畫格從現有世界腳底更新；接觸爆發與衝擊波固定在成功瞬間的位置。相機捲動及 v20 shake 使用相同 render offset，繪圖後還原 logical camera。
3. 預警、氣場與一般瞬時特效使用戰鬥時計，跟隨 ×2；Pause 與 Perfect hitstop 凍結。狂暴爆發用原有 presentation shot age，在凍結戰鬥的 0.85 秒內仍能播放；不另加凍結或補跑時間。
4. Reduce Motion 保留靜態預警、盾、淡出接觸標記、裂紋與狂暴文字，關閉光弧掃動、氣場脈動、放射火花／碎石及衝擊波擴散。切換設定立即生效。
5. 不新增 render target 或依賴 HDR bloom；用多層低透明度幾何模擬光暈。網格／材質快取重用、固定幾何數量、停止後關閉閒置 viewport。既有四個 3D／十二個 2D 回應事件限制維持。
6. Boss 死亡、威脅被打斷、reset、戰敗／結算時清除相應效果與去重 ID；死亡優先，不能留下紅圈或狂暴血條。

## 實作順序

1. **共用狀態與生命周期**：完成單一預警 slot、threat ID 去重及清理；先以簡單幾何確認錨點、時計、分層與 camera 還原。
2. **Attack Warning**：完成透視環、立體邊緣、蓄力光弧與 Guard 同步亮框；測正常／狂暴 windup、PREPARE／NOW、不可用與打斷。
3. **Perfect Guard**：擴充盾六角線紋及單次接觸爆發／地面波；區分普通 Guard、Perfect、其他 Perfect 回應，保留現有 70 ms hitstop。
4. **Boss Enrage**：接上一次爆發、持續氣場／裂紋、血條與提示；確認在演出中死亡或狀態退出時的清理優先序。
5. **視覺調整與驗證**：對照 mockup 的色彩、深度與重點，檢查真實 864×1536 版面；完成 Reduce Motion、Pause、×2 與回歸。
6. **交付記錄**：實作完成後更新版本、README、handoff、VALIDATION 與 v21 QA／previews。只有要求 ZIP 時才重新產生包裝 metadata；影片需另有要求。

## 驗證與交付條件

- 新 v21 檢查：正常／狂暴蓄力與 HUD 同步；沒有充能／角色死亡；打斷清理；Perfect 與非 Perfect 分流；群體格擋只產生一個主爆發；持續氣場不重建／不吃事件配額；Pause、×2、hitstop、Reduce Motion；reset／死亡／結算清理與 camera／unit positions 還原。
- 自然 Auto／手動整場開關 V21 對照：保留 v20 演出，確認 HP、傷害、充能、Boss 招式歷史、回應數、星數、獎勵及模擬時間一致。
- 執行新套件，以及 `boss_presentation_v20_check`、`response_effects_v19_check`、`reaction_presentation_check`、`reaction_animation_check`、`reaction_ui_check`、`reaction_check`、`travel_response_check`；執行 `python3 tools/build_assets.py --check`。
- PNG 證據：PREPARE、NOW／Guard 不可用、Perfect 接觸峰值、衝擊波、狂暴覺醒、持續狂暴、死亡清理、Reduce Motion。預警／火花不得覆蓋文字或技能操作區。
- 在相同場景／renderer 記錄 V20 與 V21 的 frame time、viewport／事件／節點數並檢查多次重置後無增長。桌面軟體渲染截圖只證明呈現；手機與 Web 效能須以實際測試記錄，未測不得宣稱通過。

已知視覺取捨：mockup 的密集光芒須縮減以適合實際縱向畫面與 Compatibility renderer。優先維持訊號清楚、角色輪廓、穩定時計與有界成本，再調整裝飾密度。
