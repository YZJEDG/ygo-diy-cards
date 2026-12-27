# 「灵征龙（Lingzhenglong / Pendulum Dragon Rulers）」DIY 完整设计文档

> **设计定位**：融合「灵摆魔术师」的三维调度/双读阵 Beat 交互与「征龙」的六属性除外资源链，采用 12～13 期现代游戏王机制（单卡起动、本家灵摆手坑、二速灵摆换位、蛇眼式贴后场、效果改写康、双方回合加速召唤/接触融合），**既可爆展做四召唤立体终场，也可吃 G 妥协打强交互 Beat**。
> **总卡数**：18 张（主卡组 14 张：6 小龙 + 6 大龙 + 2 读阵；额外卡组 4 张：连接 + 超量灵摆 + 同调灵摆 + 融合灵摆）

---

## 0. 给 AGY 的制作元数据与全局规范

| 项目 | 建议规范 |
| :--- | :--- |
| 系列字段名（中 / 英） | `灵征龙` / `Pendulum Dragon Ruler` |
| 建议自定义字段码（`setcode`） | `0x9801`（若目标 `cards.cdb` 冲突，可整体平移至未占用码段） |
| 建议卡密段（`id`） | `98000101` ~ `98000118`（全系列 18 张连续编号） |
| 统一刻度设计 | `1`（光、水、地、超量灵摆、融合灵摆）与 `8`（暗、炎、风、同调灵摆），完美覆盖 2～7 星 |
| 统一轻度防外挂自肃 | 六只 7 星大龙的 ① 起跳效果均附带：`这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。`（兼容龙族额外与灵摆魔术师混轴，防泛用非龙非灵摆外挂白嫖） |
| 卡图统一画风基调 | Yu-Gi-Oh! OCG official anime card illustration style, intricate crystalline pendulum energy rings, elemental dragon aura, dramatic dynamic angle, high-contrast lighting, epic fantasy, 1:1 square artwork, no text, no card border |

### 索引总览表

| 卡密 | 卡名 | 分类 | 属性 | 星/阶/L | 刻度 | ATK / DEF | 核心职能 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `98000101` | 光灵幼龙-微芒 | 灵摆・调整 | 光 | 3 | 1 | 1200 / 1000 | 本家效遮手坑（进额外表侧） |
| `98000102` | 暗灵幼龙-蚀影 | 灵摆 | 暗 | 3 | 8 | 1300 / 700 | 本家灰流丽手坑（进额外表侧） |
| `98000103` | 炎灵幼龙-燃星 | 灵摆・调整 | 炎 | 3 | 8 | 1100 / 600 | 单卡动：拉爆焰 / 检索读阵 / 补刻度 |
| `98000104` | 水灵幼龙-流沫 | 灵摆・调整 | 水 | 3 | 1 | 800 / 1200 | 单卡动：慧眼换刻度堆额外 / 自跳滤抽 |
| `98000105` | 风灵幼龙-闪羽 | 灵摆 | 风 | 3 | 8 | 1000 / 900 | 单卡动：P 效直跳检索 / 进场贴刻度 |
| `98000106` | 地灵幼龙-砂核 | 灵摆 | 地 | 3 | 1 | 600 / 1500 | 单卡动：拉岩脉 / 追加第 2 次 P 召 |
| `98000107` | 光灵征龙-辉耀 | 灵摆 | 光 | 7 | 1 | 2500 / 2500 | 怪效里侧除外康 / 换位 P 康 / 直贴魔法 |
| `98000108` | 暗灵征龙-晦冥 | 灵摆 | 暗 | 7 | 8 | 2700 / 2100 | 魔陷康+同名封锁 / 墓地 P 康 / 直盖陷阱 |
| `98000109` | 炎灵征龙-爆焰 | 灵摆 | 炎 | 7 | 8 | 2800 / 1800 | 趁炸空降 / 属性数不取对象炸场 / 穿透斩杀 |
| `98000110` | 水灵征龙-潮汐 | 灵摆 | 水 | 7 | 1 | 2600 / 2000 | 堆额外空降 / 蛇眼式贴后场 / 弹魔陷回卡组底 |
| `98000111` | 风灵征龙-岚流 | 灵摆 | 风 | 7 | 8 | 2400 / 2200 | P 效改手坑为抽 1 / 响应空降 / 二速双月书 |
| `98000112` | 地灵征龙-岩脉 | 灵摆 | 地 | 7 | 1 | 1600 / 3000 | 码丽丝式除外空降 / 双方回合加速同调・超量 |
| `98000113` | 灵征龙的万象星图 | 永续魔法 | 魔 | - | - | - | 护 P 区 / 破坏或除外检索 / 双属性抽 1 |
| `98000114` | 灵征龙的永劫轮回 | 永续陷阱 | 陷 | - | - | - | 二速互炸 + 不取对象送墓 / 洗回 3 怪抽 1 |
| `98000115` | 灵征龙-天枢织界者 | 连接 | 风 | Link-2 | ↙↘ | 1900 / - | 双调度 / 双方回合三维灵摆换位 / P 离场抽 1 |
| `98000116` | 极灵征龙-宙衡 | 超量・灵摆 | 暗 | Rank 7 | 1 | 2900 / 2500 | 二速吸场上・墓地卡作素材 / P 区跳场吸卡 |
| `98000117` | 圣灵征龙-苍穹律 | 同调・灵摆 | 光 | 10 | 8 | 3200 / 2600 | 改写对方效果为炸自家灵征龙 / 除外贴刻度 |
| `98000118` | 万象灵征龙-创世极 | 融合・灵摆 | 光 | 12 | 1 | 4000 / 3500 | 双方回合接触融合 / 2・4・6 属性阶梯终结 |

