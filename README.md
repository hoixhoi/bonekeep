# BONEKEEP — v23.0.0-test1（狼怪動畫與 3D 火焰特效）

依用戶提供的狼王影片，加入 Fenfang 及第一關普通狼怪的蓄力蹲伏、昂首露齒、出手與收招動作，以及地面法陣、環繞身體的立體火焰環、火星及出手爆發。火焰依實際招式的蓄力與 release 事件播放，支援 Pause、×2、Perfect 定格與 Reduce Motion。

新增環繞火柱、低矮地面火焰與暖光，以及四招專屬的 3D 出手效果：Slam 火焰衝擊環與餘燼、Howl 螺旋火柱、Pounce 前衝火尾、Rend 三道火爪。所有新效果共用原本的 3D 渲染層及戰鬥時計。

整合 v21 的 Fenfang 立體地面預警、同步 Guard 亮框、Perfect Guard 六角盾與接觸衝擊波，以及狂暴覺醒、持續氣場、地面／身體裂紋及血條提示。狼怪火焰與這些效果共用原有兩個 3D SubViewport，保留原有戰鬥與回應判定。

依第二段覺醒影片，Fenfang 首次低於 40% HP 時新增紅焰昂首嚎叫、熔岩地裂、浮石火星及橫向火焰掃環；原有 0.85 秒覺醒演出結束後保留較小的紅色氣場。Pause、Perfect 定格、×2 與 Reduce Motion 沿用既有時計，狂暴門檻、倍率及出手判定不變。覺醒靜態檢查畫面見 `previews/v23/awakening/`。

以 Godot **4.7.2** Compatibility 開啟根目錄 `project.godot`，按 F5 → TEST STAGE 1 → ENTER BATTLE → START JOURNEY。第三波狼怪與最後 Fenfang 均有新演出。四招維持原有回應時機；影片六秒演出按每招實際蓄力長度調整。

實作與重跑指令見 [docs/wolf_presentation_v23.md](docs/wolf_presentation_v23.md)，測試結果見 [VALIDATION.md](VALIDATION.md)，實際渲染 PNG 見 `previews/v23/`。角色原始圖集完整保留，以姿勢切換及局部變形產生新動作；環繞特效為真正 3D 網格。

以下保留初始 v20 專案的內容與操作說明；歷史 v20／v21 驗證見 `docs/art/history/validation_v20.md` 及 `docs/art/history/validation_v21.md`。v21 效果說明見 [docs/reaction_trial_v21.md](docs/reaction_trial_v21.md)。`MANIFEST.json` 仍描述原始 v20 ZIP，本次為 v23 Git 工作分支，沒有重新打包 ZIP。

## v20 基礎 — v20.0.0-test1（Boss 演出與命中回饋）

以完整 v19 專案為基礎，加入第一關 Fenfang 的登場字卡、狂暴提示、四種招式的身體重心，以及倒地後的擊敗提示。Boss 攻擊有輕微戰場震動；真正 Perfect 成功有約 0.07 秒定格，期間的技能按鍵會暫存並在恢復後重新檢查。

登場與狂暴演出安全凍結戰鬥。HUD、技能按鈕及預警固定；Pause、×2、Reduce Motion 均支援。保留 v17–v19 動作與特效、兩倍退步及從落地處起身前進、原角色素材與戰鬥數值。

以上為 v20 基礎演出；本版另整合 v21 Boss 特效及 v23 狼怪動畫與火焰。v16 UI 重設、音效、音樂和教學波次仍待後續。v23 沒有錄製新影片；v21 影片製作紀錄保留在歷史驗證報告，遊戲錄影不納入 Git。

用 Godot 4.7.2 開啟 `project.godot`，按 F5。主頁按 TEST STAGE 1 → ENTER BATTLE → START JOURNEY。第一關固定 Warrior、Wizard、Cleric、Ranger；其他關卡沿用你保存的隊伍。

## 角色與動畫

- Paladin、Rogue、Druid、Gunner；Golem、Bat、Mushroom、Wraith；六位洞穴 Boss：完整還原原始 v7 ZIP 的 14 張透明 PNG、16 個姿勢、裁切、腳底錨點與基準高度。
- 新英雄的戰鬥卡片使用 v7 專用頭像裁切。
- 最初四位英雄、六種 Windridge 怪物及 Bone King：保留原有 10 幀圖集。其解碼像素及動畫裁切、錨點已與 v7 比對一致。
- 動畫依角色的語意姿勢資料選擇，支援 10／16 幀。Boss 使用 visual skin 的動畫資料，保留既有 AI 類型及招式。
- 普攻、施法、特殊技、收招、受傷、倒地、復活及勝利姿勢分開；傷害與投射物仍由原來的 release 事件觸發。
- `Reduce Motion` 固定閒置姿勢，腳底錨點保持各角色原有位置。飛行怪物的錨點可位於裁切身體下方。

