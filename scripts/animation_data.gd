extends RefCounted
## Generated from assets/catalog.json by tools/build_assets.py. Do not edit.
const SHEETS = {
    "assets/characters/bosses/bone_king.png": preload("res://assets/characters/bosses/bone_king.png"),
    "assets/characters/bosses/crystal_regent.png": preload("res://assets/characters/bosses/crystal_regent.png"),
    "assets/characters/bosses/drowned_oracle.png": preload("res://assets/characters/bosses/drowned_oracle.png"),
    "assets/characters/bosses/echo_queen.png": preload("res://assets/characters/bosses/echo_queen.png"),
    "assets/characters/bosses/infernal_tyrant.png": preload("res://assets/characters/bosses/infernal_tyrant.png"),
    "assets/characters/bosses/lantern_warden.png": preload("res://assets/characters/bosses/lantern_warden.png"),
    "assets/characters/bosses/shardbreaker.png": preload("res://assets/characters/bosses/shardbreaker.png"),
    "assets/characters/bosses/spore_matriarch.png": preload("res://assets/characters/bosses/spore_matriarch.png"),
    "assets/characters/enemies/bat.png": preload("res://assets/characters/enemies/bat.png"),
    "assets/characters/enemies/fire_drake.png": preload("res://assets/characters/enemies/fire_drake.png"),
    "assets/characters/enemies/flame_imp.png": preload("res://assets/characters/enemies/flame_imp.png"),
    "assets/characters/enemies/golem.png": preload("res://assets/characters/enemies/golem.png"),
    "assets/characters/enemies/hellhound.png": preload("res://assets/characters/enemies/hellhound.png"),
    "assets/characters/enemies/lava_slime.png": preload("res://assets/characters/enemies/lava_slime.png"),
    "assets/characters/enemies/mushroom.png": preload("res://assets/characters/enemies/mushroom.png"),
    "assets/characters/enemies/windridge_a.png": preload("res://assets/characters/enemies/windridge_a.png"),
    "assets/characters/enemies/windridge_b.png": preload("res://assets/characters/enemies/windridge_b.png"),
    "assets/characters/enemies/wraith.png": preload("res://assets/characters/enemies/wraith.png"),
    "assets/characters/heroes/beast_tamer.png": preload("res://assets/characters/heroes/beast_tamer.png"),
    "assets/characters/heroes/core_heroes.png": preload("res://assets/characters/heroes/core_heroes.png"),
    "assets/characters/heroes/druid.png": preload("res://assets/characters/heroes/druid.png"),
    "assets/characters/heroes/frost_mage.png": preload("res://assets/characters/heroes/frost_mage.png"),
    "assets/characters/heroes/gunner.png": preload("res://assets/characters/heroes/gunner.png"),
    "assets/characters/heroes/paladin.png": preload("res://assets/characters/heroes/paladin.png"),
    "assets/characters/heroes/priest.png": preload("res://assets/characters/heroes/priest.png"),
    "assets/characters/heroes/rogue.png": preload("res://assets/characters/heroes/rogue.png"),
    "assets/characters/heroes/samurai.png": preload("res://assets/characters/heroes/samurai.png")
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
  "samurai": {
    "sheet": "assets/characters/heroes/samurai.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        9,
        314,
        305
      ],
      [
        314,
        24,
        313,
        290
      ],
      [
        640,
        25,
        300,
        289
      ],
      [
        940,
        11,
        294,
        303
      ],
      [
        15,
        314,
        297,
        313
      ],
      [
        314,
        314,
        313,
        301
      ],
      [
        627,
        314,
        313,
        313
      ],
      [
        940,
        314,
        300,
        313
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        632,
        313,
        308
      ],
      [
        627,
        628,
        313,
        312
      ],
      [
        940,
        642,
        313,
        298
      ],
      [
        13,
        940,
        301,
        286
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        314,
        314
      ]
    ],
    "pivots": [
      [
        157.0,
        304
      ],
      [
        156.5,
        289
      ],
      [
        143.5,
        288
      ],
      [
        157.0,
        302
      ],
      [
        142.0,
        312
      ],
      [
        156.5,
        300
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        312
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        307
      ],
      [
        156.5,
        311
      ],
      [
        157.0,
        297
      ],
      [
        144.0,
        285
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        313
      ]
    ],
    "base_height": 305,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14,
      "guard": 15
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/samurai.png",
      "generator": "OpenAI image generation",
      "sha256": "2aef4fc6a4fe4d92858412b8855863a4ba80b51e5627535da5ad089fbb8d4567"
    },
    "portrait": [
      94,
      28,
      135,
      216
    ]
  },
  "frost_mage": {
    "sheet": "assets/characters/heroes/frost_mage.png",
    "layout": "actions16",
    "frames": [
      [
        25,
        19,
        279,
        295
      ],
      [
        314,
        31,
        313,
        283
      ],
      [
        628,
        17,
        312,
        297
      ],
      [
        940,
        17,
        284,
        297
      ],
      [
        13,
        314,
        301,
        313
      ],
      [
        314,
        314,
        313,
        313
      ],
      [
        627,
        314,
        313,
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
        314,
        313
      ],
      [
        314,
        627,
        313,
        313
      ],
      [
        628,
        627,
        312,
        313
      ],
      [
        940,
        627,
        314,
        313
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        314,
        314
      ]
    ],
    "pivots": [
      [
        132.0,
        294
      ],
      [
        156.5,
        282
      ],
      [
        155.5,
        296
      ],
      [
        157.0,
        296
      ],
      [
        144.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        312
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        155.5,
        312
      ],
      [
        157.0,
        312
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        313
      ]
    ],
    "base_height": 295,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14,
      "guard": 15
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/frost_mage.png",
      "generator": "OpenAI image generation",
      "sha256": "b8c673d1c36f5df49effc43d1d544e2ff26a390ea4560a739d4d380dfbf5a8c5"
    },
    "portrait": [
      94,
      28,
      135,
      216
    ]
  },
  "priest": {
    "sheet": "assets/characters/heroes/priest.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        15,
        312,
        295
      ],
      [
        318,
        15,
        309,
        299
      ],
      [
        627,
        16,
        306,
        298
      ],
      [
        941,
        15,
        293,
        299
      ],
      [
        0,
        328,
        314,
        299
      ],
      [
        314,
        314,
        313,
        313
      ],
      [
        627,
        314,
        313,
        313
      ],
      [
        940,
        314,
        311,
        313
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        627,
        313,
        313
      ],
      [
        627,
        627,
        313,
        313
      ],
      [
        940,
        642,
        314,
        298
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        314,
        314
      ]
    ],
    "pivots": [
      [
        157.0,
        294
      ],
      [
        152.5,
        298
      ],
      [
        156.5,
        297
      ],
      [
        156.0,
        298
      ],
      [
        157.0,
        298
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        312
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        297
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        313
      ]
    ],
    "base_height": 295,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14,
      "guard": 15
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/priest.png",
      "generator": "OpenAI image generation",
      "sha256": "2de0b8dadf91184d0ce4074f233a5fb24592d1a7817038f6de66377fe97a9b77"
    },
    "portrait": [
      94,
      28,
      135,
      216
    ]
  },
  "beast_tamer": {
    "sheet": "assets/characters/heroes/beast_tamer.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        15,
        314,
        299
      ],
      [
        314,
        19,
        313,
        295
      ],
      [
        628,
        21,
        305,
        293
      ],
      [
        941,
        0,
        277,
        313
      ],
      [
        0,
        314,
        314,
        313
      ],
      [
        314,
        328,
        313,
        297
      ],
      [
        627,
        314,
        313,
        310
      ],
      [
        940,
        315,
        304,
        302
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        636,
        313,
        304
      ],
      [
        627,
        630,
        313,
        310
      ],
      [
        940,
        636,
        308,
        304
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        302,
        314
      ]
    ],
    "pivots": [
      [
        157.0,
        298
      ],
      [
        156.5,
        294
      ],
      [
        155.5,
        292
      ],
      [
        156.0,
        312
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        296
      ],
      [
        156.5,
        309
      ],
      [
        157.0,
        301
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        303
      ],
      [
        156.5,
        309
      ],
      [
        157.0,
        303
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        313
      ]
    ],
    "base_height": 299,
    "category": "heroes",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14,
      "guard": 15,
      "evade": 13
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/beast_tamer.png",
      "generator": "OpenAI image generation",
      "sha256": "8e3d2d10fee1d315f26d41597ba027ad60d65c9c1a8cc1c1271a652237659e69"
    },
    "portrait": [
      94,
      28,
      135,
      216
    ]
  },
  "flame_imp": {
    "sheet": "assets/characters/enemies/flame_imp.png",
    "layout": "actions16",
    "frames": [
      [
        31,
        11,
        279,
        303
      ],
      [
        316,
        11,
        311,
        303
      ],
      [
        627,
        9,
        307,
        305
      ],
      [
        949,
        17,
        304,
        297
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
        313,
        311
      ],
      [
        627,
        314,
        313,
        297
      ],
      [
        940,
        314,
        303,
        313
      ],
      [
        0,
        630,
        314,
        310
      ],
      [
        314,
        630,
        313,
        310
      ],
      [
        627,
        627,
        313,
        313
      ],
      [
        940,
        628,
        313,
        305
      ],
      [
        21,
        940,
        293,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        943,
        314,
        311
      ]
    ],
    "pivots": [
      [
        126.0,
        302
      ],
      [
        154.5,
        302
      ],
      [
        156.5,
        304
      ],
      [
        148.0,
        296
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        310
      ],
      [
        156.5,
        296
      ],
      [
        157.0,
        312
      ],
      [
        157.0,
        309
      ],
      [
        156.5,
        309
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        304
      ],
      [
        136.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        310
      ]
    ],
    "base_height": 303,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/flame_imp.png",
      "generator": "OpenAI image generation",
      "sha256": "3defa93b151075ebfd47948e39941c11535364802bdf976a9d7b5af2900bd6d5"
    }
  },
  "lava_slime": {
    "sheet": "assets/characters/enemies/lava_slime.png",
    "layout": "actions16",
    "frames": [
      [
        23,
        21,
        291,
        283
      ],
      [
        314,
        36,
        313,
        278
      ],
      [
        627,
        25,
        307,
        279
      ],
      [
        945,
        25,
        293,
        283
      ],
      [
        0,
        355,
        314,
        256
      ],
      [
        314,
        314,
        313,
        297
      ],
      [
        627,
        330,
        293,
        291
      ],
      [
        964,
        334,
        271,
        277
      ],
      [
        0,
        636,
        314,
        304
      ],
      [
        314,
        656,
        313,
        284
      ],
      [
        627,
        638,
        313,
        284
      ],
      [
        940,
        658,
        299,
        267
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        943,
        313,
        311
      ],
      [
        940,
        964,
        294,
        290
      ]
    ],
    "pivots": [
      [
        134.0,
        282
      ],
      [
        156.5,
        277
      ],
      [
        156.5,
        278
      ],
      [
        152.0,
        282
      ],
      [
        157.0,
        255
      ],
      [
        156.5,
        296
      ],
      [
        156.5,
        290
      ],
      [
        133.0,
        276
      ],
      [
        157.0,
        303
      ],
      [
        156.5,
        283
      ],
      [
        156.5,
        283
      ],
      [
        157.0,
        266
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        310
      ],
      [
        157.0,
        289
      ]
    ],
    "base_height": 283,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/lava_slime.png",
      "generator": "OpenAI image generation",
      "sha256": "e447a1e1be75a778d89f49dadac92b4203545b44ae6d76f036b9fc2959777c79"
    }
  },
  "fire_drake": {
    "sheet": "assets/characters/enemies/fire_drake.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        33,
        314,
        281
      ],
      [
        314,
        23,
        313,
        291
      ],
      [
        627,
        29,
        313,
        285
      ],
      [
        940,
        31,
        302,
        279
      ],
      [
        0,
        322,
        314,
        305
      ],
      [
        314,
        314,
        313,
        313
      ],
      [
        627,
        314,
        313,
        313
      ],
      [
        940,
        322,
        300,
        305
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        627,
        313,
        313
      ],
      [
        627,
        628,
        313,
        312
      ],
      [
        940,
        628,
        314,
        312
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        308,
        298
      ]
    ],
    "pivots": [
      [
        157.0,
        280
      ],
      [
        156.5,
        290
      ],
      [
        156.5,
        284
      ],
      [
        157.0,
        278
      ],
      [
        157.0,
        304
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        304
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        311
      ],
      [
        157.0,
        311
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        297
      ]
    ],
    "base_height": 281,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/fire_drake.png",
      "generator": "OpenAI image generation",
      "sha256": "f94b0d5c62a6a4f0eda2fc30e89a59c87537824bc60c29ad380a4fa9fabb2c5e"
    }
  },
  "hellhound": {
    "sheet": "assets/characters/enemies/hellhound.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        9,
        314,
        305
      ],
      [
        314,
        9,
        313,
        305
      ],
      [
        627,
        27,
        313,
        287
      ],
      [
        940,
        17,
        314,
        293
      ],
      [
        11,
        314,
        303,
        313
      ],
      [
        314,
        314,
        313,
        313
      ],
      [
        627,
        314,
        313,
        313
      ],
      [
        940,
        322,
        314,
        305
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        627,
        313,
        313
      ],
      [
        627,
        633,
        313,
        307
      ],
      [
        940,
        634,
        314,
        299
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        949,
        314,
        305
      ]
    ],
    "pivots": [
      [
        157.0,
        304
      ],
      [
        156.5,
        304
      ],
      [
        156.5,
        286
      ],
      [
        157.0,
        292
      ],
      [
        146.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        304
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        306
      ],
      [
        157.0,
        298
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        304
      ]
    ],
    "base_height": 305,
    "category": "enemies",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/hellhound.png",
      "generator": "OpenAI image generation",
      "sha256": "bc7fb4fad1a4461b88611018da4ea1071e6398882b69a0337f8cafd3dc6c05ba"
    }
  },
  "infernal_tyrant": {
    "sheet": "assets/characters/bosses/infernal_tyrant.png",
    "layout": "actions16",
    "frames": [
      [
        0,
        10,
        310,
        304
      ],
      [
        320,
        0,
        307,
        298
      ],
      [
        627,
        4,
        313,
        310
      ],
      [
        941,
        15,
        313,
        299
      ],
      [
        0,
        314,
        314,
        313
      ],
      [
        314,
        316,
        313,
        311
      ],
      [
        627,
        318,
        313,
        309
      ],
      [
        940,
        314,
        314,
        306
      ],
      [
        0,
        627,
        314,
        313
      ],
      [
        314,
        627,
        313,
        313
      ],
      [
        627,
        627,
        313,
        313
      ],
      [
        940,
        628,
        314,
        312
      ],
      [
        0,
        940,
        314,
        314
      ],
      [
        314,
        940,
        313,
        314
      ],
      [
        627,
        940,
        313,
        314
      ],
      [
        940,
        940,
        314,
        283
      ]
    ],
    "pivots": [
      [
        157.0,
        303
      ],
      [
        150.5,
        297
      ],
      [
        156.5,
        309
      ],
      [
        156.0,
        298
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        310
      ],
      [
        156.5,
        308
      ],
      [
        157.0,
        305
      ],
      [
        157.0,
        312
      ],
      [
        156.5,
        312
      ],
      [
        156.5,
        312
      ],
      [
        157.0,
        311
      ],
      [
        157.0,
        313
      ],
      [
        156.5,
        313
      ],
      [
        156.5,
        313
      ],
      [
        157.0,
        282
      ]
    ],
    "base_height": 304,
    "category": "bosses",
    "poses": {
      "idle": [
        0,
        1
      ],
      "walk": [
        2,
        3
      ],
      "attack_windup": 4,
      "attack_impact": 5,
      "recovery": 6,
      "cast_windup": 7,
      "cast_impact": 8,
      "hurt": 9,
      "falling": 10,
      "down": 11,
      "victory": 12,
      "special_windup": 13,
      "special_impact": 14
    },
    "source": {
      "release": "25.0.0",
      "path": "art_source/inferno/infernal_tyrant.png",
      "generator": "OpenAI image generation",
      "sha256": "a938d999792a8457d89720dea3a86daa16f978ff1c838ce3ea1ae265e2bcdba2"
    }
  }
}