---

## 1. 主卡组 · 六小龙（手坑 + 单卡运转引擎）

### `98000101` 光灵幼龙-微芒
- **属性 / 等级 / 种族**：光属性 / 3 星 / 龙族・灵摆・调整・效果
- **攻 / 守 / 刻度**：ATK 1200 / DEF 1000 / 刻度 1
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段，或者对方把场上的怪兽的效果发动时才能发动。灵摆区域的这张卡破坏，选对方场上 1 只效果怪兽直到回合结束时效果无效（对方场上没有怪兽的场合跳过）。那之后，可以从卡组把 1 只「光灵征龙-辉耀」表侧加入额外卡组。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：对方把场上的怪兽的效果发动时，把手卡的这张卡表侧加入额外卡组才能发动。那个效果无效。自己场上或灵摆区域有「灵征龙」卡存在的场合，可以再把那只对方怪兽除外（或者把这张卡不送去额外卡组而是特殊召唤）。
  ②：这张卡被除外的场合才能发动。从卡组把 1 只「光灵幼龙-微芒」以外的光属性或 3 星「灵征龙」怪兽加入手卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a small radiant baby dragon made of pure white-gold light crystals and feathered wings, floating inside a glowing cyan pendulum magic ring, holding a tiny prism orb that emits blinding negate beams, ethereal starry sky background, dynamic pose, intricate anime fantasy art, no text`

---

### `98000102` 暗灵幼龙-蚀影
- **属性 / 等级 / 种族**：暗属性 / 3 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 1300 / DEF 700 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段，或者对方从卡组把卡加入手卡・从墓地把怪兽特殊召唤的场合才能发动。灵摆区域的这张卡破坏，选对方场上・墓地 1 张卡除外（没有的场合跳过）。那之后，可以从卡组把 1 只「暗灵征龙-晦冥」表侧加入额外卡组。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：对方把包含以下任意效果的魔法・陷阱・怪兽的效果发动时，把手卡的这张卡表侧加入额外卡组才能发动。那个效果无效。自己场上或灵摆区域有「灵征龙」卡存在的场合，可以再选对方场上 1 张卡破坏（或者把这张卡不送去额外卡组而是特殊召唤）。
  ● 从卡组把卡加入手卡　● 从卡组把怪兽特殊召唤　● 从墓地把怪兽特殊召唤
  ②：这张卡被除外的场合才能发动。从卡组把 1 只「暗灵幼龙-蚀影」以外的暗属性或 3 星「灵征龙」怪兽加入手卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a sleek mischievous baby shadow dragon wrapped in violet-black nebula flames and obsidian scales, glowing crimson eyes, shattering a phantom card silhouette with dark pendulum energy arcs, deep cosmic eclipse background, dramatic anime illustration, no text`

