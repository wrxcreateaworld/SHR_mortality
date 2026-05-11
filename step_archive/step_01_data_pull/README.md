# Step 01 数据拉取 + 死亡率合并

**当前版本**：v2.1（2026-05-09复核更新）
**前序版本**：v2.0 → v2.1（修正3个变量名映射错误）

## 目标
从本地NHANES_basic加载1999-2018共8周期原始XPT，合并LMF死亡率。
总样本：N=81,385 ✅

## 脚本清单
| 文件 | 原始位置 | 功能 |
|:-----|:---------|:------|
| `01_data_pull.R` | scripts/06_full_data_v2.0.R（220行） | 8周期XPT加载+合并 |
| `02_mortality_merge.R` | scripts/07_clean_v2.0.R（229行） | 死亡率解析+合并+筛选 |
| `variable_mapping.md` | scripts/variable_mapping.md | 跨周期变量映射手册 |

## 输出数据
| 文件 | 路径 | 大小 |
|:-----|:-----|:----:|
| nhanes_8cycle_combined_raw_v2.0.rds | ../Xu_2025_shr_mortality_复现/data/processed/ | 21,044 KB |
| nhanes_8cycle_clean_v2.0.rds | 同上 | 23,978 KB |
| diabesity_8cycle_v2.0.rds | 同上 | 633 KB |

## v2.1 更新：发现的变量映射错误
| 变量 | 错误名 | 正确名 | 状态 |
|:-----|:-------|:-------|:----:|
| MCV | LBXMCV | LBXMCVSI | ❌ 需在Step 2修复 |
| HDL | LBDHDD/LBDHDL | LBDHDDSI | ❌ 需在Step 2修复 |
| BUN | LBXBU | LBXSBU | ❌ 需在Step 2修复 |

## 已知差距
- N=1,848 vs 文献4,253：因FPG仅空腹亚组~30%有值
- DIQ系列变量未找到：2015+周期需确认替代变量
