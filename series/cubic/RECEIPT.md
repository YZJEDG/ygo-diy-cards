# 方界「唯蛋演化」热修 1 执行回执（CUBIC_V1_HOTFIX1_RECEIPT）

## 1. 任务概要与范围确认
- **目标扩展包**：`e:\仓库\代码项目\YGO\ygo-diy\packs\cubic\`（`98000201`～`98000212`）
- **部署目标**：`D:\game\MDPro3\Expansions\cubic.ypk`
- **隔离核验**：
  - 未修改 `ygo-duel-ai/`、`D:\game\MDPro3` 本体配置/存档/官方 `cards.cdb` 与 `script.zip`（全程只读）；
  - 未触碰 `D:\game\MDPro3\Expansions\lingzhenglong.ypk`（SHA-256 前缀仍为 `e36c538a6e46d96e`）；
  - 未执行 `git commit` / `git push`。

---

## 2. 官卡 `c15610297.lua` 只读取证结果
从 `D:\game\MDPro3\Data\script.zip` 提取 `script/c15610297.lua`（82 行）核实：
- ① 效果贴入魔陷区时，除 `EFFECT_CHANGE_TYPE(TYPE_SPELL+TYPE_CONTINUOUS)` 外，仅注册一个标记：
  ```lua
  c:RegisterFlagEffect(15610297,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET,0,1)
  ```
- ② 效果起跳条件（`c15610297.spcon`）：
  ```lua
  function c15610297.spcon(e,tp,eg,ep,ev,re,r,rp)
      return e:GetHandler():GetFlagEffect(15610297)~=0
  end
  ```
因此，将「方界胤 毗贾姆」贴进魔陷区后，只需同步挂载上述完全一致的 `FlagEffect(15610297, RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET, 0, 1)`，即可满足官卡自身 ② 效果从魔陷区直接发动特殊召唤的全部条件。

---

## 3. 核心变更清单

### 3.1 `98000208`「方界胎 毗贾姆之核」（Link-1 → 1 星融合怪兽）
- **`cards.cdb` 字段变更**（`build_cubic.py` 已更新 `LINK_EXPECTED = {}` 并新增 `98000208` 精确断言）：
  - `type`：`0x4000021` → **`0x61`**（融合 / 效果）
  - `level`：`1`（1 星），`atk = 0`，`def = 0`（清除原连接箭头 `0x002`）
  - 现额外卡组 5 张卡（`98000208`～`98000212`）均为纯融合怪兽（**0 Link**）。
- **[c98000208.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000208.lua)**：
  - 移除 `aux.AddLinkProcedure`，改为 `aux.AddFusionProcMix(c,false,false,s.matfilter)`；
  - 新增 1 卡接触融合手续（`EFFECT_SPSUMMON_PROC`，`SUMMON_TYPE_FUSION`，`SetCountLimit(1,id+3000+EFFECT_COUNT_CODE_OATH)`，`str7` = `"接触融合（送墓）"`）：将自己场上（`LOCATION_MZONE+LOCATION_SZONE`）表侧的「方界胤 毗贾姆」或 4 星以下「方界」怪兽 1 张送去墓地（`REASON_COST+REASON_MATERIAL`），并严格校验 `Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0`；
  - `LOCATION_SZONE` 素材通过 `GetOriginalType()`（排除 `TYPE_XYZ+TYPE_LINK`）、`GetOriginalLevel()`（`1..4`）与 `IsCode(15610297)` / `GetOriginalCode()==15610297` 识别；`LOCATION_MZONE` 按当前 `GetLevel()>0 and IsLevelBelow(4)` 识别；
  - ① 效果触发条件由 `SUMMON_TYPE_LINK` 改为 **`SUMMON_TYPE_FUSION`**；
  - ② 效果贴蛋逻辑接入 `s.place_vijam(c,tp,tc)`，同步注册 `FlagEffect(15610297)`。

### 3.2 `98000209`～`98000212` 全领域接触融合升级
- 素材池统一扩展为 **`LOCATION_HAND+LOCATION_MZONE+LOCATION_SZONE+LOCATION_GRAVE+LOCATION_REMOVED`**（场上/魔陷/除外区须 `IsFaceup()`；洗回卡组须 `IsAbleToDeckOrExtraAsCost()`）；
- `98000204` 场地在场时继续纳入对方场上 `GetCounter(0x1038)>0` 的表侧怪兽当作 `15610297` 洗回持有者卡组；
- 严格通过 `Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0` 校验额外怪兽格/连接端可用性（纯手/墓/除外组合不腾出格位）；
- `cfop` 对手卡素材执行 `Duel.ConfirmCards(1-tp,hg)`，对其余素材执行 `Duel.HintSelection(fg)`，随后 `Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST+REASON_MATERIAL)`；
- **[c98000209.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000209.lua)**（迦楼罗）：`1 毗贾姆 + 1 方界怪兽`，全领域接触融合；
- **[c98000210.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000210.lua)**（因陀罗）：`2 毗贾姆`，全领域接触融合；
- **[c98000211.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000211.lua)**（演化·克里姆森·诺瓦）：`1 方界融合 + 2 毗贾姆` 或 `3 毗贾姆`，全领域接触融合，且 ③ 效果贴蛋接入 `s.place_vijam`；
- **[c98000212.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000212.lua)**（终焉方界超神 毗贾姆·三位一体）：保留 `aux.fuslimit`（防非融合特召），新增全领域接触融合手续（`EFFECT_SPSUMMON_PROC`，`SUMMON_TYPE_FUSION`，`SetCountLimit(1,id+3000+EFFECT_COUNT_CODE_OATH)`，`str5` = `"接触融合（手/场/墓/除回卡组）"`）；`cfcheck` 严格要求 1 张己方（`tc:IsControler(tp)`）「方界」融合怪兽 + 其余 2 张「方界胤 毗贾姆」（含场地在场时对方带指示物怪兽），防止对方带指示物的方界融合怪兽误充己方融合素材槽位。

### 3.3 全部 7 张贴蛋卡统一封装 `s.place_vijam` 并同步卡面文本
以下 7 个脚本均统一封装 `s.place_vijam(c,tp,tc)`（`Duel.MoveToField` → `EFFECT_CHANGE_TYPE(TYPE_SPELL+TYPE_CONTINUOUS)` → `tc:RegisterFlagEffect(15610297,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET,0,1)`），并经扫描确认全包零裸露 `MoveToField` 调用：
- [c98000201.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000201.lua)
- [c98000202.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000202.lua)
- [c98000205.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000205.lua)
- [c98000206.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000206.lua)
- [c98000207.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000207.lua)
- [c98000208.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000208.lua)
- [c98000211.lua](file:///e:/仓库/代码项目/YGO/ygo-diy/packs/cubic/script/c98000211.lua)

[build_cubic.py](file:///e:/仓库/代码项目/YGO/ygo-diy/tools/build_cubic.py) 已同步更新以上 7 张卡的 `desc`（注明“当作「方界胤 毗贾姆」的①效果的永续魔法卡在自己魔法与陷阱区域表侧表示放置”），以及 `98000208`～`98000212` 的 `desc` 与 `strs`。

---

## 4. 校验与边界测试结果

### 4.1 `build_cubic.py` 构建校验
```text
Built e:\仓库\代码项目\YGO\ygo-diy\packs\cubic\cards.cdb with 12 cards.
Validation passed (0 errors). Packed e:\仓库\代码项目\YGO\ygo-diy\dist\cubic.ypk (1,595,801 bytes).
```

### 4.2 `run_script_check.py --pack cubic --strict --check-api`
```text
[PASS] 98000201   script/c98000201.lua (4 effects)
[PASS] 98000202   script/c98000202.lua (2 effects)
[PASS] 98000203   script/c98000203.lua (2 effects)
[PASS] 98000204   script/c98000204.lua (8 effects)
[PASS] 98000205   script/c98000205.lua (2 effects)
[PASS] 98000206   script/c98000206.lua (2 effects)
[PASS] 98000207   script/c98000207.lua (2 effects)
[PASS] 98000208   script/c98000208.lua (4 effects)
[PASS] 98000209   script/c98000209.lua (4 effects)
[PASS] 98000210   script/c98000210.lua (4 effects)
[PASS] 98000211   script/c98000211.lua (6 effects)
[PASS] 98000212   script/c98000212.lua (9 effects)