---

### `98000103` 炎灵幼龙-燃星
- **属性 / 等级 / 种族**：炎属性 / 3 星 / 龙族・灵摆・调整・效果
- **攻 / 守 / 刻度**：ATK 1100 / DEF 600 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段才能发动。灵摆区域的这张卡破坏，从卡组把 1 只「炎灵征龙-爆焰」特殊召唤（这个回合不能攻击），或者从卡组把 1 张「灵征龙」魔法・陷阱卡加入手卡。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：这张卡召唤・特殊召唤的场合才能发动。从卡组把 1 张「灵征龙」魔法・陷阱卡加入手卡。
  ②：这张卡被破坏的场合，或者被除外的场合才能发动。从卡组把 1 只「炎灵幼龙-燃星」以外的 3 星「灵征龙」灵摆怪兽在自己的灵摆区域放置。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a fiery crimson baby dragon with blazing magma crests and ruby-crystal wings, soaring out of an exploding pendulum ember seal, sparks and lava trails swirling around, volcanic night sky background, vivid high-contrast anime art, no text`

---

### `98000104` 水灵幼龙-流沫
- **属性 / 等级 / 种族**：水属性 / 3 星 / 龙族・灵摆・调整・效果
- **攻 / 守 / 刻度**：ATK 800 / DEF 1200 / 刻度 1
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段才能发动。灵摆区域的这张卡破坏，从卡组把 1 只「水灵幼龙-流沫」以外的「灵征龙」灵摆怪兽在自己的灵摆区域放置。那之后，从卡组把 1 只「灵征龙」怪兽表侧加入额外卡组（或送去墓地）。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：自己场上有「灵征龙」卡存在的场合才能发动。这张卡从手卡・额外卡组（表侧）特殊召唤。
  ②：这张卡作为同调・连接素材送去墓地或表侧加入额外卡组的场合，或者被除外的场合才能发动。自己抽 1 张卡，那之后选自己 1 张手卡表侧加入额外卡组（或送去墓地）。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, an agile sapphire-blue aquatic baby dragon with translucent fin wings and glowing pearl-like pendulum core on its chest, diving through luminous swirling ocean vortices and water ribbons, underwater cathedral light rays, detailed anime art, no text`

---

### `98000105` 风灵幼龙-闪羽
- **属性 / 等级 / 种族**：风属性 / 3 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 1000 / DEF 900 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段才能发动。灵摆区域的这张卡特殊召唤。那之后，从卡组把 1 只「风灵幼龙-闪羽」以外的「灵征龙」怪兽加入手卡。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：这张卡召唤・特殊召唤的场合才能发动。从卡组把 1 只「风灵幼龙-闪羽」以外的「灵征龙」灵摆怪兽在自己的灵摆区域放置（或加入手卡）。
  ②：这张卡在场上被破坏的场合，或者被除外的场合，以自己除外状态的 1 只「灵征龙」怪兽为对象才能发动。那只怪兽表侧加入额外卡组（或加入手卡）。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, an emerald-green wind baby dragon with razor-sharp feathered wings and swirling jade cyclone trails, darting at lightning speed through floating pendulum runes high above sunlit storm clouds, dynamic perspective, crisp anime art, no text`

---

### `98000106` 地灵幼龙-砂核
- **属性 / 等级 / 种族**：地属性 / 3 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 600 / DEF 1500 / 刻度 1
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段才能发动。灵摆区域的这张卡破坏，从卡组・墓地・除外状态把 1 只「地灵征龙-岩脉」特殊召唤（从卡组特殊召唤的场合，这个回合不能攻击），或者把墓地・除外状态・额外卡组（表侧）的 1 只「灵征龙」怪兽加入手卡。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：自己主要阶段才能发动。场上的这张卡破坏，从卡组把 1 只「地灵征龙-岩脉」特殊召唤。那之后，从卡组把 1 只「灵征龙」灵摆怪兽在自己的灵摆区域放置。
  ②：这张卡在场上被破坏的场合，或者被除外的场合才能发动。这个回合，自己在通常的灵摆召唤外加上只有 1 次，自己主要阶段可以把「灵征龙」怪兽灵摆召唤。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a sturdy amber-brown earth baby dragon armored in floating obsidian rocks and glowing topaz crystal veins, hovering above a glowing geometric pendulum monolith in a canyon, golden dust particles, intricate anime fantasy art, no text`

