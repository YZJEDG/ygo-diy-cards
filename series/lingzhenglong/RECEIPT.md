# 「灵征龙（Lingzhenglong）」v2 热修 2 回执 — 重构「圣灵征龙-苍穹律」同调手续

> 生成时间：2026-12-26
> 系列 `slug`：`lingzhenglong` ｜ `setcode`：`0x9801` ｜ 卡密段：`98000107`–`98000121`（15 张）
> 隔离声明：全部源码修改均严格限定在 `E:\仓库\代码项目\YGO\ygo-diy\` 内；除覆盖部署独立扩展包 `D:\game\MDPro3\Expansions\lingzhenglong.ypk` 外，未触碰 `D:\game\MDPro3` 本体配置/存档/官方 `cards.cdb` 与 `ygo-duel-ai/` 目录；未修改 15 张已优化卡图；未覆写任何历史回执；未执行 `git commit` / `git push`。

---

## 1. 变更文件清单

| 操作 | 路径 | 说明 |
| :--- | :--- | :--- |
| 修改 | `ygo-diy/packs/lingzhenglong/script/c98000117.lua` | 重构 `e0` 替代同调手续为统合 `LOCATION_MZONE + LOCATION_SZONE` 原本怪兽素材选择，新增 `s.altsyntg` 可取消选择与 `SendtoExtraP`/`SendtoGrave` 分流离场；保留原标准同调与 `e1`–`e5` 全部效果不变 |
| 修改 | `ygo-diy/tools/build_lingzhenglong.py` | 仅更新 `98000117` 的 `desc` 替代同调文本与 `strs[6]`（`str7` / `aux.Stringid(id,6)`）提示文本 |
| 重建 | `ygo-diy/packs/lingzhenglong/cards.cdb` | 15 张卡，通过全部内建校验（0 errors） |
| 重建 | `ygo-diy/dist/lingzhenglong.ypk` | 覆盖打包 32 条目（卡图保持 10× `712×528` + 5× `512×512`） |
| 部署 | `D:\game\MDPro3\Expansions\lingzhenglong.ypk` | 覆盖部署，大小与 SHA-256 与 `dist/lingzhenglong.ypk` 完全一致 |

---

## 2. `c98000117.lua` 核心实现与 MDPro3 1.4.9 API 适配

### 2.1 只读核查 `D:\game\MDPro3\Data\script.zip` 发现并适配的 3 处关键点
1. **原本类型/种族接口**：MDPro3 1.4.9 中不存在 `Card.IsOriginalType`（0 hits）与 `Card.IsOriginalRace`（0 hits），改用实测存在的位掩码接口 `c:GetOriginalType()&TYPE_MONSTER~=0`、`c:GetOriginalType()&TYPE_PENDULUM~=0`（187 hits）与 `c:GetOriginalRace()&RACE_DRAGON~=0`（89 hits）；`c:GetOriginalLevel()` 原生存在（129 hits）。
2. **`SetCountLimit` 参数数量**：MDPro3 1.4.9 全库 `EFFECT_COUNT_CODE_OATH` 用法中 2 参数相加写法占 `1,189` 处、3 参数写法为 `0` 处；按实机标准写成 `e0:SetCountLimit(1,id+100+EFFECT_COUNT_CODE_OATH)`（`id+100 = 98000217`，全包 15 张卡 `SetCountLimit` / `FlagEffect` 审计零冲突），移除原 `Duel.GetFlagEffect(tp,id+4000)` / `RegisterFlagEffect` 手写限次。
3. **选择提示常量**：`HINTMSG_TOEXTRA` 在 MDPro3 1.4.9 `script/constant.lua` 中不存在，采用语义匹配的 `HINTMSG_SMATERIAL`（`512`，"请选择要作为同调素材的卡"）。

### 2.2 统合素材过滤、组合校验与分流离场
- **素材过滤（`s.synmatfilter`）** — 扫描区域 `LOCATION_MZONE + LOCATION_SZONE`（涵盖怪兽区、灵摆区、以及被水灵征龙贴在魔陷区的永续魔法怪兽）：
  - `c:IsFaceup()`
  - `(c:GetOriginalType()&TYPE_MONSTER)~=0`
  - `s.is_dragon_orig(c)`：`c:IsRace(RACE_DRAGON) or (c:GetOriginalRace()&RACE_DRAGON~=0)`
  - `c:GetOriginalLevel()>0`
  - 灵摆怪兽（`(c:GetOriginalType()&TYPE_PENDULUM)~=0`）校验 `not c:IsForbidden()`；非灵摆怪兽校验 `c:IsAbleToGraveAsCost()`（在宏观宇宙/次元的裂缝等禁送墓环境下自动剔除）
- **组合合法性校验（`s.syngoal(g,tp,sc)`）**：
  - `#g>=2`
  - `g:IsExists(s.syntunerfilter,1,nil)`（至少 1 只 `s.is_dragon_orig(c) and c:GetOriginalLevel()>=5` 作为调整位）
  - `g:GetSum(Card.GetOriginalLevel)>=10`（原本等级合计 ≥ 10）
  - `Duel.GetLocationCountFromEx(tp,tp,g,sc)>0`（保证素材离场后 EX 格/连接端可用）
- **可取消选卡（`s.altsyntg`）**：参照官方 `script/c58071334.lua`（蛇眼之原罪龙）写法，`g:SelectSubGroup(cp,s.syngoal,true,2,#g,cp,c)`，选中后 `sg:KeepAlive()` + `e:SetLabelObject(sg)` 传给 `Operation`，取消返回 `false`。
- **分流离场（`s.altsynop`）**：
  - `pg`（`(c:GetOriginalType()&TYPE_PENDULUM)~=0`）→ `Duel.SendtoExtraP(pg,nil,REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)`
  - `ng`（非灵摆原本怪兽）→ `Duel.SendtoGrave(ng,REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)`
  - 先调用 `c:SetMaterial(sg)`，执行离场后调用 `sg:DeleteGroup()` 释放组引用。
  - `e0:SetValue(SUMMON_TYPE_SYNCHRO)`，正当同调召唤处理。

