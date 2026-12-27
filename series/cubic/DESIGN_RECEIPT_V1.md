# 方界「唯蛋演化」12 卡实装与打包部署回执（CUBIC_V1_RECEIPT）

## 1. 交付概要
- **系列名称**：方界（唯蛋演化） / Cubic Vijam Evolution
- **扩展包 slug**：`cubic`
- **字段与核心锚点**：`setcode = 0xe3`（官卡字段，锚定 `15610297`「方界胤 毗贾姆」与方界指示物 `0x1038`）
- **卡密碰撞核查**：只读核查 `D:\game\MDPro3\Data\locales\zh-CN\cards.cdb`，`98000201`～`98000212` 及其 OPT 偏移段（`+1000` / `+2000` / `+3000` / `+4000`）**0 冲突**
- **登记表**：已登记至 [REGISTRY.md](file:///e:/仓库/代码项目/YGO/ygo-diy/REGISTRY.md)
- **构建脚本**：[build_cubic.py](file:///e:/仓库/代码项目/YGO/ygo-diy/tools/build_cubic.py)
- **工程目录**：`ygo-diy/packs/cubic/`（`cards.cdb`、`strings.conf`、`script/c98000201.lua`–`c98000212.lua`、`pics/98000201.jpg`–`98000212.jpg`）
- **隔离核验**：未修改 `ygo-duel-ai/`、`D:\game\MDPro3` 本体配置/存档/官方 `cards.cdb`，亦未触碰 `D:\game\MDPro3\Expansions\lingzhenglong.ypk`（SHA-256 前缀 `e36c538a6e46d96e` 未变）；未执行 `git commit` / `git push`。

---

## 2. 卡密分配与位掩码核对表

| 编号 | 卡密 | 卡名 | 类别（`type`） | 属性 / 种族 | 等级 / Link | ATK / DEF(箭头) | OPT 隔离分段 |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :--- |
| `#01` | `98000201` | 方界引导者 普拉纳 | 效果怪兽（`0x21`） | 暗 / 恶魔 | 1 | `0 / 0` | `id`, `id+1000`, `id+2000` |
| `#02` | `98000202` | 方界蚀 毗舍遮 | 效果怪兽（`0x21`） | 暗 / 恶魔 | 1 | `0 / 0` | `id`, `id+1000` |
| `#03` | `98000203` | 方界律 玛哈卡拉 | 效果怪兽（`0x21`） | 光 / 恶魔 | 4 | `1500 / 1500` | `id`, `id+1000` |
| `#04` | `98000204` | 方界维度 普拉纳之界 | 场地魔法（`0x80002`） | - | - | - | `id+EFFECT_COUNT_CODE_OATH`, `id+1000` |
| `#05` | `98000205` | 方界聚变 | 速攻魔法（`0x10002`） | - | - | - | `id`, `id+1000` |
| `#06` | `98000206` | 方界增殖 | 通常魔法（`0x2`） | - | - | - | `id`, `id+1000` |
| `#07` | `98000207` | 方界裁断 | 通常陷阱（`0x4`） | - | - | - | `id`, `id+1000` |
| `#08` | `98000208` | 方界胎 毗贾姆之核 | 连接/效果（`0x4000021`） | 暗 / 恶魔 | Link-1 | `0 / 0x002(↓)` | `id`, `id+1000` |
| `#09` | `98000209` | 方界兽 演化·迦楼罗 | 融合/效果（`0x61`） | 暗 / 兽 | 6 | `2000 / 0` | 接触融合 `id+3000+OATH`, `id`, `id+1000` |
| `#10` | `98000210` | 方界帝 演化·因陀罗 | 融合/效果（`0x61`） | 炎 / 天使 | 8 | `2800 / 0` | 接触融合 `id+3000+OATH`, `id`, `id+1000` |
| `#11` | `98000211` | 暗黑方界神 演化·克里姆森·诺瓦 | 融合/效果（`0x61`） | 暗 / 恶魔 | 10 | `3000 / 0` | 接触融合 `id+3000+OATH`, `id`, `id+1000` |
| `#12` | `98000212` | 终焉方界超神 毗贾姆·三位一体 | 融合/效果（`0x61`） | 暗 / 恶魔 | 12 | `4500 / 3000` | `id`, `id+1000`, `id+2000`（无接触融合） |

- 全包合计 **29 个独立 OPT 键**，零碰撞；
- 对照 `ygo-diy/tools/mdpro3_ref/script/constant.lua` 核查全部引用常量，**0 缺失常量**；
- `aux.Stringid(id, n)` 与 `cards.cdb` 的 `texts.str1~str16` 做到 **1-to-1 非空映射**；
- 所有脚本与 `strings.conf` 均为 **UTF-8（无 BOM）**。

---

## 3. `run_script_check.py` 严格校验结果

执行命令：
```powershell
& "E:\tool\Anaconda\python.exe" "e:\仓库\代码项目\YGO\ygo-diy\tools\run_script_check.py" --pack cubic --strict --check-api
```
输出摘要：
```text
[PASS] 98000201   script/c98000201.lua (4 effects)
[PASS] 98000202   script/c98000202.lua (2 effects)
[PASS] 98000203   script/c98000203.lua (2 effects)
[PASS] 98000204   script/c98000204.lua (8 effects)
[PASS] 98000205   script/c98000205.lua (2 effects)
[PASS] 98000206   script/c98000206.lua (2 effects)
[PASS] 98000207   script/c98000207.lua (2 effects)
[PASS] 98000208   script/c98000208.lua (3 effects)
[PASS] 98000209   script/c98000209.lua (4 effects)
[PASS] 98000210   script/c98000210.lua (4 effects)
[PASS] 98000211   script/c98000211.lua (6 effects)
[PASS] 98000212   script/c98000212.lua (8 effects)

Summary: 12 scripts, 12 passed, 0 failed, 0 with warnings
API whitelist OK: 45 Duel.*, 90 :Method() (0 unknown)
```

---

## 4. `lupa.lua53` 核心逻辑测试摘要（6/6 通过）

1. **TEST 1 PASS**：`#04`（`98000204`）场地魔法的 `EFFECT_CANNOT_BE_FUSION_MATERIAL` 仅放行己方「方界」融合怪兽，严格拦截对方融合怪兽与己方非方界融合怪兽；并挂载 `EFFECT_ADD_FUSION_CODE = 15610297` 与己方玩家标记 `98000204`。
2. **TEST 2 PASS**：方界指示物（`0x1038`）条件函数在指示物 `> 0` 时返回 `true`（同步挂载 `EFFECT_CANNOT_ATTACK` 与 `EFFECT_DISABLE`），清零后立即返回 `false`。
3. **TEST 3 PASS**：`#05`（`98000205`）融合素材池正确纳入己方魔陷区表侧「方界胤 毗贾姆」、排除普通魔陷；在 `98000204` 在场时纳入对方带方界指示物怪兽；仅在对方场上有特召怪兽时纳入卡组「方界胤 毗贾姆」且 `fcheck_deck` 严格限制最多 1 张。
4. **TEST 4 PASS**：`#11`（`98000211`）接触融合同时接受「方界融合怪兽 + 2 毗贾姆」与「3 毗贾姆」（含魔陷区表侧毗贾姆与场地在场时的对方带指示物怪兽），拒绝「2 方界融合怪兽 + 1 毗贾姆」，且无 `98000204` 时拒绝吞对方带指示物怪兽。
5. **TEST 5 PASS**：融合怪二速主动解体（`#09`、`#12`）严格先将自身 `SendtoDeck` 回额外卡组（确认 `EXTRA` 落点），再从手卡·卡组·墓地·表侧除外特召对应数量（1/3 只）的非融合「方界」怪兽，正确排除融合怪兽。
6. **TEST 6 PASS**：`#11`（`98000211`）抗性边界验证：对对方原本攻击力 `2900` 怪兽发动效果免疫（`true`），对 `3000` 怪兽（`false`）与己方怪兽（`false`）不免疫。

---

## 5. `.ypk` 打包部署与校验

- **构建产物**：`e:\仓库\代码项目\YGO\ygo-diy\dist\cubic.ypk`
- **部署路径**：`D:\game\MDPro3\Expansions\cubic.ypk`
- **条目数量**：`25`（**`cubic.cdb`**、12 × `script/c*.lua`、12 × `pics/*.jpg`；已省略冗余 `strings.conf`，且数据库改用系列唯一名 `cubic.cdb` 避免与 `lingzhenglong.ypk` 内的 `cards.cdb` 撞名）
- **文件大小**：`1,593,928` 字节
- **ZIP CRC 校验**：`OK (None)`
- **SHA-256（源 / 部署一致）**：`6614d2f59c8bccd95efc51be7a8b09e71683cbb110c7f825785055d64f83ca36`
- **一键回滚命令**：
  ```powershell
  Remove-Item "D:\game\MDPro3\Expansions\cubic.ypk" -Force
  ```

### 热修记录
- **v1.1（`strings.conf` 官方去重）**：移除 `packs/cubic/strings.conf` 中的重复指令 `!setname 0xe3 方界`，`build_cubic.py` 新增官方 `zh-CN/strings.conf` 只读去重校验，无新增有效指令时跳过打包 `strings.conf`。（当时误判该项为主因，重启后 `lingzhenglong.ypk` 仍不可见。）
- **v1.2（实机定位根因并修复：`.ypk` 内 `cards.cdb` → `cubic.cdb`）**：将 `build_cubic.py` 打包归档名从通用 `cards.cdb` 改为系列唯一名 `cubic.cdb`，消除与 `lingzhenglong.ypk` 根目录 `cards.cdb` 的跨包撞名；**经用户在 MDPro3 1.4.9 重启实机验证，方界与灵征龙双包恢复正常共存**。已同步更新 `.agents/skills/ygo-diy-card-maker/`、`ygo-diy/skills/ygo-diy-card-maker/` 及 `ygo-diy/DIY_RULES.md`。

---

## 6. 高清无框原画实装与目检记录

- **原画来源**：`d:\Download\下载内容 (1).zip`（12 张 `2048×2048` RGB JPEG，已按卡密归档至 `ygo-diy/packs/cubic/pics_raw_1x1/`）。
- **入包处理**：使用 `PIL` `LANCZOS` 等比缩放为 `512×512` RGB JPEG（`quality=92, optimize=True`）写入 `ygo-diy/packs/cubic/pics/98000201.jpg`–`98000212.jpg`，全部通过 `Image.verify()` 与 `512×512 RGB` 维度校验。
- **目检拼图**：[art_check_v1.jpg](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/preview/art_check_v1.jpg)（4×3 拼图已人工复核：**12/12 风格统一、无边框、无文字、无水印、卡图与卡名完全对应**）。
- **单卡文件大小（`512×512`）**：`98000201` (113,718 B) ～ `98000211` (148,940 B) / `98000212` (143,269 B)。
- **后续如需导出 YGOPro 带框版**，可直接使用 `ygo-diy/tools/render_ygopro_cards.py` 从 `pics_raw_1x1/` 或原包渲染，不影响本 MDPro3 无框版 `cubic.ypk`。