---

## 2. 主卡组 · 六大龙（现代机制终端：康・解场・斩杀・Beat）

### `98000107` 光灵征龙-辉耀
- **属性 / 等级 / 种族**：光属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2500 / DEF 2500 / 刻度 1
- **【灵摆效果】**
  这个卡名的 ② 的灵摆效果 1 回合只能使用 1 次。
  ①：自己场上的「灵征龙」怪兽不会成为对方的效果的对象。
  ②：自己・对方回合，对方把怪兽的效果发动时才能发动。灵摆区域的这张卡特殊召唤，把自己场上 1 只其他「灵征龙」怪兽在自己的灵摆区域放置，那个对方的怪兽效果无效。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：从自己的灵摆区域・墓地・额外卡组（表侧）把 1 张「灵征龙」卡除外才能发动。这张卡从手卡・墓地特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：对方把怪兽的效果发动时，把自己手卡・场上・额外卡组（表侧）1 张「灵征龙」卡除外才能发动。那个发动无效并里侧表示除外。
  ③：这张卡被除外的场合才能发动。从卡组把 1 张「灵征龙」魔法卡在自己场上表侧表示放置。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a majestic grand dragon of pure prismatic light, silver-white armored scales inlaid with cyan-gold pendulum gems, six radiant wing-blades unfurling a sacred barrier dome, celestial golden-blue horizon, epic boss monster framing, no text`

---

### `98000108` 暗灵征龙-晦冥
- **属性 / 等级 / 种族**：暗属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2700 / DEF 2100 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己・对方回合，对方把墓地・除外状态的卡的效果发动时才能发动。灵摆区域的这张卡除外，那个发动无效，并从自己额外卡组（表侧）把 1 只「灵征龙」灵摆怪兽在自己的灵摆区域放置。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：从自己的灵摆区域・墓地・额外卡组（表侧）把 1 张「灵征龙」卡除外才能发动。这张卡从手卡・墓地特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：对方把魔法・陷阱卡的效果发动时，把自己手卡・场上・额外卡组（表侧）1 张「灵征龙」卡除外才能发动。那个效果无效，把那张卡除外，这个回合对方不能把原本卡名与那张卡相同的卡的效果发动。
  ③：这张卡被除外的场合才能发动。从卡组把 1 张「灵征龙」陷阱卡在自己场上盖放（那张盖放的卡在盖放的回合也能发动）。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, an imposing abyssal dark dragon with jagged jet-black armor and glowing magenta-violet nebula wings, a dark eclipse pendulum halo behind its horns, crushing glowing spell runes in its aura, dramatic dark cosmic background, no text`

---

