# YGO DIY Cards（游戏王原创 DIY 扩展卡包）

> 许可证：**MITNC-1.0**（`MIT + NO CLAUDE License`，详见 [LICENSE](LICENSE)）— 除 Anthropic, PBC 及其关联方（含 Claude 系列）外，自由使用、修改与分发。

按系列分类维护的游戏王 DIY 扩展包源码仓库，面向 **MDPro3 1.4.9** 与 **YGOPro / KoishiPro / YGO-Mobile / MyCard** 双平台构建发布。

## 目录结构

```text
ygo-diy-cards/
├─ LICENSE                          # MITNC-1.0 协议
├─ README.md                        # 本文件
├─ docs/
│  ├─ DIY_RULES.md                  # 制卡规范与打包红线
│  └─ REGISTRY.md                   # 全局卡密与字段码（setcode）防撞号登记表
└─ series/
   ├─ lingzhenglong/                # 灵征龙（15 张，98000107 ~ 98000121，setcode: 0x9801）
   │  ├─ lingzhenglong.cdb          # SQLite 卡片数据库
   │  ├─ strings.conf               # 自定义字段注册（!setname 0x9801 灵征龙）
   │  ├─ script/                    # 15 个独立 Lua 脚本（c98000107.lua ~ c98000121.lua）
   │  ├─ pics/                      # MDPro3 无框纯原画（512×512 JPG）
   │  ├─ pics_framed/               # YGOPro 带框官方模具卡面图
   │  ├─ preview/                   # 系列卡面与质检预览图
   │  ├─ DESIGN.md                  # 完整设计文档
   │  ├─ RECEIPT.md                 # 构建与校验回执
   │  └─ README.md                  # 系列说明与完整卡表
   └─ cubic/                        # 方界·唯蛋演化（12 张，98000201 ~ 98000212，官卡字段 0xe3）
      ├─ cubic.cdb                  # SQLite 卡片数据库
      ├─ strings.conf               # 避坑说明（复用官方字段 0xe3，不重复声明）
      ├─ script/                    # 12 个独立 Lua 脚本（c98000201.lua ~ c98000212.lua）
      ├─ pics/                      # MDPro3 无框纯原画（512×512 JPG）
      ├─ pics_framed/               # YGOPro 带框官方模具卡面图
      ├─ preview/                   # 系列卡面与质检预览图
      ├─ DESIGN_RECEIPT_V1.md       # V1 构建回执
      ├─ RECEIPT.md                 # Hotfix 校验回执
      └─ README.md                  # 系列说明与完整卡表
```

## 收录系列

| 系列 | 目录 | 字段码 | 卡密区间 | 卡片数 | 详情 |
| :--- | :--- | :--- | :--- | ---: | :--- |
| **灵征龙** / Pendulum Dragon Ruler | `series/lingzhenglong/` | `0x9801`（原创） | `98000107` ~ `98000121` | 15 | [series/lingzhenglong/README.md](series/lingzhenglong/README.md) |
| **方界（唯蛋演化）** / Cubic Vijam Evolution | `series/cubic/` | `0xe3`（官卡字段） | `98000201` ~ `98000212` | 12 | [series/cubic/README.md](series/cubic/README.md) |

## 发布产物（GitHub Release `v1.0.0`，共 4 个 `.ypk` 包）

两个系列均提供两种卡图规格（数据库与 Lua 脚本完全一致，请按客户端二选一安装，**不要同时装同一系列的两个版本**）：

| 包名 | 系列 | 适用客户端 | 卡图规格 | 内含 CDB | 大小 | SHA-256 |
| :--- | :--- | :--- | :--- | :--- | ---: | :--- |
| `lingzhenglong.ypk` | 灵征龙 | MDPro3 1.4.9 | 无边框纯原画 | `lingzhenglong.cdb` | 2,105,511 B | `0AB26BAFD1CA9DF73C455F7511B4E2D1C3D7FC67CA35BA790690756B3CC8FB7E` |
| `lingzhenglong_ygopro.ypk` | 灵征龙 | YGOPro / KoishiPro / YGO-Mobile / MyCard | 带框模具卡面 | `lingzhenglong.cdb` | 3,255,619 B | `1A6089C53105F63EF1BFB955A54F0D618E068B3C01DC0D950A5A885DE6EBF0BF` |
| `cubic.ypk` | 方界 | MDPro3 1.4.9 | 无边框纯原画 | `cubic.cdb` | 1,595,801 B | `AD55BACDEE22432A65A738A9B36E579D081FCA46057F69458D80D77A6CCA78D9` |
| `cubic_ygopro.ypk` | 方界 | YGOPro / KoishiPro / YGO-Mobile / MyCard | 带框模具卡面 | `cubic.cdb` | 2,672,155 B | `F429EBBFB1FA86EC46559C7B4E95FFE10DD8AC284CD72C5EFF7A490EBA1EEEB4` |

> **v1.0.0 修复说明**：`lingzhenglong.ypk` 内部数据库已按 [DIY_RULES.md](docs/DIY_RULES.md) 规范从通用名 `cards.cdb` 重命名为 `lingzhenglong.cdb`，与 `cubic.ypk`（`cubic.cdb`）可安全共存于 MDPro3 `expansions/` 目录，无数据库遮蔽冲突。

## 安装指引

### MDPro3 1.4.9
1. 从 Releases 下载 `lingzhenglong.ypk` 和/或 `cubic.ypk`。
2. 放入 `<MDPro3 安装目录>\expansions\`。
3. 重启 MDPro3（无需修改本体 `cards.cdb` 或存档）；卸载只需删除对应 `.ypk`。

### YGOPro / KoishiPro / YGO-Mobile / MyCard
1. 从 Releases 下载 `lingzhenglong_ygopro.ypk` 和/或 `cubic_ygopro.ypk`。
2. 放入客户端的 `expansions\` 目录。
3. 重启客户端或刷新卡组编辑界面即可使用。

## 许可证说明

本项目采用 **MITNC-1.0（MIT + NO CLAUDE License）**（`SPDX-License-Identifier: LicenseRef-MITNC-1.0`）。注意：该协议为 Source-Available 自定义协议（非 OSI 定义的 Open Source 协议），明确排除 Anthropic, PBC 及其关联方与 Claude 相关系统使用；其余所有开发者与用户均可按协议条款自由使用、修改与分发。

> 本仓库仅包含原创 DIY 卡片设计、脚本与卡图素材，不包含任何官方 `cards.cdb` 或官方卡图。
