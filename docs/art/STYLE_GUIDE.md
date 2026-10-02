# 素材規格 — v11

角色基準是經核對的 v7.0.0 原始 ZIP。新英雄、洞穴怪與 Boss 使用 4×4、16 個動作的透明像素圖集；原始角色使用 10 幀圖集。保留各職業與敵種體型，戰鬥大小以 base_height 與原來的邏輯 height 比例決定。禁止把所有素材拉伸至同一角色尺寸。

所有角色動作以腳底或飛行錨點定位，完整保留武器、披風與翼部。透明區 alpha 必須能到 0。腳底錨點可在飛行角色的裁切區以外。RGBA 角色與透明前景維持透明；天空、地面及全景等不透明背景保留原始 RGB。

catalog 的 frames 只使用整數來源座標；pivots 保留原始精度。poses 明確對應 idle、walk、attack_windup、attack_impact、recovery、cast_windup、cast_impact、hurt、falling、down、victory、special_windup、special_impact。

UI 技能圖示由兩張原始 4×2 圖集按整數邊界切出，移除 48px 來源外框，將 347–348px 內圖置於 348×348 透明畫布；保留原始像素，不做插值。介面共用同一金色像素外框。回應圖示共用已存在的盾、雷電、治療、移動素材。頭像以各角色既定裁切生成。

背景保留各章節色調、原始比例及視差順序；採 nearest 取樣、整數攝影機捲動及既有鏡像接縫，畫面比例不強制統一。

正式檔名用英文 snake_case，以角色或用途命名；版本號記於來源 metadata。正式素材只放 assets，源圖、停用素材、舊工具放 art_source，說明放 docs/art。art_source、docs、previews 帶 .gdignore。

唯一可編輯的動畫／素材資料是 assets/catalog.json。生成的三份 GDScript 由 tools/build_assets.py 更新。重新生成只更新 UI 裁切和資料，不會用影像連通域重新猜測角色或替換造型。
