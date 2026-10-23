extends RefCounted
## Generated from assets/catalog.json by tools/build_assets.py. Do not edit.
const SHEETS = {
    "assets/characters/bosses/bone_king.png": preload("res://assets/characters/bosses/bone_king.png"),
    "assets/characters/bosses/crystal_regent.png": preload("res://assets/characters/bosses/crystal_regent.png"),
    "assets/characters/bosses/drowned_oracle.png": preload("res://assets/characters/bosses/drowned_oracle.png"),
    "assets/characters/bosses/echo_queen.png": preload("res://assets/characters/bosses/echo_queen.png"),
    "assets/characters/bosses/lantern_warden.png": preload("res://assets/characters/bosses/lantern_warden.png"),
    "assets/characters/bosses/shardbreaker.png": preload("res://assets/characters/bosses/shardbreaker.png"),
    "assets/characters/bosses/spore_matriarch.png": preload("res://assets/characters/bosses/spore_matriarch.png"),
    "assets/characters/enemies/bat.png": preload("res://assets/characters/enemies/bat.png"),
    "assets/characters/enemies/frostfall_refined/frost_drake.png": preload("res://assets/characters/enemies/frostfall_refined/frost_drake.png"),
    "assets/characters/enemies/frostfall_refined/frost_king.png": preload("res://assets/characters/enemies/frostfall_refined/frost_king.png"),
    "assets/characters/enemies/frostfall_refined/ice_slime.png": preload("res://assets/characters/enemies/frostfall_refined/ice_slime.png"),
    "assets/characters/enemies/frostfall_refined/ice_wraith.png": preload("res://assets/characters/enemies/frostfall_refined/ice_wraith.png"),
    "assets/characters/enemies/frostfall_refined/snow_wolf.png": preload("res://assets/characters/enemies/frostfall_refined/snow_wolf.png"),
    "assets/characters/enemies/frostfall_refined/snow_yeti.png": preload("res://assets/characters/enemies/frostfall_refined/snow_yeti.png"),
    "assets/characters/enemies/golem.png": preload("res://assets/characters/enemies/golem.png"),
    "assets/characters/enemies/mushroom.png": preload("res://assets/characters/enemies/mushroom.png"),
    "assets/characters/enemies/windridge_a.png": preload("res://assets/characters/enemies/windridge_a.png"),
    "assets/characters/enemies/windridge_b.png": preload("res://assets/characters/enemies/windridge_b.png"),
    "assets/characters/enemies/wraith.png": preload("res://assets/characters/enemies/wraith.png"),
    "assets/characters/heroes/core_heroes.png": preload("res://assets/characters/heroes/core_heroes.png"),
    "assets/characters/heroes/druid.png": preload("res://assets/characters/heroes/druid.png"),
    "assets/characters/heroes/frostfall_refined/bard.png": preload("res://assets/characters/heroes/frostfall_refined/bard.png"),
    "assets/characters/heroes/frostfall_refined/dragoon.png": preload("res://assets/characters/heroes/frostfall_refined/dragoon.png"),
    "assets/characters/heroes/frostfall_refined/rune_witch.png": preload("res://assets/characters/heroes/frostfall_refined/rune_witch.png"),
    "assets/characters/heroes/frostfall_refined/trapper.png": preload("res://assets/characters/heroes/frostfall_refined/trapper.png"),
    "assets/characters/heroes/gunner.png": preload("res://assets/characters/heroes/gunner.png"),
    "assets/characters/heroes/paladin.png": preload("res://assets/characters/heroes/paladin.png"),
    "assets/characters/heroes/rogue.png": preload("res://assets/characters/heroes/rogue.png")
}
const DATA = {
  "warrior": {
    "sheet": "assets/characters/heroes/core_heroes.png",
    "frames": [
      [
        10,
        51,
        184,
        158
      ],
      [
        208,
        52,
        137,
        157
      ],
      [
        386,
        50,
        135,
        159
      ],
      [
        561,
        52,
        173,
        156
      ],
      [
        758,
        51,
        175,
        158
      ],
      [
        965,
        12,
        152,
        197
      ],
      [
        1162,
        53,
        240,
        156
      ],
      [
        1397,
        56,
        155,
        153
      ],
      [
        1570,
        133,
        237,
        79
      ],
      [
        1814,
        1,
        141,
        208
      ]
    ],
    "base_height": 158,
    "pivots": [
      [
        89.0,
        158
      ],
      [
        101.0,
        157
      ],
      [
        96.0,
        159
      ],
      [
        105.0,
        156
      ],
      [
        95.0,
        158
      ],
      [
        69.0,
        197
      ],
      [
        104.0,
        156
      ],
      [
        101.0,
        153
      ],
      [
        120.0,
        79
      ],
      [
        57.0,
        208
      ]
    ],
    "layout": "legacy10",
    "category": "heroes",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/heroes.png",
      "sha256": "b96ea719f56b6aac1f1c20f885d0a7d7ffbb915235194a07232a842b44316c7b"
    }
  },
  "wizard": {
    "sheet": "assets/characters/heroes/core_heroes.png",
    "frames": [
      [
        16,
        235,
        178,
        173
      ],
      [
        218,
        240,
        130,
        168
      ],
      [
        398,
        235,
        180,
        173
      ],
      [
        599,
        240,
        127,
        168
      ],
      [
        783,
        240,
        146,
        168
      ],
      [
        991,
        226,
        132,
        182
      ],
      [
        1168,
        252,
        234,
        156
      ],
      [
        1417,
        250,
        138,
        158
      ],
      [
        1572,
        324,
        252,
        90
      ],
      [
        1830,
        220,
        149,
        188
      ]
    ],
    "base_height": 173,
    "pivots": [
      [
        68.0,
        173
      ],
      [
        64.0,
        168
      ],
      [
        70.0,
        173
      ],
      [
        61.0,
        168
      ],
      [
        76.0,
        168
      ],
      [
        64.0,
        182
      ],
      [
        71.0,
        156
      ],
      [
        54.0,
        158
      ],
      [
        148.0,
        90
      ],
      [
        58.0,
        188
      ]
    ],
    "layout": "legacy10",
    "category": "heroes",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/heroes.png",
      "sha256": "b96ea719f56b6aac1f1c20f885d0a7d7ffbb915235194a07232a842b44316c7b"
    }
  },
  "cleric": {
    "sheet": "assets/characters/heroes/core_heroes.png",
    "frames": [
      [
        16,
        444,
        162,
        163
      ],
      [
        212,
        444,
        170,
        162
      ],
      [
        398,
        444,
        166,
        162
      ],
      [
        587,
        447,
        164,
        158
      ],
      [
        782,
        444,
        164,
        162
      ],
      [
        966,
        420,
        165,
        187
      ],
      [
        1154,
        446,
        232,
        160
      ],
      [
        1403,
        448,
        128,
        158
      ],
      [
        1571,
        522,
        253,
        95
      ],
      [
        1831,
        414,
        146,
        193
      ]
    ],
    "base_height": 163,
    "pivots": [
      [
        60.0,
        163
      ],
      [
        64.0,
        162
      ],
      [
        61.0,
        162
      ],
      [
        63.0,
        158
      ],
      [
        61.0,
        162
      ],
      [
        69.0,
        187
      ],
      [
        70.0,
        160
      ],
      [
        62.0,
        158
      ],
      [
        217.0,
        95
      ],
      [
        55.0,
        193
      ]
    ],
    "layout": "legacy10",
    "category": "heroes",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/heroes.png",
      "sha256": "b96ea719f56b6aac1f1c20f885d0a7d7ffbb915235194a07232a842b44316c7b"
    }
  },
  "ranger": {
    "sheet": "assets/characters/heroes/core_heroes.png",
    "frames": [
      [
        25,
        634,
        138,
        153
      ],
      [
        210,
        634,
        153,
        153
      ],
      [
        394,
        632,
        132,
        154
      ],
      [
        580,
        631,
        156,
        155
      ],
      [
        782,
        632,
        151,
        154
      ],
      [
        973,
        629,
        150,
        158
      ],
      [
        1166,
        630,
        207,
        158
      ],
      [
        1407,
        639,
        123,
        149
      ],
      [
        1570,
        698,
        237,
        89
      ],
      [
        1817,
        617,
        149,
        171
      ]
    ],
    "base_height": 153,
    "pivots": [
      [
        77.0,
        153
      ],
      [
        99.0,
        153
      ],
      [
        51.0,
        154
      ],
      [
        58.0,
        155
      ],
      [
        89.0,
        154
      ],
      [
        54.0,
        158
      ],
      [
        102.0,
        158
      ],
      [
        54.0,
        149
      ],
      [
        128.0,
        89
      ],
      [
        49.0,
        171
      ]
    ],
    "layout": "legacy10",
    "category": "heroes",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/heroes.png",
      "sha256": "b96ea719f56b6aac1f1c20f885d0a7d7ffbb915235194a07232a842b44316c7b"
    }
  },
  "orc": {
    "sheet": "assets/characters/enemies/windridge_a.png",
    "frames": [
      [
        36,
        138,
        149,
        141
      ],
      [
        230,
        138,
        134,
        140
      ],
      [
        420,
        137,
        127,
        143
      ],
      [
        610,
        134,
        129,
        147
      ],
      [
        786,
        137,
        142,
        143
      ],
      [
        999,
        75,
        122,
        206
      ],
      [
        1165,
        122,
        169,
        159
      ],
      [
        1384,
        142,
        131,
        138
      ],
      [
        1562,
        195,
        191,
        83
      ],
      [
        1813,
        66,
        130,
        215
      ]
    ],
    "base_height": 141,
    "pivots": [
      [
        76.0,
        141
      ],
      [
        72.0,
        140
      ],
      [
        60.0,
        143
      ],
      [
        55.0,
        147
      ],
      [
        70.0,
        143
      ],
      [
        54.0,
        206
      ],
      [
        92.0,
        159
      ],
      [
        58.0,
        138
      ],
      [
        100.0,
        83
      ],
      [
        54.0,
        215
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_a.png",
      "sha256": "e753c55f3c88f47ca02cb5d5eec10d226302311667ab124201fb73442b513f69"
    }
  },
  "goblin": {
    "sheet": "assets/characters/enemies/windridge_a.png",
    "frames": [
      [
        44,
        405,
        129,
        114
      ],
      [
        236,
        407,
        125,
        113
      ],
      [
        411,
        406,
        128,
        114
      ],
      [
        599,
        405,
        129,
        116
      ],
      [
        794,
        406,
        126,
        114
      ],
      [
        994,
        391,
        119,
        130
      ],
      [
        1173,
        396,
        146,
        125
      ],
      [
        1387,
        400,
        124,
        121
      ],
      [
        1592,
        454,
        178,
        65
      ],
      [
        1829,
        392,
        121,
        129
      ]
    ],
    "base_height": 114,
    "pivots": [
      [
        63.0,
        114
      ],
      [
        57.0,
        113
      ],
      [
        64.0,
        114
      ],
      [
        62.0,
        116
      ],
      [
        57.0,
        114
      ],
      [
        49.0,
        130
      ],
      [
        77.0,
        125
      ],
      [
        65.0,
        121
      ],
      [
        81.5,
        65
      ],
      [
        56.0,
        129
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_a.png",
      "sha256": "e753c55f3c88f47ca02cb5d5eec10d226302311667ab124201fb73442b513f69"
    }
  },
  "skeleton": {
    "sheet": "assets/characters/enemies/windridge_a.png",
    "frames": [
      [
        57,
        618,
        125,
        120
      ],
      [
        242,
        618,
        122,
        120
      ],
      [
        422,
        619,
        125,
        120
      ],
      [
        611,
        618,
        124,
        121
      ],
      [
        799,
        617,
        125,
        122
      ],
      [
        1004,
        577,
        118,
        163
      ],
      [
        1169,
        611,
        156,
        130
      ],
      [
        1390,
        624,
        121,
        118
      ],
      [
        1577,
        672,
        193,
        65
      ],
      [
        1838,
        609,
        114,
        129
      ]
    ],
    "base_height": 120,
    "pivots": [
      [
        57.0,
        120
      ],
      [
        54.0,
        120
      ],
      [
        53.0,
        120
      ],
      [
        55.0,
        121
      ],
      [
        59.0,
        122
      ],
      [
        50.0,
        163
      ],
      [
        89.0,
        130
      ],
      [
        68.0,
        118
      ],
      [
        81.0,
        65
      ],
      [
        42.5,
        129
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_a.png",
      "sha256": "e753c55f3c88f47ca02cb5d5eec10d226302311667ab124201fb73442b513f69"
    }
  },
  "wolf": {
    "sheet": "assets/characters/enemies/windridge_b.png",
    "frames": [
      [
        25,
        189,
        188,
        123
      ],
      [
        229,
        187,
        200,
        126
      ],
      [
        422,
        188,
        195,
        124
      ],
      [
        614,
        188,
        179,
        124
      ],
      [
        804,
        190,
        184,
        122
      ],
      [
        995,
        194,
        172,
        118
      ],
      [
        1180,
        158,
        211,
        154
      ],
      [
        1405,
        168,
        163,
        144
      ],
      [
        1581,
        222,
        199,
        90
      ],
      [
        1794,
        141,
        168,
        171
      ]
    ],
    "base_height": 123,
    "pivots": [
      [
        76.0,
        123
      ],
      [
        92.0,
        126
      ],
      [
        90.0,
        124
      ],
      [
        74.0,
        124
      ],
      [
        76.0,
        122
      ],
      [
        72.0,
        118
      ],
      [
        187.0,
        154
      ],
      [
        71.0,
        144
      ],
      [
        89.0,
        90
      ],
      [
        72.0,
        171
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_b.png",
      "sha256": "3433844b50daa06f855c533afa86100eda05d499b11096fd417f182fd1acf10e"
    }
  },
  "necromancer": {
    "sheet": "assets/characters/enemies/windridge_b.png",
    "frames": [
      [
        34,
        342,
        175,
        217
      ],
      [
        234,
        342,
        171,
        220
      ],
      [
        425,
        340,
        174,
        222
      ],
      [
        614,
        342,
        177,
        221
      ],
      [
        814,
        346,
        166,
        216
      ],
      [
        1005,
        331,
        164,
        231
      ],
      [
        1167,
        377,
        221,
        186
      ],
      [
        1401,
        370,
        172,
        192
      ],
      [
        1581,
        473,
        225,
        97
      ],
      [
        1793,
        333,
        177,
        228
      ]
    ],
    "base_height": 217,
    "pivots": [
      [
        101.0,
        217
      ],
      [
        94.0,
        220
      ],
      [
        98.0,
        222
      ],
      [
        94.0,
        221
      ],
      [
        92.0,
        216
      ],
      [
        95.0,
        231
      ],
      [
        143.0,
        186
      ],
      [
        110.0,
        192
      ],
      [
        98.0,
        97
      ],
      [
        96.0,
        228
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_b.png",
      "sha256": "3433844b50daa06f855c533afa86100eda05d499b11096fd417f182fd1acf10e"
    }
  },
  "slime": {
    "sheet": "assets/characters/enemies/windridge_b.png",
    "frames": [
      [
        35,
        652,
        153,
        105
      ],
      [
        247,
        648,
        155,
        99
      ],
      [
        436,
        617,
        146,
        128
      ],
      [
        622,
        665,
        159,
        92
      ],
      [
        826,
        648,
        153,
        104
      ],
      [
        1008,
        665,
        150,
        91
      ],
      [
        1170,
        638,
        213,
        118
      ],
      [
        1416,
        662,
        150,
        97
      ],
      [
        1582,
        688,
        194,
        70
      ],
      [
        1797,
        590,
        154,
        168
      ]
    ],
    "base_height": 105,
    "pivots": [
      [
        76.0,
        105
      ],
      [
        27.0,
        99
      ],
      [
        128.0,
        128
      ],
      [
        78.5,
        92
      ],
      [
        43.0,
        104
      ],
      [
        70.0,
        91
      ],
      [
        143.0,
        118
      ],
      [
        74.0,
        97
      ],
      [
        84.0,
        70
      ],
      [
        76.0,
        168
      ]
    ],
    "layout": "legacy10",
    "category": "enemies",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/enemies_b.png",
      "sha256": "3433844b50daa06f855c533afa86100eda05d499b11096fd417f182fd1acf10e"
    }
  },
  "bone_king": {
    "sheet": "assets/characters/bosses/bone_king.png",
    "frames": [
      [
        93,
        126,
        231,
        241
      ],
      [
        464,
        125,
        277,
        242
      ],
      [
        847,
        132,
        259,
        237
      ],
      [
        1233,
        131,
        264,
        238
      ],
      [
        1640,
        131,
        268,
        238
      ],
      [
        54,
        450,
        251,
        262
      ],
      [
        410,
        496,
        335,
        216
      ],
      [
        871,
        486,
        250,
        231
      ],
      [
        1221,
        597,
        318,
        126
      ],
      [
        1657,
        429,
        260,
        285
      ]
    ],
    "base_height": 241,
    "pivots": [
      [
        74.0,
        241
      ],
      [
        132.0,
        242
      ],
      [
        96.0,
        237
      ],
      [
        99.0,
        238
      ],
      [
        95.0,
        238
      ],
      [
        100.0,
        262
      ],
      [
        183.0,
        216
      ],
      [
        130.0,
        231
      ],
      [
        170.0,
        126
      ],
      [
        132.0,
        285
      ]
    ],
    "layout": "legacy10",
    "category": "bosses",
    "poses": {
      "idle": [
        0
      ],
      "walk": [
        1,
        2,
        3,
        4
      ],
      "attack_windup": 5,
      "attack_impact": 6,
      "recovery": 6,
      "cast_windup": 5,
      "cast_impact": 6,
      "hurt": 7,
      "falling": 8,
      "down": 8,
      "victory": 9,
      "special_windup": 9,
      "special_impact": 6
    },
    "source": {
      "release": "10.0.0-test1",
      "path": "bonekeep/assets/animations/bone_king.png",
      "sha256": "4c41193d0aade9456f44dec2990b637597752d0e6ba87e7359e916d5c518bb55"
    }
  },
  "paladin": {
    "sheet": "assets/characters/heroes/paladin.png",
    "layout": "actions16",
    "frames": [
      [
        64,
        107,
        173,
        166
      ],
      [
        377,
        106,
        174,
        167
      ],
      [
        678,
        106,
        208,
        167
      ],
      [
        1000,
        109,
        197,
        164
      ],
      [
        64,
        417,
        195,
        165
      ],
      [
        384,
        416,
        172,
        166
      ],
      [
        684,
        380,
        181,
        202
      ],
      [
        962,
        404,
        249,
        178
      ],
      [
        60,
        725,
        179,
        170
      ],
      [
        369,
        667,
        176,
        227
      ],
      [
        655,
        712,
        255,
        182
      ],
      [
        1013,
        737,
        181,
        159
      ],
      [
        63,
        1046,
        172,
        137
      ],
      [
        352,
        1108,
        240,
        77
      ],
      [
        696,
        976,
        174,
        209
      ],
      [
        993,
        990,
        216,
        195
      ]
    ],
    "pivots": [
      [
        95.9,
        165
      ],
      [
        101.60000000000002,
        166
      ],
      [
        106.29999999999995,
        166
      ],
      [
        105.0,
        163
      ],
      [
        99.1,
        164
      ],
      [
        103.80000000000001,
        165
      ],
      [
        93.60000000000002,
        201
      ],
      [
        104.09999999999991,
        177
      ],
      [
        95.4,
        169
      ],
      [
        96.10000000000002,
        226
      ],
      [
        88.20000000000005,
        181
      ],
      [
        90.40000000000009,
        158
      ],
      [
        90.30000000000001,
        136
      ],
      [
        121.19999999999999,
        76
      ],
      [
        99.29999999999995,
        208
      ],
      [
        108.90000000000009,
        194
      ]
    ],
    "base_height": 164,
    "portrait": [
      132,
      113,
      66,
      106
    ],
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/paladin.png",
      "sha256": "a76c59246d5c3f64e5dce7067d26e3c1a1228f539b402166d3252284e7913c46"
    }
  },
  "rogue": {
    "sheet": "assets/characters/heroes/rogue.png",
    "layout": "actions16",
    "frames": [
      [
        83,
        113,
        151,
        148
      ],
      [
        396,
        114,
        151,
        149
      ],
      [
        702,
        117,
        164,
        146
      ],
      [
        1019,
        114,
        151,
        149
      ],
      [
        82,
        421,
        154,
        144
      ],
      [
        401,
        422,
        146,
        143
      ],
      [
        703,
        416,
        168,
        149
      ],
      [
        1013,
        433,
        171,
        131
      ],
      [
        85,
        733,
        158,
        130
      ],
      [
        380,
        727,
        173,
        134
      ],
      [
        692,
        727,
        218,
        136
      ],
      [
        1023,
        726,
        149,
        137
      ],
      [
        70,
        1046,
        157,
        125
      ],
      [
        382,
        1097,
        215,
        74
      ],
      [
        709,
        986,
        158,
        185
      ],
      [
        1012,
        1015,
        179,
        152
      ]
    ],
    "pivots": [
      [
        83.9,
        147
      ],
      [
        80.60000000000002,
        148
      ],
      [
        88.79999999999995,
        145
      ],
      [
        88.09999999999991,
        148
      ],
      [
        88.30000000000001,
        143
      ],
      [
        81.10000000000002,
        142
      ],
      [
        95.0,
        148
      ],
      [
        95.0,
        130
      ],
      [
        91.0,
        129
      ],
      [
        98.89999999999998,
        133
      ],
      [
        113.10000000000002,
        135
      ],
      [
        77.20000000000005,
        136
      ],
      [
        86.19999999999999,
        124
      ],
      [
        109.0,
        73
      ],
      [
        83.60000000000002,
        184
      ],
      [
        98.20000000000005,
        151
      ]
    ],
    "base_height": 146,
    "portrait": [
      144,
      116,
      57,
      91
    ],
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/rogue.png",
      "sha256": "7f2fc30936eb0d47eafaf12352dbf8f20c24d920a8517606a4d07723c8dfdc04"
    }
  },
  "druid": {
    "sheet": "assets/characters/heroes/druid.png",
    "layout": "actions16",
    "frames": [
      [
        73,
        96,
        181,
        189
      ],
      [
        388,
        96,
        180,
        189
      ],
      [
        692,
        96,
        197,
        190
      ],
      [
        1003,
        100,
        185,
        186
      ],
      [
        73,
        395,
        199,
        192
      ],
      [
        388,
        393,
        191,
        196
      ],
      [
        687,
        391,
        198,
        198
      ],
      [
        987,
        404,
        244,
        183
      ],
      [
        66,
        691,
        207,
        193
      ],
      [
        389,
        687,
        174,
        197
      ],
      [
        691,
        688,
        210,
        198
      ],
      [
        1009,
        697,
        196,
        187
      ],
      [
        65,
        987,
        193,
        177
      ],
      [
        351,
        1080,
        267,
        97
      ],
      [
        695,
        952,
        204,
        219
      ],
      [
        998,
        984,
        197,
        186
      ]
    ],
    "pivots": [
      [
        104,
        188
      ],
      [
        101,
        188
      ],
      [
        101,
        189
      ],
      [
        97,
        185
      ],
      [
        107,
        191
      ],
      [
        104,
        195
      ],
      [
        103,
        197
      ],
      [
        103,
        182
      ],
      [
        109,
        192
      ],
      [
        95,
        196
      ],
      [
        104,
        197
      ],
      [
        99,
        186
      ],
      [
        102,
        176
      ],
      [
        134,
        96
      ],
      [
        95,
        218
      ],
      [
        106,
        185
      ]
    ],
    "base_height": 187,
    "portrait": [
      139,
      96,
      80,
      128
    ],
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/druid.png",
      "sha256": "9dfb998c67785c05d5f5fcb9babab81c90ed86014264109c96e3712992b74c5e"
    }
  },
  "gunner": {
    "sheet": "assets/characters/heroes/gunner.png",
    "layout": "actions16",
    "frames": [
      [
        101,
        128,
        151,
        150
      ],
      [
        411,
        129,
        152,
        149
      ],
      [
        714,
        128,
        150,
        150
      ],
      [
        1029,
        126,
        149,
        152
      ],
      [
        98,
        427,
        159,
        153
      ],
      [
        413,
        423,
        163,
        158
      ],
      [
        710,
        424,
        160,
        156
      ],
      [
        1013,
        426,
        172,
        156
      ],
      [
        97,
        720,
        164,
        154
      ],
      [
        407,
        718,
        169,
        157
      ],
      [
        696,
        728,
        181,
        147
      ],
      [
        1015,
        716,
        173,
        161
      ],
      [
        90,
        1029,
        161,
        119
      ],
      [
        384,
        1079,
        213,
        70
      ],
      [
        705,
        974,
        169,
        174
      ],
      [
        1026,
        1015,
        171,
        133
      ]
    ],
    "pivots": [
      [
        70.69999999999999,
        149
      ],
      [
        72.30000000000001,
        148
      ],
      [
        68.79999999999995,
        149
      ],
      [
        68.59999999999991,
        151
      ],
      [
        73.19999999999999,
        152
      ],
      [
        72.60000000000002,
        157
      ],
      [
        76.89999999999998,
        155
      ],
      [
        79.20000000000005,
        155
      ],
      [
        75.69999999999999,
        153
      ],
      [
        90.19999999999999,
        156
      ],
      [
        88.39999999999998,
        146
      ],
      [
        88.0,
        160
      ],
      [
        77.69999999999999,
        118
      ],
      [
        107.39999999999998,
        69
      ],
      [
        79.60000000000002,
        173
      ],
      [
        89.29999999999995,
        132
      ]
    ],
    "base_height": 148,
    "portrait": [
      152,
      130,
      55,
      88
    ],
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/gunner.png",
      "sha256": "691640080fa86eab21c65096a26aee53b4a51cc5db6844a8257946910676b861"
    }
  },
  "golem": {
    "sheet": "assets/characters/enemies/golem.png",
    "layout": "actions16",
    "frames": [
      [
        69,
        110,
        200,
        186
      ],
      [
        378,
        115,
        202,
        182
      ],
      [
        669,
        122,
        215,
        177
      ],
      [
        1007,
        125,
        192,
        173
      ],
      [
        64,
        424,
        217,
        185
      ],
      [
        390,
        425,
        198,
        184
      ],
      [
        696,
        409,
        188,
        200
      ],
      [
        955,
        447,
        249,
        163
      ],
      [
        63,
        733,
        212,
        168
      ],
      [
        391,
        701,
        198,
        200
      ],
      [
        674,
        732,
        211,
        169
      ],
      [
        1015,
        737,
        174,
        164
      ],
      [
        60,
        1047,
        211,
        137
      ],
      [
        353,
        1102,
        254,
        83
      ],
      [
        700,
        984,
        192,
        199
      ],
      [
        980,
        1005,
        228,
        178
      ]
    ],
    "pivots": [
      [
        96.80000000000001,
        185
      ],
      [
        100.19999999999999,
        181
      ],
      [
        109.89999999999998,
        176
      ],
      [
        95.59999999999991,
        172
      ],
      [
        105.69999999999999,
        184
      ],
      [
        99.39999999999998,
        183
      ],
      [
        95.20000000000005,
        199
      ],
      [
        144.0999999999999,
        162
      ],
      [
        99.6,
        167
      ],
      [
        99.80000000000001,
        199
      ],
      [
        111.5,
        168
      ],
      [
        89.59999999999991,
        163
      ],
      [
        108.80000000000001,
        136
      ],
      [
        130.7,
        82
      ],
      [
        105.20000000000005,
        198
      ],
      [
        124.29999999999995,
        177
      ]
    ],
    "base_height": 184,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/golem.png",
      "sha256": "d1744eac6d3a0961f7040f2013921ac0c98543f3b74fa1a69b1dd18dbcd764f7"
    }
  },
  "bat": {
    "sheet": "assets/characters/enemies/bat.png",
    "layout": "actions16",
    "frames": [
      [
        50,
        116,
        237,
        164
      ],
      [
        364,
        121,
        220,
        160
      ],
      [
        637,
        148,
        286,
        130
      ],
      [
        951,
        141,
        273,
        137
      ],
      [
        59,
        446,
        218,
        145
      ],
      [
        359,
        420,
        240,
        162
      ],
      [
        689,
        372,
        217,
        215
      ],
      [
        918,
        428,
        311,
        156
      ],
      [
        46,
        731,
        258,
        145
      ],
      [
        377,
        683,
        204,
        194
      ],
      [
        635,
        677,
        288,
        191
      ],
      [
        986,
        724,
        202,
        150
      ],
      [
        70,
        1028,
        192,
        137
      ],
      [
        368,
        1073,
        241,
        92
      ],
      [
        649,
        975,
        270,
        186
      ],
      [
        993,
        974,
        212,
        181
      ]
    ],
    "pivots": [
      [
        115.0,
        170.0
      ],
      [
        105.0,
        165.0
      ],
      [
        132.0,
        142.0
      ],
      [
        130.0,
        146.0
      ],
      [
        106.0,
        129.0
      ],
      [
        111.0,
        168.0
      ],
      [
        97,
        230
      ],
      [
        172,
        172
      ],
      [
        124,
        163
      ],
      [
        93,
        207
      ],
      [
        151,
        222
      ],
      [
        108,
        160
      ],
      [
        95,
        136
      ],
      [
        118,
        91
      ],
      [
        144,
        207
      ],
      [
        107,
        206
      ]
    ],
    "base_height": 162,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/bat.png",
      "sha256": "61672850d562bc49ab2d90b3dcad6bbea88ebded660b9f05e4e857b474554bd9"
    }
  },
  "mushroom": {
    "sheet": "assets/characters/enemies/mushroom.png",
    "layout": "actions16",
    "frames": [
      [
        52,
        227,
        231,
        187
      ],
      [
        362,
        223,
        232,
        191
      ],
      [
        656,
        234,
        247,
        181
      ],
      [
        973,
        234,
        248,
        180
      ],
      [
        34,
        511,
        254,
        184
      ],
      [
        359,
        510,
        243,
        183
      ],
      [
        675,
        482,
        225,
        213
      ],
      [
        950,
        525,
        275,
        167
      ],
      [
        45,
        805,
        242,
        162
      ],
      [
        354,
        755,
        253,
        212
      ],
      [
        651,
        769,
        273,
        201
      ],
      [
        976,
        791,
        238,
        176
      ],
      [
        36,
        1087,
        251,
        130
      ],
      [
        330,
        1110,
        282,
        99
      ],
      [
        653,
        1034,
        259,
        180
      ],
      [
        962,
        1014,
        253,
        202
      ]
    ],
    "pivots": [
      [
        116,
        186
      ],
      [
        115,
        190
      ],
      [
        124,
        180
      ],
      [
        122,
        179
      ],
      [
        129,
        183
      ],
      [
        121,
        182
      ],
      [
        115,
        212
      ],
      [
        146,
        166
      ],
      [
        123,
        161
      ],
      [
        125,
        211
      ],
      [
        138,
        200
      ],
      [
        119,
        175
      ],
      [
        127,
        129
      ],
      [
        144,
        98
      ],
      [
        134,
        179
      ],
      [
        133,
        201
      ]
    ],
    "base_height": 185,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/mushroom.png",
      "sha256": "f215b7388c06cade9c79e74d792c15d7b0f802081d39a15b67f42dac6070bc43"
    }
  },
  "wraith": {
    "sheet": "assets/characters/enemies/wraith.png",
    "layout": "actions16",
    "frames": [
      [
        56,
        115,
        233,
        191
      ],
      [
        366,
        112,
        232,
        203
      ],
      [
        664,
        112,
        245,
        200
      ],
      [
        971,
        116,
        244,
        200
      ],
      [
        46,
        408,
        247,
        186
      ],
      [
        370,
        408,
        236,
        189
      ],
      [
        683,
        381,
        230,
        229
      ],
      [
        958,
        419,
        267,
        174
      ],
      [
        52,
        703,
        246,
        188
      ],
      [
        384,
        701,
        195,
        200
      ],
      [
        647,
        714,
        280,
        177
      ],
      [
        1010,
        715,
        210,
        192
      ],
      [
        58,
        1043,
        236,
        142
      ],
      [
        352,
        1103,
        319,
        81
      ],
      [
        671,
        967,
        243,
        217
      ],
      [
        993,
        982,
        224,
        203
      ]
    ],
    "pivots": [
      [
        113.0,
        194.60000000000002
      ],
      [
        118.89999999999998,
        202.89999999999998
      ],
      [
        123.0,
        209.5
      ],
      [
        132.70000000000005,
        202.8
      ],
      [
        123.5,
        201.70000000000005
      ],
      [
        115.10000000000002,
        193.29999999999995
      ],
      [
        110.0,
        228.0
      ],
      [
        150.4000000000001,
        196.89999999999998
      ],
      [
        119.69999999999999,
        202.70000000000005
      ],
      [
        97.5,
        206.29999999999995
      ],
      [
        144.60000000000002,
        192.20000000000005
      ],
      [
        99.70000000000005,
        198.5
      ],
      [
        114.19999999999999,
        141
      ],
      [
        152.0,
        80
      ],
      [
        119.20000000000005,
        230.20000000000005
      ],
      [
        112.90000000000009,
        217.4000000000001
      ]
    ],
    "base_height": 189,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/wraith.png",
      "sha256": "a5aa1a7ad6d5fdf170e22542e8f2d1edb0b290d786cbb03849e16accf6555dee"
    }
  },
  "shardbreaker": {
    "sheet": "assets/characters/bosses/shardbreaker.png",
    "layout": "actions16",
    "frames": [
      [
        28,
        50,
        257,
        248
      ],
      [
        341,
        50,
        257,
        248
      ],
      [
        649,
        59,
        271,
        240
      ],
      [
        971,
        50,
        253,
        249
      ],
      [
        23,
        356,
        257,
        255
      ],
      [
        337,
        361,
        272,
        250
      ],
      [
        634,
        347,
        285,
        265
      ],
      [
        926,
        402,
        314,
        210
      ],
      [
        31,
        699,
        258,
        223
      ],
      [
        312,
        669,
        311,
        253
      ],
      [
        636,
        703,
        308,
        225
      ],
      [
        986,
        705,
        234,
        218
      ],
      [
        40,
        1021,
        252,
        186
      ],
      [
        313,
        1077,
        310,
        148
      ],
      [
        625,
        965,
        293,
        254
      ],
      [
        951,
        996,
        285,
        223
      ]
    ],
    "pivots": [
      [
        137,
        247
      ],
      [
        136,
        247
      ],
      [
        141,
        239
      ],
      [
        134,
        248
      ],
      [
        141,
        254
      ],
      [
        140,
        249
      ],
      [
        156,
        264
      ],
      [
        169,
        209
      ],
      [
        137,
        222
      ],
      [
        168,
        252
      ],
      [
        154,
        224
      ],
      [
        119,
        217
      ],
      [
        125,
        185
      ],
      [
        160,
        147
      ],
      [
        165,
        253
      ],
      [
        154,
        222
      ]
    ],
    "base_height": 246,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/shardbreaker.png",
      "sha256": "bc7d33ccae1d35d2aaf2ee5bbb2fa2eb722dd383b515bb0022ea0bf3607106b9"
    }
  },
  "spore_matriarch": {
    "sheet": "assets/characters/bosses/spore_matriarch.png",
    "layout": "actions16",
    "frames": [
      [
        82,
        119,
        188,
        176
      ],
      [
        386,
        119,
        188,
        176
      ],
      [
        701,
        118,
        197,
        178
      ],
      [
        998,
        121,
        192,
        174
      ],
      [
        84,
        408,
        193,
        184
      ],
      [
        391,
        407,
        200,
        187
      ],
      [
        699,
        406,
        204,
        189
      ],
      [
        980,
        410,
        222,
        184
      ],
      [
        79,
        690,
        206,
        193
      ],
      [
        379,
        700,
        213,
        185
      ],
      [
        693,
        698,
        234,
        189
      ],
      [
        1004,
        705,
        191,
        177
      ],
      [
        77,
        1032,
        199,
        131
      ],
      [
        374,
        1060,
        237,
        98
      ],
      [
        695,
        982,
        203,
        184
      ],
      [
        1003,
        985,
        197,
        181
      ]
    ],
    "pivots": [
      [
        94,
        175
      ],
      [
        94,
        175
      ],
      [
        99,
        177
      ],
      [
        103,
        173
      ],
      [
        96,
        183
      ],
      [
        100,
        186
      ],
      [
        101,
        188
      ],
      [
        123,
        183
      ],
      [
        99,
        192
      ],
      [
        106,
        184
      ],
      [
        112,
        188
      ],
      [
        100,
        176
      ],
      [
        102,
        130
      ],
      [
        116,
        97
      ],
      [
        106,
        183
      ],
      [
        102,
        180
      ]
    ],
    "base_height": 174,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/spore_matriarch.png",
      "sha256": "e63ec47a8b45f349f25a3b86597b65ede793b5446809d1ada342bca364c593b7"
    }
  },
  "drowned_oracle": {
    "sheet": "assets/characters/bosses/drowned_oracle.png",
    "layout": "actions16",
    "frames": [
      [
        64,
        121,
        198,
        184
      ],
      [
        372,
        115,
        210,
        194
      ],
      [
        674,
        115,
        202,
        195
      ],
      [
        988,
        115,
        221,
        196
      ],
      [
        66,
        402,
        209,
        190
      ],
      [
        376,
        403,
        221,
        194
      ],
      [
        700,
        396,
        170,
        208
      ],
      [
        968,
        405,
        251,
        199
      ],
      [
        65,
        690,
        217,
        200
      ],
      [
        393,
        672,
        201,
        231
      ],
      [
        653,
        694,
        260,
        205
      ],
      [
        1008,
        702,
        206,
        186
      ],
      [
        62,
        1032,
        225,
        147
      ],
      [
        362,
        1091,
        265,
        93
      ],
      [
        714,
        979,
        178,
        202
      ],
      [
        1022,
        981,
        185,
        210
      ]
    ],
    "pivots": [
      [
        99,
        183
      ],
      [
        106,
        193
      ],
      [
        106,
        194
      ],
      [
        112,
        195
      ],
      [
        101,
        189
      ],
      [
        107,
        193
      ],
      [
        93,
        207
      ],
      [
        142,
        198
      ],
      [
        106,
        199
      ],
      [
        93,
        230
      ],
      [
        137,
        204
      ],
      [
        102,
        185
      ],
      [
        111,
        146
      ],
      [
        128,
        92
      ],
      [
        88,
        201
      ],
      [
        88,
        209
      ]
    ],
    "base_height": 182,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/drowned_oracle.png",
      "sha256": "499a76ee40339e808a6d92ce5f270d6173a17b2a501b1403124595b677d80488"
    }
  },
  "echo_queen": {
    "sheet": "assets/characters/bosses/echo_queen.png",
    "layout": "actions16",
    "frames": [
      [
        70,
        114,
        201,
        158
      ],
      [
        366,
        114,
        216,
        158
      ],
      [
        660,
        141,
        234,
        131
      ],
      [
        974,
        154,
        239,
        114
      ],
      [
        51,
        465,
        256,
        104
      ],
      [
        354,
        457,
        263,
        114
      ],
      [
        679,
        432,
        203,
        144
      ],
      [
        977,
        433,
        233,
        140
      ],
      [
        52,
        740,
        229,
        136
      ],
      [
        368,
        714,
        216,
        163
      ],
      [
        637,
        723,
        279,
        154
      ],
      [
        996,
        750,
        212,
        124
      ],
      [
        57,
        1068,
        216,
        95
      ],
      [
        344,
        1098,
        264,
        67
      ],
      [
        650,
        1023,
        267,
        142
      ],
      [
        977,
        1016,
        223,
        157
      ]
    ],
    "pivots": [
      [
        88,
        165
      ],
      [
        98,
        165
      ],
      [
        112,
        138
      ],
      [
        126,
        121
      ],
      [
        120,
        113
      ],
      [
        122,
        121
      ],
      [
        97,
        143
      ],
      [
        129,
        139
      ],
      [
        110,
        135
      ],
      [
        106,
        162
      ],
      [
        137,
        153
      ],
      [
        113,
        123
      ],
      [
        102,
        94
      ],
      [
        136,
        66
      ],
      [
        126,
        141
      ],
      [
        123,
        156
      ]
    ],
    "base_height": 156,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/echo_queen.png",
      "sha256": "e22d8316adb7a672dd2542a6468c476c42ca376f7916ddf55886fd29a838a9d5"
    }
  },
  "lantern_warden": {
    "sheet": "assets/characters/bosses/lantern_warden.png",
    "layout": "actions16",
    "frames": [
      [
        32,
        23,
        311,
        240
      ],
      [
        384,
        23,
        316,
        239
      ],
      [
        752,
        23,
        319,
        240
      ],
      [
        1108,
        25,
        327,
        238
      ],
      [
        25,
        293,
        311,
        241
      ],
      [
        376,
        293,
        331,
        241
      ],
      [
        754,
        287,
        306,
        247
      ],
      [
        1076,
        328,
        360,
        206
      ],
      [
        25,
        577,
        330,
        217
      ],
      [
        462,
        562,
        223,
        237
      ],
      [
        705,
        570,
        412,
        226
      ],
      [
        1137,
        579,
        299,
        214
      ],
      [
        26,
        854,
        296,
        187
      ],
      [
        372,
        926,
        360,
        132
      ],
      [
        776,
        811,
        282,
        236
      ],
      [
        1112,
        809,
        321,
        247
      ]
    ],
    "pivots": [
      [
        179,
        239
      ],
      [
        181,
        238
      ],
      [
        179,
        239
      ],
      [
        182,
        237
      ],
      [
        183,
        240
      ],
      [
        188,
        240
      ],
      [
        167,
        246
      ],
      [
        244,
        205
      ],
      [
        184,
        216
      ],
      [
        93,
        236
      ],
      [
        226,
        225
      ],
      [
        164,
        213
      ],
      [
        158,
        186
      ],
      [
        177,
        131
      ],
      [
        152,
        235
      ],
      [
        173,
        246
      ]
    ],
    "base_height": 238,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/lantern_warden.png",
      "sha256": "1a9a03e0d8c6a212d3f5530888d51085e613bb59389e7ebb98889d8783ded3c4"
    }
  },
  "crystal_regent": {
    "sheet": "assets/characters/bosses/crystal_regent.png",
    "layout": "actions16",
    "frames": [
      [
        76,
        118,
        185,
        176
      ],
      [
        385,
        119,
        186,
        175
      ],
      [
        677,
        120,
        199,
        174
      ],
      [
        984,
        124,
        201,
        171
      ],
      [
        71,
        404,
        208,
        179
      ],
      [
        385,
        404,
        207,
        179
      ],
      [
        706,
        403,
        174,
        184
      ],
      [
        968,
        441,
        238,
        144
      ],
      [
        70,
        703,
        207,
        163
      ],
      [
        377,
        689,
        215,
        176
      ],
      [
        666,
        690,
        219,
        179
      ],
      [
        996,
        698,
        201,
        170
      ],
      [
        68,
        1027,
        205,
        131
      ],
      [
        371,
        1100,
        240,
        70
      ],
      [
        716,
        941,
        173,
        220
      ],
      [
        991,
        981,
        207,
        182
      ]
    ],
    "pivots": [
      [
        107,
        175
      ],
      [
        100,
        174
      ],
      [
        102,
        173
      ],
      [
        116,
        170
      ],
      [
        113,
        178
      ],
      [
        105,
        178
      ],
      [
        84,
        183
      ],
      [
        155,
        143
      ],
      [
        117,
        162
      ],
      [
        111,
        175
      ],
      [
        117,
        178
      ],
      [
        124,
        169
      ],
      [
        112,
        130
      ],
      [
        119,
        69
      ],
      [
        86,
        219
      ],
      [
        109,
        181
      ]
    ],
    "base_height": 174,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "7.0.0",
      "archive": "BONEKEEP_Crystal_Caverns_Godot_4.7.2_v7.0.0.zip",
      "path": "bonekeep/assets/animations/v7/crystal_regent.png",
      "sha256": "28401f3b339d89679a4fd64eaf35d28e8a89822c72c0b186f7a37cd809c7f3bb"
    }
  },
  "dragoon": {
    "sheet": "assets/characters/heroes/frostfall_refined/dragoon.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        315,
        330
      ],
      [
        315,
        0,
        325,
        330
      ],
      [
        640,
        0,
        305,
        330
      ],
      [
        945,
        0,
        309,
        330
      ],
      [
        0,
        330,
        315,
        297
      ],
      [
        315,
        330,
        325,
        297
      ],
      [
        640,
        330,
        305,
        297
      ],
      [
        945,
        330,
        309,
        297
      ],
      [
        0,
        627,
        315,
        318
      ],
      [
        315,
        627,
        325,
        318
      ],
      [
        640,
        627,
        305,
        318
      ],
      [
        945,
        627,
        309,
        318
      ],
      [
        0,
        945,
        315,
        309
      ],
      [
        315,
        945,
        325,
        309
      ],
      [
        640,
        945,
        305,
        309
      ],
      [
        945,
        945,
        309,
        309
      ]
    ],
    "pivots": [
      [
        179,
        293
      ],
      [
        177,
        293
      ],
      [
        149,
        293
      ],
      [
        155,
        293
      ],
      [
        171,
        253
      ],
      [
        184,
        253
      ],
      [
        162,
        253
      ],
      [
        131,
        253
      ],
      [
        181,
        278
      ],
      [
        182,
        278
      ],
      [
        158,
        278
      ],
      [
        180,
        274
      ],
      [
        175,
        255
      ],
      [
        178,
        253
      ],
      [
        146,
        256
      ],
      [
        161,
        256
      ]
    ],
    "base_height": 182,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_heroes/dragoon_draft02.png",
      "sha256": "fc0001447a0e327a53e45b5aa9fca5a780c1d3bd5003c1382082b619be889d56"
    },
    "preview_bounds": [
      52,
      61,
      212,
      241
    ]
  },
  "rune_witch": {
    "sheet": "assets/characters/heroes/frostfall_refined/rune_witch.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        318,
        365
      ],
      [
        318,
        0,
        324,
        365
      ],
      [
        642,
        0,
        318,
        365
      ],
      [
        960,
        0,
        294,
        365
      ],
      [
        0,
        365,
        318,
        325
      ],
      [
        318,
        365,
        324,
        325
      ],
      [
        642,
        365,
        318,
        325
      ],
      [
        960,
        365,
        294,
        325
      ],
      [
        0,
        690,
        318,
        290
      ],
      [
        318,
        690,
        324,
        290
      ],
      [
        642,
        690,
        318,
        290
      ],
      [
        960,
        690,
        294,
        290
      ],
      [
        0,
        980,
        318,
        274
      ],
      [
        318,
        980,
        324,
        274
      ],
      [
        642,
        980,
        318,
        274
      ],
      [
        960,
        980,
        294,
        274
      ]
    ],
    "pivots": [
      [
        181,
        324
      ],
      [
        179,
        324
      ],
      [
        178,
        326
      ],
      [
        176,
        324
      ],
      [
        203,
        287
      ],
      [
        190,
        287
      ],
      [
        160,
        288
      ],
      [
        185,
        288
      ],
      [
        181,
        271
      ],
      [
        177,
        273
      ],
      [
        157,
        271
      ],
      [
        185,
        271
      ],
      [
        182,
        238
      ],
      [
        161,
        235
      ],
      [
        156,
        248
      ],
      [
        176,
        241
      ]
    ],
    "base_height": 240,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_heroes/rune_witch_draft02.png",
      "sha256": "cac095dc9c3d3fc4aeec1075012d6ebcefb77b52f8cccf57b77f0cce45ca6b52"
    },
    "preview_bounds": [
      36,
      74,
      244,
      259
    ]
  },
  "bard": {
    "sheet": "assets/characters/heroes/frostfall_refined/bard.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        320,
        345
      ],
      [
        320,
        0,
        320,
        345
      ],
      [
        640,
        0,
        320,
        345
      ],
      [
        960,
        0,
        294,
        345
      ],
      [
        0,
        345,
        320,
        295
      ],
      [
        320,
        345,
        320,
        295
      ],
      [
        640,
        345,
        320,
        295
      ],
      [
        960,
        345,
        294,
        295
      ],
      [
        0,
        640,
        320,
        290
      ],
      [
        320,
        640,
        320,
        290
      ],
      [
        640,
        640,
        320,
        290
      ],
      [
        960,
        640,
        294,
        290
      ],
      [
        0,
        930,
        320,
        324
      ],
      [
        320,
        930,
        320,
        324
      ],
      [
        640,
        930,
        320,
        324
      ],
      [
        960,
        930,
        294,
        324
      ]
    ],
    "pivots": [
      [
        194,
        306
      ],
      [
        188,
        306
      ],
      [
        184,
        306
      ],
      [
        176,
        307
      ],
      [
        210,
        267
      ],
      [
        203,
        267
      ],
      [
        162,
        267
      ],
      [
        160,
        267
      ],
      [
        199,
        271
      ],
      [
        186,
        271
      ],
      [
        171,
        271
      ],
      [
        165,
        271
      ],
      [
        200,
        268
      ],
      [
        170,
        264
      ],
      [
        166,
        267
      ],
      [
        164,
        269
      ]
    ],
    "base_height": 228,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_heroes/bard_draft02.png",
      "sha256": "f0fd4c6eaa3a0cfafd93dde2803c7322a5344b2494b1d8ce09210ca8a9f8f269"
    },
    "preview_bounds": [
      54,
      71,
      230,
      244
    ]
  },
  "trapper": {
    "sheet": "assets/characters/heroes/frostfall_refined/trapper.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        315,
        330
      ],
      [
        315,
        0,
        315,
        330
      ],
      [
        630,
        0,
        315,
        330
      ],
      [
        945,
        0,
        309,
        330
      ],
      [
        0,
        330,
        315,
        300
      ],
      [
        315,
        330,
        315,
        300
      ],
      [
        630,
        330,
        315,
        300
      ],
      [
        945,
        330,
        309,
        300
      ],
      [
        0,
        630,
        315,
        315
      ],
      [
        315,
        630,
        315,
        315
      ],
      [
        630,
        630,
        315,
        315
      ],
      [
        945,
        630,
        309,
        315
      ],
      [
        0,
        945,
        315,
        309
      ],
      [
        315,
        945,
        315,
        309
      ],
      [
        630,
        945,
        315,
        309
      ],
      [
        945,
        945,
        309,
        309
      ]
    ],
    "pivots": [
      [
        174,
        298
      ],
      [
        173,
        298
      ],
      [
        166,
        298
      ],
      [
        170,
        298
      ],
      [
        172,
        269
      ],
      [
        161,
        268
      ],
      [
        170,
        269
      ],
      [
        168,
        269
      ],
      [
        167,
        275
      ],
      [
        165,
        275
      ],
      [
        154,
        275
      ],
      [
        189,
        275
      ],
      [
        181,
        243
      ],
      [
        159,
        243
      ],
      [
        159,
        243
      ],
      [
        175,
        239
      ]
    ],
    "base_height": 192,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_heroes/trapper_draft02.png",
      "sha256": "03f808fe4e45698e107363d223b2ba064342c3e08e8ab88b06d726a11cd475b6"
    },
    "preview_bounds": [
      53,
      99,
      214,
      208
    ]
  },
  "snow_yeti": {
    "sheet": "assets/characters/enemies/frostfall_refined/snow_yeti.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        314,
        311
      ],
      [
        314,
        0,
        308,
        311
      ],
      [
        622,
        0,
        316,
        311
      ],
      [
        938,
        0,
        316,
        311
      ],
      [
        0,
        311,
        305,
        293
      ],
      [
        305,
        311,
        322,
        293
      ],
      [
        627,
        311,
        278,
        293
      ],
      [
        905,
        311,
        349,
        293
      ],
      [
        0,
        604,
        311,
        309
      ],
      [
        311,
        604,
        298,
        309
      ],
      [
        609,
        604,
        329,
        309
      ],
      [
        938,
        604,
        316,
        309
      ],
      [
        0,
        913,
        349,
        341
      ],
      [
        349,
        913,
        299,
        341
      ],
      [
        648,
        913,
        304,
        341
      ],
      [
        952,
        913,
        302,
        341
      ]
    ],
    "pivots": [
      [
        193,
        284
      ],
      [
        181,
        285
      ],
      [
        171,
        286
      ],
      [
        162,
        284
      ],
      [
        181,
        269
      ],
      [
        192,
        266
      ],
      [
        161,
        270
      ],
      [
        231,
        267
      ],
      [
        194,
        263
      ],
      [
        196,
        263
      ],
      [
        225,
        267
      ],
      [
        163,
        267
      ],
      [
        171,
        258
      ],
      [
        132,
        242
      ],
      [
        140,
        247
      ],
      [
        155,
        252
      ]
    ],
    "base_height": 175,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/snow_yeti.png",
      "sha256": "3558496c3c05e5e9ef2b61f65510f7bac8a28b0b45f47980eb16d0e0b5e729a5"
    }
  },
  "ice_wraith": {
    "sheet": "assets/characters/enemies/frostfall_refined/ice_wraith.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        309,
        307
      ],
      [
        309,
        0,
        339,
        307
      ],
      [
        648,
        0,
        320,
        307
      ],
      [
        968,
        0,
        286,
        307
      ],
      [
        0,
        307,
        299,
        333
      ],
      [
        299,
        307,
        318,
        333
      ],
      [
        617,
        307,
        321,
        333
      ],
      [
        938,
        307,
        316,
        333
      ],
      [
        0,
        640,
        301,
        323
      ],
      [
        301,
        640,
        337,
        323
      ],
      [
        638,
        640,
        296,
        323
      ],
      [
        934,
        640,
        320,
        323
      ],
      [
        0,
        963,
        325,
        291
      ],
      [
        325,
        963,
        309,
        291
      ],
      [
        634,
        963,
        304,
        291
      ],
      [
        938,
        963,
        316,
        291
      ]
    ],
    "pivots": [
      [
        170,
        283
      ],
      [
        172,
        283
      ],
      [
        139,
        284
      ],
      [
        133,
        284
      ],
      [
        170,
        281
      ],
      [
        189,
        281
      ],
      [
        171,
        285
      ],
      [
        181,
        285
      ],
      [
        174,
        248
      ],
      [
        188,
        248
      ],
      [
        173,
        254
      ],
      [
        177,
        258
      ],
      [
        183,
        232
      ],
      [
        156,
        224
      ],
      [
        164,
        234
      ],
      [
        167,
        232
      ]
    ],
    "base_height": 175,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/ice_wraith.png",
      "sha256": "f8b42cacbea3263d18f3a87d38a6e82607d57f47586f477bb8be5b79277d4d55"
    }
  },
  "frost_drake": {
    "sheet": "assets/characters/enemies/frostfall_refined/frost_drake.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        315,
        301
      ],
      [
        315,
        0,
        312,
        301
      ],
      [
        627,
        0,
        313,
        301
      ],
      [
        940,
        0,
        314,
        301
      ],
      [
        0,
        301,
        301,
        361
      ],
      [
        301,
        301,
        333,
        361
      ],
      [
        634,
        301,
        305,
        361
      ],
      [
        939,
        301,
        315,
        361
      ],
      [
        0,
        662,
        307,
        282
      ],
      [
        307,
        662,
        309,
        282
      ],
      [
        616,
        662,
        352,
        282
      ],
      [
        968,
        662,
        286,
        282
      ],
      [
        0,
        944,
        314,
        310
      ],
      [
        314,
        944,
        314,
        310
      ],
      [
        628,
        944,
        310,
        310
      ],
      [
        938,
        944,
        316,
        310
      ]
    ],
    "pivots": [
      [
        145,
        280
      ],
      [
        143,
        280
      ],
      [
        152,
        280
      ],
      [
        144,
        280
      ],
      [
        146,
        291
      ],
      [
        162,
        290
      ],
      [
        134,
        291
      ],
      [
        171,
        291
      ],
      [
        145,
        226
      ],
      [
        156,
        226
      ],
      [
        172,
        228
      ],
      [
        136,
        226
      ],
      [
        156,
        239
      ],
      [
        154,
        238
      ],
      [
        163,
        238
      ],
      [
        164,
        238
      ]
    ],
    "base_height": 171,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/frost_drake.png",
      "sha256": "b7a811879cc13d7c9f64253b770f47996938edb70affe3e6b88688ba6bbbb4fa"
    }
  },
  "snow_wolf": {
    "sheet": "assets/characters/enemies/frostfall_refined/snow_wolf.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        303,
        349
      ],
      [
        303,
        0,
        335,
        349
      ],
      [
        638,
        0,
        302,
        349
      ],
      [
        940,
        0,
        314,
        349
      ],
      [
        0,
        349,
        313,
        281
      ],
      [
        313,
        349,
        335,
        281
      ],
      [
        648,
        349,
        292,
        281
      ],
      [
        940,
        349,
        314,
        281
      ],
      [
        0,
        630,
        327,
        268
      ],
      [
        327,
        630,
        294,
        268
      ],
      [
        621,
        630,
        332,
        268
      ],
      [
        953,
        630,
        301,
        268
      ],
      [
        0,
        898,
        327,
        356
      ],
      [
        327,
        898,
        301,
        356
      ],
      [
        628,
        898,
        312,
        356
      ],
      [
        940,
        898,
        314,
        356
      ]
    ],
    "pivots": [
      [
        148,
        300
      ],
      [
        158,
        300
      ],
      [
        135,
        300
      ],
      [
        149,
        299
      ],
      [
        150,
        257
      ],
      [
        149,
        258
      ],
      [
        132,
        257
      ],
      [
        186,
        257
      ],
      [
        149,
        251
      ],
      [
        151,
        248
      ],
      [
        185,
        247
      ],
      [
        158,
        247
      ],
      [
        158,
        258
      ],
      [
        151,
        260
      ],
      [
        149,
        258
      ],
      [
        167,
        259
      ]
    ],
    "base_height": 154,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/snow_wolf.png",
      "sha256": "ef51aefbb0c49be0ff3ebb8fc6867ca63f576ac279a78d65085901094e3b1011"
    }
  },
  "ice_slime": {
    "sheet": "assets/characters/enemies/frostfall_refined/ice_slime.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        344,
        309
      ],
      [
        344,
        0,
        288,
        309
      ],
      [
        632,
        0,
        297,
        309
      ],
      [
        929,
        0,
        325,
        309
      ],
      [
        0,
        309,
        360,
        369
      ],
      [
        360,
        309,
        255,
        369
      ],
      [
        615,
        309,
        323,
        369
      ],
      [
        938,
        309,
        316,
        369
      ],
      [
        0,
        678,
        334,
        254
      ],
      [
        334,
        678,
        264,
        254
      ],
      [
        598,
        678,
        354,
        254
      ],
      [
        952,
        678,
        302,
        254
      ],
      [
        0,
        932,
        312,
        322
      ],
      [
        312,
        932,
        303,
        322
      ],
      [
        615,
        932,
        306,
        322
      ],
      [
        921,
        932,
        333,
        322
      ]
    ],
    "pivots": [
      [
        166,
        291
      ],
      [
        132,
        291
      ],
      [
        153,
        292
      ],
      [
        175,
        293
      ],
      [
        164,
        290
      ],
      [
        131,
        290
      ],
      [
        178,
        291
      ],
      [
        186,
        291
      ],
      [
        165,
        225
      ],
      [
        156,
        224
      ],
      [
        230,
        229
      ],
      [
        156,
        231
      ],
      [
        171,
        256
      ],
      [
        166,
        257
      ],
      [
        182,
        257
      ],
      [
        186,
        259
      ]
    ],
    "base_height": 165,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/ice_slime.png",
      "sha256": "faaba694b57848e5222bba58af3d6f4c39d575f57399d815e3d2f6beb3d6cd03"
    }
  },
  "frost_king": {
    "sheet": "assets/characters/enemies/frostfall_refined/frost_king.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        0,
        314,
        314
      ],
      [
        314,
        0,
        311,
        314
      ],
      [
        625,
        0,
        325,
        314
      ],
      [
        950,
        0,
        304,
        314
      ],
      [
        0,
        314,
        314,
        313
      ],
      [
        314,
        314,
        297,
        313
      ],
      [
        611,
        314,
        329,
        313
      ],
      [
        940,
        314,
        314,
        313
      ],
      [
        0,
        627,
        319,
        303
      ],
      [
        319,
        627,
        308,
        303
      ],
      [
        627,
        627,
        313,
        303
      ],
      [
        940,
        627,
        314,
        303
      ],
      [
        0,
        930,
        314,
        324
      ],
      [
        314,
        930,
        313,
        324
      ],
      [
        627,
        930,
        313,
        324
      ],
      [
        940,
        930,
        314,
        324
      ]
    ],
    "pivots": [
      [
        177,
        287
      ],
      [
        169,
        288
      ],
      [
        165,
        288
      ],
      [
        127,
        286
      ],
      [
        175,
        273
      ],
      [
        180,
        277
      ],
      [
        178,
        278
      ],
      [
        168,
        277
      ],
      [
        178,
        251
      ],
      [
        171,
        250
      ],
      [
        208,
        257
      ],
      [
        167,
        253
      ],
      [
        180,
        243
      ],
      [
        172,
        243
      ],
      [
        168,
        237
      ],
      [
        158,
        237
      ]
    ],
    "base_height": 174,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3,
        4,
        5
      ],
      "attack_windup": 6,
      "attack_impact": 7,
      "recovery": 8,
      "cast_windup": 9,
      "cast_impact": 10,
      "hurt": 11,
      "falling": 12,
      "down": 13,
      "victory": 14,
      "special_windup": 15,
      "special_impact": 10
    },
    "source": {
      "release": "v27-refinement",
      "path": "art_source/frostfall/refined_enemies/frost_king.png",
      "sha256": "b1249eb403e8d9d90517877a91dd5b4713fa7322c8a181098b09b381a4910a19"
    }
  }
}