## 素材整理

| 路徑 | 用途 |
|---|---|
| assets/characters/heroes | 英雄戰鬥圖集 |
| assets/characters/enemies | 普通敵人圖集 |
| assets/characters/bosses | Boss 圖集 |
| assets/characters/shared | 營地與選單共用靜態圖集 |
| assets/ui/portraits | 八位英雄專用頭像 |
| assets/ui/skills | 十六個像素技能圖示，整數裁切、共同尺寸 |
| assets/environments/windridge | 六個 Windridge 視差層 |
| assets/environments/crystal_caverns | 六張洞穴場景及共用地面、前景 |
| assets/catalog.json | 唯一正式素材資料來源 |
| art_source | 原始生成圖、停用版本及舊工具；不參與 Godot 匯入 |
| docs/art | 樣式規格、來源、路徑遷移及核對紀錄 |
| previews | 靜態畫面檢查；不參與 Godot 匯入 |

正式檔名使用固定角色或用途名稱。來源版本、原始路徑和 SHA-256 記錄於 catalog。舊素材及原始生成圖完整保留。

技能圖示排除各來源不同的外框，在介面使用同一種金色像素邊框。Guard、Disrupt、Recover、Sidestep 共用語意相符的盾、雷電、治療及移動像素圖示；充能、NOW 亮框及成功提示維持原有行為。

背景保留原始像素、比例、視差速度和拼接方式。所有場景與人物沿用 nearest 像素取樣。

## 第一關操作

自動前進、普攻及選敵；點敵人不選取目標。

- Warrior：左側 Power Slash／1；右側 Guard／2。
- Wizard：左側 Fireball／3；右側 Disrupt／4。
- Cleric：左側 Holy Shield／5；右側 Recover／6。
- Ranger：左側 Multi Shot／7；右側 Sidestep／8。
- Auto／A；×2／F；暫停／Space 或 Esc。
- 回應技能最多兩次充能，獨立恢復。普通技能沿用 MP 與冷卻。
- PREPARE → NOW 提示建議回應及剩餘時間；實際判定成功才顯示 SUCCESS。
- 成功提示保留 1.3 秒實際時間，×2 下仍可閱讀；暫停凍結提示。

Boss 演出、時間與輸入規則見 `docs/reaction_trial_v20.md`，預警／Perfect Guard／狂暴特效見 `docs/reaction_trial_v21.md`，狼怪火焰見 `docs/wolf_presentation_v23.md`。既有特效見 `docs/reaction_trial_v18.md` 及 `docs/reaction_trial_v19.md`。十二關、八位英雄、十六個技能、升級及存檔格式保留。

## 素材維護

安裝 Pillow 後執行：

```sh
python3 tools/build_assets.py
python3 tools/build_assets.py --check
```

工具驗證原圖雜湊、所有幀與語意姿勢、整數裁切及 UI 像素；由 catalog 產生 `scripts/animation_data.gd`、`scripts/ui_assets.gd`、`scripts/environment_assets.gd`。角色原圖及角色裁切不會被重新辨識或覆寫。兩個舊 build 指令現在導向同一流程，原版舊工具已封存。

目前驗證狀態與範圍見 `VALIDATION.md`；v23 日誌與靜態畫面見 `docs/qa/v23` 及 `previews/v23`。v20／v21 日誌與畫面均保留為歷史資料。原始 ZIP 的逐檔雜湊清單保留於 `MANIFEST.json`，本次沒有新 ZIP。Godot 首次開啟會重建匯入快取。

## 重跑本版針對性檢查

```sh
python3 tools/run_checks.py --godot /path/to/godot --suite wolf_awakening_v23_check --suite wolf_presentation_v23_check --suite boss_effects_v21_check --suite boss_presentation_v20_check --suite response_effects_v19_check --suite reaction_presentation_check --suite reaction_animation_check --suite reaction_ui_check --suite reaction_check --suite travel_response_check
python3 tools/build_assets.py --check
```

檢查工具使用隔離的暫存存檔，不改動玩家進度。`tools/capture_wolf_presentation_v23.gd` 及 `tools/capture_boss_effects_v21.gd` 需要圖形顯示環境，只產生 PNG。3D 特效已在桌面 OpenGL Compatibility 軟體渲染環境檢查；手機實機效能尚未量測。

既有六組固定時間 fixture 以模擬秒數檢查核心行為，關閉新增的演出時計；v20／v21 專用檢查另以完整演出開啟測試時間、輸入及全關卡 Auto／手動對照，避免將演出停格誤當作角色停止前進。