Summary: 12 scripts, 12 passed, 0 failed, 0 with warnings
API whitelist OK: 45 Duel.*, 92 :Method() (0 unknown)
```

### 4.3 `lupa.lua53` 边界测试（4/4 组全部通过）
```text
PASS 1: cards.cdb 98000208 is 0x61 1-star Fusion (0/0), 0 Links, 5 pure Fusions
PASS 2: 98000208 contact fusion (MZONE/SZONE->GY), zone check, and Fusion Summon trigger
PASS 3: 98000209-98000212 full-zone contact fusion, opp counter compat, EX full block, confirm/todeck
PASS 4: All 7 placers match REAL official c15610297.lua spcon/sptg/spop & FlagEffect(15610297)
ALL HOTFIX1 LUPA TESTS PASSED (4/4 groups)!
```
覆盖关键边界：
- `98000208` 数据库为 `0x61` 1 星（`0/0`），全包 0 Link / 5 纯融合；接触融合支持 MZONE/SZONE 表侧毗贾姆与 4 星以下方界怪兽送墓、EX 满时拦截 SZONE 素材但放行腾格的 MZONE 素材、拒绝手/墓/除外/里侧/6 星融合/魔陷/非方界、触发 `SUMMON_TYPE_FUSION` 拒绝 `SUMMON_TYPE_LINK`；
- `98000209`～`98000212` 手卡+场上+魔陷+墓地+表侧除外混合洗回卡组通过；拦截里侧除外、EX 满时的纯手/墓/除外组合、无 `98000204` 时的对方带指示物怪、`98000211` 的 2 融合+1 毗贾姆、`98000212` 的 3 毗贾姆/2 融合+1 毗贾姆/对方带指示物方界融合怪误充己方融合槽位；手卡素材正确调用 `ConfirmCards`；
- 直接加载 `D:\game\MDPro3\Data\script.zip` 中官卡 `c15610297.lua`，逐一验证 7 张贴蛋卡执行 `s.place_vijam` 后官卡 `spcon` 由 `false` 变为 `true`，且 `sptg`/`spop` 正常执行特召；确认全包 12 份 Lua 均无 UTF-8 BOM。

---

## 5. `.ypk` 打包部署与完整性核对
- **构建产物**：`e:\仓库\代码项目\YGO\ygo-diy\dist\cubic.ypk`
- **部署路径**：`D:\game\MDPro3\Expansions\cubic.ypk`
- **文件大小**：`1,595,801` 字节
- **ZIP CRC 校验**：`OK (None)`
- **SHA-256（源 / 部署一致）**：`ad55bacdee22432a65a738a9b36e579d081fca46057f69458d80d77a6cca78d9`
- **条目数量**：**`25`**（`cubic.cdb` × 1、`script/c98000201.lua`～`c98000212.lua` × 12、`pics/98000201.jpg`～`98000212.jpg` × 12；不含通用名 `cards.cdb`）
  > **条目数差异说明**：任务单中提及“26 条目”，按 `ygo-diy/DIY_RULES.md` 官方去重红线与 v1.1/v1.2 实机定案，`packs/cubic/strings.conf` 仅保留注释（避免重复声明官卡已有的 `!setname 0xe3` / `!counter 0x1038`），因此 `build_cubic.py` 有意省略空 `strings.conf`，实际规范条目数为 **25**。
- **`lingzhenglong.ypk` 状态**：未改动（SHA-256 前缀 `e36c538a6e46d96e`）。
- **一键回滚命令**：
  ```powershell
  Remove-Item "D:\game\MDPro3\Expansions\cubic.ypk" -Force
  ```