---

## 3. 验证结果

### 3.1 `build_lingzhenglong.py` 输出
```text
Built e:\仓库\代码项目\YGO\ygo-diy\packs\lingzhenglong\cards.cdb with 15 cards.
Validation passed (0 errors). Packed e:\仓库\代码项目\YGO\ygo-diy\dist\lingzhenglong.ypk (2,105,495 bytes).
```

### 3.2 `run_script_check.py --pack lingzhenglong --strict --check-api` 输出
```text
[PASS] 98000107   script/c98000107.lua (8 effects)
[PASS] 98000108   script/c98000108.lua (7 effects)
[PASS] 98000109   script/c98000109.lua (9 effects)
[PASS] 98000110   script/c98000110.lua (7 effects)
[PASS] 98000111   script/c98000111.lua (9 effects)
[PASS] 98000112   script/c98000112.lua (7 effects)
[PASS] 98000113   script/c98000113.lua (5 effects)
[PASS] 98000114   script/c98000114.lua (3 effects)
[PASS] 98000115   script/c98000115.lua (4 effects)
[PASS] 98000116   script/c98000116.lua (6 effects)
[PASS] 98000117   script/c98000117.lua (8 effects)
[PASS] 98000118   script/c98000118.lua (9 effects)
[PASS] 98000119   script/c98000119.lua (3 effects)
[PASS] 98000120   script/c98000120.lua (7 effects)
[PASS] 98000121   script/c98000121.lua (7 effects)

Summary: 15 scripts, 15 passed, 0 failed, 0 with warnings
API whitelist OK: 55 Duel.*, 102 :Method() (0 unknown)
```

### 3.3 `lupa.lua53` 逻辑边界断言（一次性内联测试，未写入仓库）
已覆盖并全部通过（`ALL_LOGIC_TESTS_PASSED`）：
- `e0` 注册：`EFFECT_SPSUMMON_PROC`、`SUMMON_TYPE_SYNCHRO`、2 参数 `SetCountLimit(1, 98000117+100+EFFECT_COUNT_CODE_OATH)`、`SetTarget` / `SetOperation` 绑定正确。
- 过滤：怪兽区/灵摆区 7 星灵摆龙、魔陷区永续魔法态 8 星龙族同调怪兽、怪兽区改种族为龙族怪兽均放行；普通表侧永续魔法、里侧怪兽、禁送墓态非灵摆龙族、`IsForbidden()` 灵摆龙族均拦截。
- 组合校验：`7+7`（灵摆+灵摆）与 `7+8`（灵摆+永续魔法态同调）合法；`4+4`、`4+4+2`（缺 ≥5 星调整位）、`7+2`（合计 9 < 10）、全 `SZONE` 且 EX 格已满均拦截；含 `MZONE` 腾出 EX 格时放行。
- 分流离场：混合组（`pend7 + syn8_st`）精确分流为 `pend7 -> SendtoExtraP(nil, REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)`、`syn8_st -> SendtoGrave(REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)`；纯灵摆组（`pend7 + pzone7`）全部进 `SendtoExtraP`；`SetMaterial` 与 `DeleteGroup` 均执行。

### 3.4 SQLite `cards.cdb` 与编码核验
- `cards.cdb` 卡片总数：`15`
- `98000117` 名称：`圣灵征龙-苍穹律`
- `str7`（`aux.Stringid(id,6)`）：`替代同调召唤（含魔陷区原本怪兽，原等级合计≥10）`
- `desc` 替代同调句：`●这张卡也能把自己场上（包含魔法与陷阱区域表侧表示放置的原本为怪兽的卡）的等级5以上的龙族怪兽1只（当作调整使用）和龙族怪兽1只以上，以原本等级合计在10以上的方式送去墓地（灵摆怪兽则表侧表示加入额外卡组），从额外卡组当作同调召唤特殊召唤（这个卡名用这个方法1回合只能特殊召唤1次）。`（沿用同卡面无空格数字排版风格，文义与任务单一致）
- UTF-8 无 BOM 核验：`c98000117.lua`、`build_lingzhenglong.py`、`strings.conf` 均通过（`bom=False`）。

---

## 4. `.ypk` 打包、卡图尺寸与部署校验

| 指标 | 值 |
| :--- | :--- |
| 源包路径 | `e:\仓库\代码项目\YGO\ygo-diy\dist\lingzhenglong.ypk` |
| 部署路径 | `D:\game\MDPro3\Expansions\lingzhenglong.ypk` |
| 文件大小 | `2,105,495` 字节（源包与部署包一致） |
| 条目数 | `32`（`cards.cdb` + `strings.conf` + 15 Lua + 15 JPG） |
| ZIP CRC | `None`（全部完好） |
| 隔离核对 | `HAS_PREVIEW: False`、`HAS_RAW_1X1: False`、`HAS_STALE_101_106: False` |
| 卡图分辨率复核 | `15 checked`：10 张灵摆卡均为 **`712×528`**，5 张非灵摆卡均为 **`512×512`**（未改动任何卡图） |
| **SHA-256（源/部署一致）** | **`e36c538a6e46d96ecf0340bc355b1601a9786c32bfca59528ba827a099458d57`** |

一键回滚命令：
```powershell
Remove-Item "D:\game\MDPro3\Expansions\lingzhenglong.ypk" -Force
```