### `98000109` 炎灵征龙-爆焰
- **属性 / 等级 / 种族**：炎属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2800 / DEF 1800 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己・对方回合，场上的卡被破坏的场合才能发动。灵摆区域的这张卡特殊召唤，那之后可以选对方场上 1 张卡破坏。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：自己・对方回合，自己场上・灵摆区域的卡被破坏的场合，或者把场上 1 张「灵征龙」卡破坏才能发动。这张卡从手卡・墓地・额外卡组（表侧）特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：这张卡特殊召唤的场合，或者战斗阶段开始时才能发动。选对方场上最多有自己场上・灵摆区域的「灵征龙」卡的属性种类数的卡破坏，这个回合这张卡攻击力上升破坏数量×400，向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力数值的战斗伤害。
  ③：这张卡被除外的场合才能发动。这个回合，自己场上的龙族怪兽攻击宣言时对方不能把魔法・陷阱・怪兽的效果发动，且可以从卡组把 1 只炎属性・龙族怪兽加入手卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a ferocious inferno dragon ruler with molten obsidian plates and roaring solar-flare wings, glowing emerald-orange pendulum cores along its spine, lunging forward amidst a cataclysmic volcanic blast, intense dynamic lighting, no text`

---

### `98000110` 水灵征龙-潮汐
- **属性 / 等级 / 种族**：水属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2600 / DEF 2000 / 刻度 1
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己主要阶段才能发动。从卡组把 1 只「灵征龙」灵摆怪兽表侧加入额外卡组，那之后可以把灵摆区域的这张卡特殊召唤。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：从卡组把 1 只「水灵征龙-潮汐」以外的「灵征龙」怪兽表侧加入额外卡组才能发动。这张卡从手卡特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：自己・对方回合，以对方场上 1 只表侧表示怪兽（或自己・对方墓地 1 只怪兽）为对象才能发动。那只怪兽作为永续魔法卡在原本持有者的魔法与陷阱区域表侧表示放置。
  ③：这张卡被除外的场合才能发动。选对方场上 1 张表侧表示魔法・陷阱卡回到持有者卡组最下面。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a regal deep-sea leviathan dragon with crystalline azure scales and translucent tidal wave wings, summoning massive translucent water prisms that seal enemies into glowing crystal tablets, stormy abyssal ocean background, epic anime art, no text`

---

### `98000111` 风灵征龙-岚流
- **属性 / 等级 / 种族**：风属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2400 / DEF 2200 / 刻度 8
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己把「灵征龙」怪兽的效果发动时，对方把效果连锁发动的场合才能发动。灵摆区域的这张卡回到手卡，那个对方的效果变成「对方从卡组抽 1 张卡」。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：自己的灵摆区域有卡放置的场合，或者自己场上的卡回到手卡・额外卡组的场合才能发动。这张卡从手卡・额外卡组（表侧）特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：自己・对方回合，以对方场上最多 2 只表侧表示怪兽为对象才能发动。那些怪兽变成里侧守备表示，对方魔法与陷阱区域有卡存在的场合可以再选其中 1 张回到持有者手卡。
  ③：这张卡被除外的场合才能发动。把自己的灵摆区域 1 张卡回到手卡，从卡组把 1 只「灵征龙」灵摆怪兽在自己的灵摆区域放置。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a sleek aerodynamic tempest dragon with emerald-jade metallic armor and sweeping storm-blade wings, weaving dual glowing turquoise hurricane spirals and pendulum light ribbons high in a sunlit sky fortress, exhilarating motion blur, no text`

---

### `98000112` 地灵征龙-岩脉
- **属性 / 等级 / 种族**：地属性 / 7 星 / 龙族・灵摆・效果
- **攻 / 守 / 刻度**：ATK 1600 / DEF 3000 / 刻度 1
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己・对方回合，自己有龙族怪兽被除外的场合才能发动。灵摆区域的这张卡特殊召唤，那之后可以把自己除外状态的 1 只「灵征龙」怪兽特殊召唤。
- **【怪兽效果】**
  这个卡名的 ①②③ 的怪兽效果 1 回合各能使用 1 次。
  ①：自己・对方回合，自己有这张卡以外的龙族怪兽被除外的场合才能发动。这张卡从手卡・墓地・除外状态特殊召唤。这个效果发动后，直到回合结束时自己不是龙族怪兽・灵摆怪兽不能特殊召唤。
  ②：自己・对方主要阶段才能发动。用包含这张卡的自己场上的怪兽为素材，进行 1 次龙族同调怪兽的同调召唤或龙族超量怪兽的超量召唤。
  ③：这张卡被除外的场合才能发动。直到下个回合结束时，自己场上的「灵征龙」怪兽不会被战斗・效果破坏，且可以从墓地・除外状态把 1 张「灵征龙」卡加入手卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG card artwork style, a colossal fortress-like earth dragon with gilded basalt monolith armor and glowing amber-emerald crystal core, tectonic plates and ancient pendulum pillars rising around it, monumental low-angle shot, golden canyon twilight, no text`

