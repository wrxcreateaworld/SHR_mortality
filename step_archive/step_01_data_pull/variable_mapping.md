# Xu 2025 复现 — 变量映射手册
## 从CDC NHANES原始文件到分析变量的完整映射

### 用途
文献复现时，每步数据处理可依此文档快速定位变量来源与编码方式。

---

## 1. 人口学变量（来源：Demographics/*.xpt）

| 分析变量 | NHANES变量名 | CDC编码/赋值 | 文件来源（按周期） |
|---------|-------------|-------------|------------------|
| SEQN | SEQN | 参与者唯一ID | 所有DEMO文件 |
| Age | RIDAGEYR | 实际年龄（年） | 所有DEMO文件 |
| Gender (Male/Female) | RIAGENDR | 1=Male, 2=Female | 所有DEMO文件 |
| Race | RIDRETH1 | 1=MexAm, 2=OtherHisp, 3=NHWhite, 4=NHBlack, 5=Other | 所有DEMO文件 |
| Education | DMDEDUC2 | 1=<9th, 2=9-11th, 3=HS, 4=SomeCollege, 5=College+ | 所有DEMO文件 |
| Marital | DMDMARTL | 1=Married, 2=Widowed, 3=Divorced, 4=Separated, 5=Never, 6=Living w/partner | 所有DEMO文件 |
| Survey cycle | SDDSRVYR | 1-10 (代表不同周期) | 所有DEMO文件 |
| PSU | SDMVPSU | 初级抽样单元 | 所有DEMO文件 |
| Strata | SDMVSTRA | 分层变量 | 所有DEMO文件 |
| MEC weight | WTMEC2YR | 2年MEC检查权重 | 所有DEMO文件 |

---

## 2. 体格检查变量（来源：Examination/*.xpt）

| 分析变量 | NHANES变量名 | 单位 | 文件 |
|---------|-------------|:----:|:----|
| BMI | BMXBMI | kg/m² | BMX_*.xpt（1999-2004=bmx.xpt, 2005+=bmx_d.xpt等） |
| SBP | BPXSY1-4 / BPXSAR | mmHg | BPX_*.xpt（SBP取第2-4次均值） |
| DBP | BPXDI1-4 / BPXDAR | mmHg | BPX_*.xpt |

---

## 3. 实验室变量

### 3.1 FPG（空腹血糖）

| 周期 | 文件名 | 变量名 | 单位 |
|:----:|:------|:------|:----:|
| 1999-2000 | `lab10am.xpt` | LBXGLU | mg/dL |
| 2001-2002 | `l10am_b.xpt` | LBXGLU | mg/dL |
| 2003-2004 | `l10am_c.xpt` | LBXGLU | mg/dL |
| 2005-2006 | `glu_d.xpt` | LBXGLU | mg/dL |
| 2007-2008 | `glu_e.xpt` | LBXGLU | mg/dL |
| 2009-2010 | `glu_f.xpt` | LBXGLU | mg/dL |
| 2015-2016 | `glu_i.xpt` | LBXGLU | mg/dL |
| 2017-2018 | `glu_j.xpt` | LBXGLU | mg/dL |

**注意**：1999-2004的lab10am/l10am/l10am文件只包含**空腹上午样本**（~1/3参与者），约3,000-3,600人/周期。

### 3.2 HbA1c（糖化血红蛋白）

| 周期 | 文件名 | 变量名 | 单位 |
|:----:|:------|:------|:----:|
| 1999-2000 | `lab10.xpt` | LBXGH | % |
| 2001-2002 | need to find | LBXGH | % |
| 2003-2004 | need to find | LBXGH | % |
| 2005-2006 | `ghb_d.xpt` | LBXGH | % |
| 2007-2008 | `ghb_e.xpt` | LBXGH | % |
| 2009-2010 | `ghb_f.xpt` | LBXGH | % |
| 2015-2016 | `ghb_i.xpt` | LBXGH | % |
| 2017-2018 | `ghb_j.xpt` | LBXGH | % |

### 3.3 血脂

| 变量 | 周期 | 文件名 | 变量名 | 单位 |
|:----|:----:|:------|:------|:----:|
| TG | 1999-2000 | `lab13am.xpt` | LBXTR | mg/dL |
| TG | 2001-2002 | `l13am_b.xpt` / `l13_2_b.xpt` | LBXTR | mg/dL |
| TG | 2003-2004 | `l13am_c.xpt` | LBXTR | mg/dL |
| TG | 2005-2018 | `trigly_{d,e,f,i,j}.xpt` | LBXTR | mg/dL |
| TC | 1999-2006 | `lab13.xpt` / `tchol_{d}.xpt` | LBXTC | mg/dL |
| TC | 2007-2018 | `biopro_{e,f,i,j}.xpt` | LBXSCH | mg/dL |
| HDL | 1999-2006 | `lab13.xpt` / `hdl_{d}.xpt` | LBDHDD / LBDHDL | mg/dL |
| HDL | 2007-2018 | `biopro_{e,f,i,j}.xpt` | LBDHDL | mg/dL |

