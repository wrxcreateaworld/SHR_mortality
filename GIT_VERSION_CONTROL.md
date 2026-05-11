# GitHub 版本管理 — 提交与推送说明

> **战略依据**：总体战略——每一次复核与修正，都是一次学习，都需要完整的记录。
>
> **仓库**：https://github.com/wrxcreateaworld/SHR_mortality
> **本地目录**：`/Volumes/寻找研究方向/研究方向02/`

---

## 当前Git状态

| 项目 | 值 |
|:-----|:----|
| 分支 | `main` |
| 已提交 | 2个commit |
| 待推送 | 2个commit |
| 已追踪文件 | 17个 |
| 远程仓库 | `origin → https://github.com/wrxcreateaworld/SHR_mortality.git` |

## 提交历史

```
7fec430 feat: 初始化项目 v2.1 — Xu 2025 复现系统
27d8b9c chore: add .gitignore for NHANES project
```

## 如何推送

由于当前环境无法交互式GitHub认证，请在终端手动执行：

```bash
cd /Volumes/寻找研究方向/研究方向02
git push -u origin main
```

系统会提示输入GitHub凭据。输入用户名和Personal Access Token即可。

如果没有Token，请在 https://github.com/settings/tokens 创建一个（勾选repo权限）。

---

## 版本管理规范（总结）

### commit message 格式

```
<type>: <简短描述>

<详细说明（可选）>

<版本号 + 变化内容>
```

### type 类型

| type | 含义 | 示例 |
|:-----|:-----|:------|
| `feat` | 新功能/新文件 | `feat: 初始化项目 v2.1` |
| `fix` | 修复 | `fix: MCV/LBMCV→LBXMCVSI 变量映射错误` |
| `docs` | 文档更新 | `docs: Step 1 执行报告更新N差距解释` |
| `chore` | 杂项 | `chore: add .gitignore` |
| `version` | 版本更新 | `version: v2.0 → v2.1` |

### 版本号与commit的对应

| 版本 | 对应commit | 变化 |
|:----:|:-----------|:-----|
| v1.0 | （历史，在Git外） | 5周期在线数据 |
| v1.1 | （历史） | safe修复 |
| v1.2 | （历史） | 5周期验证 |
| v1.3-v1.4 | （历史） | Cox趋势+差距报告 |
| **v2.0** | **（Git初始版本）** | **8周期本地加载** |
| **v2.1** | **7fec430** | **变量映射复核+3个修复** |
| v2.2 | 未来 | — |

### .gitignore 规则

已忽略以下文件类型（不提交到GitHub）：
- `*.rds` — R数据文件（太大）
- `*.xpt` — NHANES原始数据
- `*.dat` — 死亡率文件
- `*.csv` — 临时输出
- `__pycache__/` — Python缓存
- `.RData` / `.Rhistory` — R环境文件
- `.DS_Store` — macOS系统文件

**保留跟踪**：
- `.md` 文档文件
- `.R` 脚本文件
- `.pptx` 演示文件（大小适中）
- `.gitignore` 本身