---

## 3. 主卡组 · 核心双读阵（魔陷中枢）

### `98000113` 灵征龙的万象星图
- **种类**：永续魔法
- **【效果】**
  这个卡名的 ② 的效果 1 回合只能使用 1 次。
  ①：只要这张卡在魔法与陷阱区域存在，自己灵摆区域的「灵征龙」卡不会成为对方的效果的对象，1 回合各有 1 次不会被对方的效果破坏。
  ②：自己的怪兽区域・灵摆区域的「灵征龙」卡被破坏的场合，或者自己的龙族怪兽被除外的场合才能发动。从卡组把 1 只「灵征龙」灵摆怪兽加入手卡。那之后，自己场上有 2 种以上属性的「灵征龙」怪兽存在的场合，自己可以再抽 1 张卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG spell card artwork style, an intricate celestial astrolabe and six-colored elemental pendulum graph glowing in midair above a sacred starry altar, six elemental dragon crests (light, dark, fire, water, wind, earth) orbiting in harmony, luminous frost-blue and gold energy streams, no text`

---

### `98000114` 灵征龙的永劫轮回
- **种类**：永续陷阱
- **【效果】**
  这个卡名的 ①② 的效果 1 回合各能使用 1 次。
  ①：以自己场上 1 张「灵征龙」灵摆卡和对方场上 1 张卡为对象才能发动。那些卡破坏。这个效果没能把 2 张卡破坏的场合，可以再选场上 1 张卡送去墓地。
  ②：把墓地・除外状态的这张卡回到卡组最下面，以自己除外状态的 3 只「灵征龙」怪兽为对象才能发动。那些怪兽表侧加入额外卡组（或回到卡组），自己抽 1 张卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG trap card artwork style, a dramatic shattered spacetime clockwork mandala with crimson-violet pendulum lightning tearing open dimensional rifts, dragon silhouettes clashing across fractured time shards, intense high-contrast magical burst, no text`

---

## 4. 额外卡组 · 四召唤全齐灵摆大终端