### 3.4 生化指标（BioAge组件）

| 变量 | 文件名 | 变量名 | 单位 |
|:----|:------|:------|:----:|
| Albumin | biopro_{e,f,i,j}.xpt / lab18.xpt / L10_B.xpt / L13_C.xpt | LBXALB / LBDSALSI | g/dL |
| ALP | biopro_{e,f,i,j}.xpt / lab18.xpt / L10_B.xpt / L13_C.xpt | LBXAP / LBXSAPSI | U/L |
| BUN | biopro_{e,f,i,j}.xpt / lab18.xpt / L10_B.xpt / L13_C.xpt | LBXBU | mg/dL |
| Creatinine | biopro_{e,f,i,j}.xpt / lab18.xpt / L10_B.xpt / L13_C.xpt | LBXSCR | mg/dL |
| CRP | crp_{d,e,f}.xpt / hscrp_{i,j}.xpt / lab11.xpt / L11_B.xpt / L11_C.xpt | LBXCRP (mg/dL) | **注意：不是mg/L!** |
| Glucose | glu_{d,e,f,i,j}.xpt / lab10am.xpt / l10am_{b,c}.xpt | LBXGLU | mg/dL |

### 3.5 血常规（PhenoAge组件）

| 变量 | 文件名 | 变量名 | 单位 |
|:----|:------|:------|:----:|
| MCV | cbc_{d,e,f,i,j}.xpt / lab18.xpt / L10_B.xpt / L13_C.xpt | LBXMCV | fL |
| RDW | 同上 | LBXRDW | % |
| WBC | 同上 | LBXWBCSI | 1000 cells/uL |
| Lymphocyte% | 同上 / pbcd_{i,j}.xpt | LBXLYPCT / LBDLYPCT | % |

---

## 4. 问卷变量

### 4.1 吸烟

| 周期 | 文件名 | 变量名 | 编码 |
|:----:|:------|:------|:----:|
| 1999-2010 | SMQ_{,B,C,D,E,F}.xpt | SMQ020 | 1=Yes, 2=No |
| 2015-2018 | SMQ_{I,J}.xpt | SMQ020 | 1=Yes, 2=No |

### 4.2 饮酒

| 周期 | 文件名 | 变量名 | 编码 |
|:----:|:------|:------|:----:|
| 1999-2010 | ALQ_{,B,C,D,E,F}.xpt | ALQ101 | 1=Yes, 2=No |
| 2015-2018 | ALQ_{I,J}.xpt | ALQ100 | 1=Yes, 2=No |

### 4.3 合并症

| 变量 | 文件名 | 变量名（1999-2010） | 变量名（2015-2018） |
|:----|:------|:-------------------|:-------------------|
| Diabetes (self-report) | MCQ_{,B,C,D,E,F,I,J}.xpt | MCQ160B = 1 | DIQ010 = 1 |
| Diabetes (insulin) | 同上 | MCQ160E = 1 | DIQ050 = 1 |
| Diabetes (pills) | 同上 | MCQ160D = 1 | DIQ070 = 1 |
| CHD | 同上 | MCQ160C = 1 | MCQ160E = 1 |
| Stroke | 同上 | MCQ160F = 1 | MCQ160F = 1 |
| Cancer | 同上 | MCQ220 = 1 | MCQ220 = 1 |

---

## 5. 死亡结局变量（来源：MORT_2019_PUBLIC.dat）

| 分析变量 | 文件偏移量 | 编码 |
|---------|:---------:|:----|
| SEQN | 1-6 | 参与者ID |
| ELIGSTAT | 15 | 1=eligible, 2=ineligible |
| MORTSTAT | 16 | 0=alive, 1=dead |
| PERMTH_INT | 17-21 | YYMM编码（年×100+月）；需解码为月数 |
| UCOD_LEADING | 43-44 | NCHS 113死因分类编码 |
| DIABETES_FLAG | 46 | 0/1 |

### 死亡结局定义（LMF 2019）

| 结局 | 定义 | 编码 |
|:----|:----|:----|
| All-cause mortality | MORTSTAT == 1 | — |
| CVD mortality | UCOD_LEADING in {10,11,12,13,14,5} | 10-14=心脏病, 5=脑血管疾病 |
| Cancer mortality | UCOD_LEADING == 2 | 2=恶性肿瘤 C00-C97 |

