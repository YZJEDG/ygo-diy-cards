# ygo-diy 子仓专属制卡规则（Antigravity DIY Rules）

> 本文件仅在执行 `ygo-diy/` 下的游戏王 DIY 制卡、Lua 脚本、卡图生成与 `.ypk` 打包任务时生效。

## 1. 安全隔离红线
- **跨仓隔离**：严禁修改、移动或触碰同级目录 `ygo-duel-ai/` 下的任何源码、训练数据（`data/selfplay/`）、官方卡池（`assets/cards.cdb`、`assets/decks/`、`assets/lflist.conf`）或正在运行的训练进程。
- **MDPro3 本体保护**：严禁修改 `D:\game\MDPro3` 的本体配置、存档、原版 `cards.cdb` 与官方卡组；真机加载**仅允许**通过独立 `.ypk` 扩展包投放到 `D:\game\MDPro3\expansions\`（且必须支持一键移除回滚）。
- **编码与 Git 纪律**：所有新建/修改文本、Lua、SQL、配置文件严格使用 **UTF-8 无 BOM**；除非任务明确要求，严禁自动 `git commit` / `git push`。

## 2. 标准目录与 `.ypk` 打包规范
```text
ygo-diy/
├─ DIY_RULES.md                 # 本规则文件
├─ REGISTRY.md                  # 全局卡密段与字段码（setcode）防撞号登记表
├─ <SERIES>_DIY_DESIGN.md       # 系列设计文档（含卡表 + 卡图 Prompt）
├─ packs/<series_slug>/         # 单个 DIY 扩展包源码目录
│  ├─ cards.cdb                 # SQLite 卡片数据库（datas + texts）
│  ├─ strings.conf              # 注册自定义字段名（!setname 0xXXXX 中文名）
│  ├─ script/c<id>.lua          # 每张卡独立 Lua 脚本
│  └─ pics/<id>.jpg             # 每张卡对应卡图（1:1 或标准卡图比例，无边框无文字）
└─ dist/<series_slug>.ypk       # 成品扩展包（标准 ZIP，根目录直接含 <series_slug>.cdb / 按需 strings.conf / script/ / pics/，无多余顶层目录）
```

## 3. 卡密、字段码与 `cards.cdb` 校验规范
- **防撞号登记**：新建任何 DIY 系列前，必须先查阅并更新 `ygo-diy/REGISTRY.md`，从高位安全区间分配连续卡密（`98000001+`）与 `setcode`（`0x9801+`），严禁与官方卡密或已有 DIY 系列冲突。
- **`.ypk` 数据库唯一命名硬红线**：打包进 `.ypk` 根目录的 SQLite 卡数据文件**必须使用系列名 `<series_slug>.cdb`**（如 `cubic.cdb`、`lingzhenglong.cdb`），**严禁**共用通用名 `cards.cdb`；实机验证 MDPro3 1.4.9 同时加载多个含同名 `cards.cdb` 的 `.ypk` 时会发生遮蔽冲突（改名为 `cubic.cdb` 后双包正常共存）。源码目录 `packs/<series_slug>/cards.cdb` 可保留以兼容现有工具链，但打包脚本须归档为 `<series_slug>.cdb`。
- **`strings.conf` 官方去重规范**：只读核对 `D:\game\MDPro3\Data\locales\zh-CN\strings.conf`，不要在 DIY 包的 `strings.conf` 中重复声明官方已存在的 `!setname` 或 `!counter`（防御性规范）；仅使用官方字段/指示物的补强包打包 `.ypk` 时应省略 `strings.conf`。
- **位掩码强制核对**：
  - 灵摆怪兽 `datas.level` 字段必须按标准编码写入：`(lscale << 24) | (rscale << 16) | level`；
  - 额外灵摆怪兽 `datas.type` 必须正确叠加 `TYPE_PENDULUM`（`0x1000000`）及对应额外类型（融合 `0x40` / 同调 `0x2000` / 超量 `0x800000`）；
  - 连接怪兽 `datas.level` 填 Link 值，`datas.def` 填连接箭头位掩码（如 `↙ ↘ = 0x005`）；
  - `texts` 表必须填全 `name`、`desc` 及脚本引用的 `str1~str16` 效果提示文本，避免局内出现空提示。

## 4. Lua 脚本工程规范（MDPro3 1.4.9 / ygopro-core 兼容）
- **API 准绳**：一律以本机 `D:\game\MDPro3\Data\script.zip`（**仅只读**）作为 MDPro3 1.4.9 的唯一 API/常量准绳（含 `constant.lua`、`utility.lua`、`procedure.lua`）；严禁混用仅 EDOPro 存在的专有函数或未定义常量（如 `Card.IsFaceupEx`、`Pendulum.AddProcedure`、`EVENT_DESTROY_REPLACE`、`HINTMSG_TOEXTRA`）。
- **加载期静态检查**：统一接入 `xingyuan-hub/ygopro-script-check` 对全部 `script/c<id>.lua` 执行免开游戏加载期检查，确保零加载错误与零未定义调用后再打包。
- **常见高危坑位必检**：
  - 涉及额外卡组表侧灵摆怪兽时，必须显式过滤 `Card.IsFaceup` + `LOCATION_EXTRA`；
  - 涉及改写对方效果时，使用 `Duel.ChangeChainOperation(ev, ...)` 并核对 `tp` / `1-tp` 视角反转；
  - 涉及“作为永续魔法贴入魔陷区”时，使用 `Duel.MoveToField(..., LOCATION_SZONE, POS_FACEUP, true)` 并附加 `EFFECT_CHANGE_TYPE`（`TYPE_SPELL | TYPE_CONTINUOUS`）及正确 `SetReset`；
  - 所有一回合一次效果必须规范声明 `SetCountLimit(1, id + offset)`，所有临时/持续效果必须带 `SetReset`，杜绝死循环与效果残留。
- **静态自检**：交付前必须校验所有 `script/c<id>.lua` 语法零报错，并与 `cards.cdb` 中的卡密做到 1-to-1 完整对应。

## 5. 卡图与交付回执规范
- **纯卡图与展示图严格分离**：`.ypk` 内的 `pics/<id>.jpg` **必须是无边框、无文字、无水印的纯卡图**（推荐分辨率 `512x512` 高质量 JPG，供 MDPro3 局内动态渲染卡框与文字）；带框带字的简体中文展示卡面图一律放入同级 `preview/` 目录（**严禁打入 `.ypk`**，后续统一使用 Node.js + `kooriookami/yugioh-card` 渲染）。交付前校验全系列 `pics/` 1-to-1 齐全且文件非空、可正常解码。
- **独立回执**：每个系列制作完成后，在 `ygo-diy/` 根目录输出 UTF-8 无 BOM 的 `<SERIES>_RECEIPT.md`，包含：
  1. 卡密与 `setcode` 登记确认表；
  2. `cards.cdb` 字段/位掩码校验结果；
  3. Lua 语法与核心机制自检结果；
  4. 卡图清单与 `.ypk` 打包路径及 MDPro3 `expansions/` 安装指引。