### `98000115` 灵征龙-天枢织界者
- **属性 / Link / 种族**：风属性 / Link-2（箭头：↙ ↘）/ 龙族・连接・效果
- **攻**：ATK 1900
- **连接素材**：包含灵摆怪兽的龙族怪兽 2 只
- **【效果】**
  这个卡名的 ①②③ 的效果 1 回合各能使用 1 次。
  ①：这张卡连接召唤的场合才能发动。从卡组选 2 只属性不同的「灵征龙」灵摆怪兽，1 只表侧加入额外卡组，另 1 只在自己的灵摆区域放置。
  ②：自己・对方回合，以自己场上 1 只「灵征龙」怪兽和自己灵摆区域・额外卡组（表侧）・除外状态的 1 只属性不同的「灵征龙」灵摆怪兽为对象才能发动。场上作为对象的怪兽在自己的灵摆区域放置（灵摆区域已满的场合表侧加入额外卡组），另 1 只作为对象的怪兽在这张卡连接端特殊召唤。
  ③：自己灵摆区域的卡因效果离场的场合才能发动。自己抽 1 张卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG Link monster card artwork style, an ethereal cyber-celestial dragon-mage hybrid with sleek platinum-cyan draconic wings, manipulating two glowing dimensional portals and holographic pendulum circuit rings with its claws, starry nexus background, vibrant neon blue and emerald lighting, no text`

---

### `98000116` 极灵征龙-宙衡
- **属性 / 阶级 / 种族**：暗属性 / 7 阶 / 龙族・超量・灵摆・效果
- **攻 / 守 / 刻度**：ATK 2900 / DEF 2500 / 刻度 1
- **超量素材**：7 星怪兽 × 2（能把 7 星灵摆召唤的场合，额外卡组表侧的这张卡也能灵摆召唤）
- **【灵摆效果】**
  这个卡名的灵摆效果 1 回合只能使用 1 次。
  ①：自己・对方主要阶段才能发动。灵摆区域的这张卡特殊召唤，选对方场上 1 张表侧表示卡作为这张卡的超量素材。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：自己・对方回合，把这张卡 1 个超量素材除外（或表侧加入额外卡组），以对方场上・墓地 1 张卡为对象才能发动。那张卡作为这张卡的超量素材。
  ②：这张卡在怪兽区域被破坏的场合，或者没有超量素材的场合才能发动。这张卡在自己的灵摆区域放置，那之后从自己墓地・除外状态把 1 只「灵征龙」怪兽加入手卡。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG Xyz Pendulum monster artwork style, a sovereign black-and-gold armored cosmic dragon with swirling galactic gravity rings orbiting its body, pulling glowing dimensional energy spheres into its chest singularity, dark violet-gold starfield with emerald pendulum accents, epic grand scale, no text`

---

### `98000117` 圣灵征龙-苍穹律
- **属性 / 等级 / 种族**：光属性 / 10 星 / 龙族・同调・灵摆・效果
- **攻 / 守 / 刻度**：ATK 3200 / DEF 2600 / 刻度 8
- **同调素材**：调整 + 调整以外的龙族怪兽 1 只以上
- **【灵摆效果】**
  这个卡名的 ② 的灵摆效果 1 回合只能使用 1 次。
  ①：对方不能对应自己场上的「灵征龙」怪兽的效果的发动把效果发动。
  ②：自己主要阶段才能发动。灵摆区域的这张卡破坏，选对方场上 1 张表侧表示卡直到回合结束时效果无效，那之后把自己除外状态的 1 只「灵征龙」怪兽特殊召唤。