---

## 6. 衍生变量计算公式

### SHR（应激性高血糖比率）
```
SHR = FPG(mmol/L) / (1.59 × HbA1c(%) - 2.59)
```
- FPG单位换算：LBXGLU(mg/dL) / 18.01 = mmol/L
- 注意：文献文本写为[...]²是排版错误，实际为线性分母

### KDMAgeAccel / PhenoAgeAccel
使用 `BioAge` R包（Kwon & Belsky 2021, GeroScience），或手动实现残差法：
```
KDMAgeAccel = KDM_BA - chronological age 的线性回归残差
PhenoAgeAccel = PhenoAge - chronological age 的线性回归残差
```

### HOMA-IR
```
HOMA-IR = FPG(mg/dL) × Insulin(μU/mL) / 405
```

### PERMTH_INT解码
```
随访月数 = floor(PERMTH_INT / 100) × 12 + (PERMTH_INT %% 100)
```

---

## 7. 筛选流程（文献 vs 本复现）

| 步骤 | 文献(N=4,253) | 本复现(5周期，N=1,386) | 完整8周期(预期) |
|:----|:-------------:|:---------------------:|:---------------:|
| NHANES总样本 | 81,385 | 50,259 | 81,385 |
| 年龄≥18 | — | 30,166 | — |
| 糖尿病(T2DM) | — | — | — |
| BMI≥30 | — | — | — |
| SHR非缺失 | — | 1,386 | — |
| BioAge非缺失 | — | (需BioAge包) | — |
| 最终分析 | 4,253 | 1,386 | 待8周期合并后估算 |

---

## 8. 本地数据文件路径映射表

| 周期 | DEMO | BMX | BPX | GLU | GHB | TRIGLY | BIOPRO | CRP | CBC | MCQ | SMQ | ALQ |
|:----:|:----:|:---:|:---:|:---:|:---:|:------:|:------:|:---:|:---:|:---:|:---:|:---:|
| 1999-2000 | DEMO.XPT | bmx.xpt | bpx.xpt | lab10am.xpt | lab10.xpt | lab13am.xpt | — | lab11.xpt | lab18.xpt | mcq.xpt | smq.xpt | alq.xpt |
| 2001-2002 | demo_b.xpt | bmx_b.xpt | bpx_b.xpt | l10am_b.xpt | need_find | l13am_b.xpt | — | l11_b.xpt | L10_B.xpt | mcq_b.xpt | smq_b.xpt | alq_b.xpt |
| 2003-2004 | demo_c.xpt | bmx_c.xpt | bpx_c.xpt | l10am_c.xpt | need_find | l13am_c.xpt | — | l11_c.xpt | L13_C.xpt | mcq_c.xpt | smq_c.xpt | alq_c.xpt |
| 2005-2006 | demo_d.xpt | bmx_d.xpt | bpx_d.xpt | glu_d.xpt | ghb_d.xpt | trigly_d.xpt | biopro_d.xpt | crp_d.xpt | cbc_d.xpt | mcq_d.xpt | smq_d.xpt | alq_d.xpt |
| 2007-2008 | demo_e.xpt | bmx_e.xpt | bpx_e.xpt | glu_e.xpt | ghb_e.xpt | trigly_e.xpt | biopro_e.xpt | crp_e.xpt | cbc_e.xpt | mcq_e.xpt | smq_e.xpt | alq_e.xpt |
| 2009-2010 | demo_f.xpt | bmx_f.xpt | bpx_f.xpt | glu_f.xpt | ghb_f.xpt | trigly_f.xpt | biopro_f.xpt | crp_f.xpt | cbc_f.xpt | mcq_f.xpt | smq_f.xpt | alq_f.xpt |
| 2015-2016 | demo_i.xpt | bmx_i.xpt | bpx_i.xpt | glu_i.xpt | ghb_i.xpt | trigly_i.xpt | biopro_i.xpt | hscrp_i.xpt | cbc_i.xpt | mcq_i.xpt | smq_i.xpt | alq_i.xpt |
| 2017-2018 | demo_j.xpt | bmx_j.xpt | bpx_j.xpt | glu_j.xpt | ghb_j.xpt | trigly_j.xpt | biopro_j.xpt | hscrp_j.xpt | cbc_j.xpt | mcq_j.xpt | smq_j.xpt | alq_j.xpt |

**本地基础路径**：`/Volumes/科研/数据库资料/NHANES/NHANES_basic/{周期}/{Demographics|Laboratory|Examination|Questionnaire}/`
