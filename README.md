# BONEKEEP — v21.0.0-test1（Boss 戰特效）

以 v20 專案為基礎，為第一關 Fenfang 加入立體地面預警、蓄力光弧與同步 Guard 亮框；真正 Perfect Guard 有六角盾、白金接觸火花與地面衝擊波。狂暴有一次覺醒爆發、持續紅色氣場、地面／身體裂紋及強化血條提示。原人物 PNG 與戰鬥數值不變。

沿用 v20 的登場／狂暴安全凍結、70 ms Perfect 定格、技能暫存與輕微鏡頭回饋。HUD、技能按鈕及預警固定；Pause、×2、Reduce Motion 均支援。保留 v17–v19 動作與特效、兩倍退步及從落地處起身前進。

只處理第一關特效；v16 UI 重設、音效、音樂和教學波次仍待後續。V21 有實際遊戲 PNG，並依後續要求錄製特效示範 MP4，見 `recordings/bonekeep-v21-boss-effects-demo.mp4`。沒有新 ZIP；先前的 v19 完整遊玩影片獨立保留。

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

本次特效與渲染預算見 `docs/reaction_trial_v21.md`；Boss 演出、時間與輸入規則見 `docs/reaction_trial_v20.md`。既有特效見 `docs/reaction_trial_v18.md` 及 `docs/reaction_trial_v19.md`。十二關、八位英雄、十六個技能、升級及存檔格式保留。

## 素材維護

安裝 Pillow 後執行：

```sh
python3 tools/build_assets.py
python3 tools/build_assets.py --check
```

工具驗證原圖雜湊、所有幀與語意姿勢、整數裁切及 UI 像素；由 catalog 產生 `scripts/animation_data.gd`、`scripts/ui_assets.gd`、`scripts/environment_assets.gd`。角色原圖及角色裁切不會被重新辨識或覆寫。兩個舊 build 指令現在導向同一流程，原版舊工具已封存。

本版 435 項針對性檢查及範圍見 `VALIDATION.md` 與 `docs/qa/v21`，十二張實際渲染畫面見 `previews/v21`。早期日誌及畫面均保留為歷史資料。`MANIFEST.json` 保留原 v20 ZIP 的清單；本次為工作區更新，沒有產生新 ZIP。Godot 首次開啟會重建匯入快取。

## 重跑本版針對性檢查

```sh
python3 tools/run_checks.py --godot /path/to/godot --suite boss_effects_v21_check --suite boss_presentation_v20_check --suite response_effects_v19_check --suite reaction_presentation_check --suite reaction_animation_check --suite reaction_ui_check --suite reaction_check --suite travel_response_check
python3 tools/build_assets.py --check
```

檢查工具使用隔離的暫存存檔，不改動玩家進度。新的 `tools/capture_boss_effects_v21.gd` 需要圖形顯示環境，產生 PNG 與桌面 frame-time 觀察。3D 特效已在桌面 OpenGL Compatibility 軟體渲染環境檢查；手機實機效能尚未量測。

既有六組固定時間 fixture 以模擬秒數檢查核心行為，關閉演出時計；v20 的 60 項檢查另以完整演出開啟測試時間、輸入及第一關 Auto／手動對照。V21 的 59 項檢查保留 v20 演出，驗證特效開關不改變完整第一關的判定與結果。