- **【怪兽效果】**
  这个卡名的 ①② 的怪兽效果 1 回合各能使用 1 次。
  ①：对方把魔法・陷阱・怪兽的效果发动时，把自己场上・灵摆区域・额外卡组（表侧）1 张「灵征龙」卡除外才能发动。那个发动的效果变成「选对方场上・灵摆区域 1 张『灵征龙』卡破坏」。
  ②：自己・对方回合，对方发动的效果处理结束的场合才能发动。从自己除外状态选 1 只「灵征龙」怪兽在自己的灵摆区域放置。这张卡在怪兽区域被破坏的场合，可以作为代替在自己的灵摆区域放置。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG Synchro Pendulum monster artwork style, a transcendent angelic white-and-cyan crystal dragon with razor-pure luminous feathered wings and a spinning golden halo of synchro rings, rewriting golden magical laws across a bright heavenly sky, radiant iridescent aura, ultra-detailed anime art, no text`

---

### `98000118` 万象灵征龙-创世极
- **属性 / 等级 / 种族**：光属性 / 12 星 / 龙族・融合・灵摆・效果
- **攻 / 守 / 刻度**：ATK 4000 / DEF 3500 / 刻度 1
- **融合素材**：属性不同的「灵征龙」怪兽 2 只以上（最多 6 只）
- **特殊召唤条件**：这张卡用融合召唤以及以下方法才能从额外卡组特殊召唤。
  ● 自己・对方主要阶段，把自己场上・灵摆区域・额外卡组（表侧）・除外状态的属性不同的「灵征龙」怪兽 2 只以上回到卡组最下面，可以从额外卡组特殊召唤（1 回合只能用这个方法特殊召唤 1 次）。
- **【灵摆效果】**
  这个卡名的 ② 的灵摆效果 1 回合只能使用 1 次。
  ①：自己的灵摆召唤不会被无效化。
  ②：自己主要阶段才能发动。从卡组・额外卡组（表侧）・除外状态把最多 2 只属性不同的「灵征龙」怪兽无视召唤条件特殊召唤（效果无效化），那之后灵摆区域的这张卡回到额外卡组。
- **【怪兽效果】**
  ①：这张卡特殊召唤的场合，根据为了这张卡特殊召唤而使用的「灵征龙」怪兽的属性种类数，可以适用以下效果（这个卡名的 ① 的效果 1 回合只能使用 1 次）：
  ● 2 种以上：对方场上全部表侧表示卡的效果直到回合结束时无效化。
  ● 4 种以上：选对方场上・墓地最多为那个属性种类数的卡里侧表示除外。
  ● 6 种：这张卡不受对方发动的效果影响，这个回合自己场上的龙族怪兽攻击力上升 1000 且可以向对方怪兽全部各作 1 次攻击。
  ②：怪兽区域的这张卡因对方从场上离开的场合才能发动。这张卡在自己的灵摆区域放置（灵摆区域已满的场合，先选自己灵摆区域 1 张卡破坏再放置）。
- **卡图描述（Art Prompt）**：
  `Yu-Gi-Oh OCG Fusion Pendulum ultimate boss dragon artwork style, an awe-inspiring godlike six-winged prismatic dragon uniting all six elemental energies (light, dark, fire, water, wind, earth) in crystalline iridescent armor, hovering at the center of a colossal six-ringed pendulum genesis galaxy, breathtaking cosmic light explosion, masterpiece anime illustration, no text`

---

## 5. 给 AGY 的脚本实现关键注意事项（防踩坑）
1. **额外表侧/灵摆区/除外区联动**：涉及“从自己额外卡组（表侧）”除外或特召时，Lua 中注意过滤 `Card.IsFaceup` + `LOCATION_EXTRA`；涉及“对方把效果改写”（`98000111` 岚流 P 效、`98000117` 苍穹律 ① 效），在 YGOPro 中请使用 `Duel.ChangeChainOperation(ev, ...)` 标准写法，并注意视角反转（在对方执行的效果中，“对方”指的是我方）。
2. **接触融合记录属性种类数**：`98000118` 创世极在特召手续中将洗回卡组的素材 `Group` 的 `GetClassCount(Card.GetAttribute)` 存入 `e:SetLabel(...)` 或给召唤出的卡挂 `RegisterFlagEffect` / `SetLabel`，供进场 ① 效精确读取 `2 / 4 / 6` 阶梯。
3. **超量/同调/融合灵摆**：`cards.cdb` 的 `type` 字段需正确叠加 `TYPE_PENDULUM`（如超量灵摆 = `TYPE_MONSTER | TYPE_EFFECT | TYPE_XYZ | TYPE_PENDULUM`），并在脚本中正确调用 `Pendulum.AddProcedure` / `aux.EnablePendulumAttribute(c, false)`。
4. **蛇眼式贴后场（`98000110` 潮汐 ② 效）**：使用 `Duel.MoveToField(tc, tp, tc:GetOwner(), LOCATION_SZONE, POS_FACEUP, true)` 并附加 `EFFECT_CHANGE_TYPE`（`TYPE_SPELL | TYPE_CONTINUOUS`）的 `RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET` 效果。
5. **非入侵隔离**：DIY 卡与卡图请放在独立目录（例如 `assets/diy_lingzhenglong/` 或用户指定目录），**严禁触碰当前正在运行的 M18.5/M18.6 训练进程、`data/selfplay/m13_arch/` 与官方基准卡池**。
