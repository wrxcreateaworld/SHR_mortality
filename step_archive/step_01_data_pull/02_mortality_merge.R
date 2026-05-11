# ============================================================
# 07_clean_v2.0.R — Xu 2025 复现 | 8周期全数据清洗
# 版本: v2.0 (使用本地8周期数据,variable_mapping.md为蓝图)
# 继承03b_data_prep_v1.2.R已验证的safe_num/safe_fct逻辑
# ============================================================

library(tidyverse)
library(haven)
library(survey)
library(survival)

WORK <- "/Volumes/寻找研究方向/研究方向01/Xu_2025_shr_mortality_复现"
PROC <- file.path(WORK, "data/processed")
setwd(WORK)

# ---- 1. 加载8周期合并原始数据 ----
combined <- readRDS(file.path(PROC, "nhanes_8cycle_combined_raw_v2.0.rds"))
cat(sprintf("Loaded: %d rows x %d cols\n", nrow(combined), ncol(combined)))

# ---- 2. safe_num / safe_fct（继承v1.2已验证逻辑）----
safe_num <- function(df, col) {
  if (!col %in% names(df)) return(rep(NA_real_, nrow(df)))
  vals <- df[[col]]
  if (is.numeric(vals)) return(vals)
  if (inherits(vals, "labelled")) {
    vals <- haven::zap_labels(vals)
    if (is.numeric(vals)) return(vals)
  }
  result <- suppressWarnings(as.numeric(vals))
  if (all(is.na(result))) {
    result <- suppressWarnings(as.numeric(as.character(vals)))
  }
  return(result)
}

safe_fct <- function(df, col, labels, values) {
  if (!col %in% names(df)) return(rep(NA_character_, nrow(df)))
  vals <- df[[col]]
  if (inherits(vals, "labelled")) vals <- haven::zap_labels(vals)
  if (is.factor(vals)) {
    lvls <- levels(vals)
    lvls_num <- suppressWarnings(as.numeric(lvls))
    if (any(!is.na(lvls_num))) {
      vals <- as.numeric(levels(vals))[vals]
    } else {
      out <- rep(NA_character_, length(vals))
      char_vals <- as.character(vals)
      for (i in seq_along(labels)) {
        out[char_vals == labels[i]] <- labels[i]
      }
      return(out)
    }
  }
  out <- rep(NA_character_, length(vals))
  for (i in seq_along(values)) {
    out[!is.na(vals) & vals == values[i]] <- labels[i]
  }
  out
}

# ---- 3. 提取关键变量 ----
cat("\nExtracting key variables...\n")
d <- combined

# 数值转回
d$age <- safe_num(d, "RIDAGEYR")
d$gender <- safe_fct(d, "RIAGENDR", c("Male","Female"), c(1,2))
d$male <- ifelse(d$gender == "Male", 1, 0)
d$race_raw <- safe_num(d, "RIDRETH1")
d$race4 <- case_when(
  d$race_raw == 1 ~ "Mexican American",
  d$race_raw == 3 ~ "Non-Hispanic White",
  d$race_raw == 4 ~ "Non-Hispanic Black",
  TRUE ~ "Other"
)
d$edu_raw <- safe_num(d, "DMDEDUC2")
d$education <- case_when(
  d$edu_raw %in% c(1,2,3) ~ "High school or less",
  d$edu_raw == 4 ~ "Some college",
  d$edu_raw == 5 ~ "College graduate or above",
  TRUE ~ NA_character_
)
d$marital_raw <- safe_num(d, "DMDMARTL")
d$marital <- case_when(
  d$marital_raw %in% c(1,6) ~ "Married/cohabiting",
  d$marital_raw %in% c(2,3,4) ~ "Widowed/divorced/separated",
  d$marital_raw == 5 ~ "Never married",
  TRUE ~ NA_character_
)

# 体格
d$bmi <- safe_num(d, "BMXBMI")
d$obese <- as.numeric(!is.na(d$bmi) & d$bmi >= 30)

# 实验室
d$fpg_mgdl <- safe_num(d, "LBXGLU")
d$fpg_mmolL <- d$fpg_mgdl / 18.01
d$hba1c <- safe_num(d, "LBXGH")
d$tg_mgdl <- safe_num(d, "LBXTR")

# TC
d$tc_mgdl <- safe_num(d, "LBXTC")
if (all(is.na(d$tc_mgdl))) d$tc_mgdl <- safe_num(d, "LBXSCH")

# HDL
d$hdl_mgdl <- safe_num(d, "LBDHDD")
if (all(is.na(d$hdl_mgdl))) d$hdl_mgdl <- safe_num(d, "LBDHDL")

d$creat_mgdl <- safe_num(d, "LBXSCR")
d$uric_acid <- safe_num(d, "LBXUR")
if (all(is.na(d$uric_acid))) d$uric_acid <- safe_num(d, "LBXSUA")
d$albumin_gdl <- safe_num(d, "LBXALB")
if (all(is.na(d$albumin_gdl))) d$albumin_gdl <- safe_num(d, "LBDSALSI")
d$alp_ul <- safe_num(d, "LBXAP")
if (all(is.na(d$alp_ul))) d$alp_ul <- safe_num(d, "LBXSAPSI")
d$crp_mgdL <- safe_num(d, "LBXCRP")
d$bun_mgdl <- safe_num(d, "LBXBU")
d$mcv_fl <- safe_num(d, "LBXMCV")
d$rdw_pct <- safe_num(d, "LBXRDW")
d$wbc_1000 <- safe_num(d, "LBXWBCSI")
d$lymph_pct <- safe_num(d, "LBXLYPCT")
if (all(is.na(d$lymph_pct))) d$lymph_pct <- safe_num(d, "LBDLYPCT")
d$insulin_uU <- safe_num(d, "LBXIN")

# SBP
sbp_cols <- grep("BPXSY[2-4]$", names(d), value=TRUE)
if (length(sbp_cols) >= 2) {
  sbp_vals <- d[, sbp_cols] %>% mutate(across(everything(), ~ suppressWarnings(as.numeric(as.character(.)))))
  d$sbp <- rowMeans(sbp_vals, na.rm=TRUE)
}

# 吸烟/饮酒
d$smoke_raw <- safe_num(d, "SMQ020")
d$smoke <- ifelse(d$smoke_raw == 1, "Yes", ifelse(d$smoke_raw == 2, "No", NA_character_))
d$alcohol_raw <- safe_num(d, "ALQ101")
d$alcohol <- ifelse(d$alcohol_raw == 1, "Yes", ifelse(d$alcohol_raw == 2, "No", NA_character_))

# 合并症
d$chd <- as.numeric(safe_num(d, "MCQ160C") == 1 | safe_num(d, "MCQ160E") == 1)
d$stroke <- as.numeric(safe_num(d, "MCQ160F") == 1)
d$cancer <- as.numeric(safe_num(d, "MCQ220") == 1)
d$diabetes_self <- as.numeric(safe_num(d, "MCQ160B") == 1 | safe_num(d, "DIQ010") == 1)
d$diabetes_insulin <- as.numeric(safe_num(d, "MCQ160E") == 1 | safe_num(d, "DIQ050") == 1)
d$diabetes_pill <- as.numeric(safe_num(d, "MCQ160D") == 1 | safe_num(d, "DIQ070") == 1)

# Survey权重
d$wtmec2yr <- safe_num(d, "WTMEC2YR")
d$SDDSRVYR <- safe_num(d, "SDDSRVYR")
d$SDMVPSU <- safe_num(d, "SDMVPSU")
d$SDMVSTRA <- safe_num(d, "SDMVSTRA")

# ---- 4. 衍生变量 ----
cat("Computing derived variables...\n")
d$shr <- d$fpg_mmolL / (1.59 * d$hba1c - 2.59)
d$homa_ir <- d$fpg_mgdl * d$insulin_uU / 405

# 糖尿病定义
d$diabetes <- as.numeric(
  (!is.na(d$diabetes_self) & d$diabetes_self == 1) |
  (!is.na(d$diabetes_insulin) & d$diabetes_insulin == 1) |
  (!is.na(d$diabetes_pill) & d$diabetes_pill == 1) |
  (!is.na(d$fpg_mgdl) & d$fpg_mgdl >= 126) |
  (!is.na(d$hba1c) & d$hba1c >= 6.5)
)
d$diabesity <- as.numeric(d$diabetes == 1 & d$obese == 1)

# PSU/Strata
d$SDDSRVYR[is.na(d$SDDSRVYR)] <- 4
d$SDMVPSU[is.na(d$SDMVPSU)] <- 1
d$SDMVSTRA[is.na(d$SDMVSTRA)] <- 1
d$PSU_ID <- paste0(d$SDDSRVYR, "_", d$SDMVPSU)

# ---- 5. 合并死亡率 ----
cat("Merging mortality...\n")
parse_mort <- function(fp) {
  lines <- readLines(fp)
  pv <- function(x) { x <- trimws(x); ifelse(x %in% c(".","..","...",""), NA, suppressWarnings(as.numeric(x))) }
  n <- length(lines)
  data.frame(
    SEQN = as.numeric(sapply(lines, function(l) trimws(substr(l,1,6)))),
    MORTSTAT = as.numeric(sapply(lines, function(l) pv(substr(l,16,16)))),
    PERMTH_INT = as.numeric(sapply(lines, function(l) pv(substr(l,17,21)))),
    UCOD_LEADING = as.numeric(sapply(lines, function(l) pv(substr(l,43,44)))),
    stringsAsFactors = FALSE
  )
}
mort_dir <- "/Volumes/科研/数据库资料/NHANES/NHANES生存数据"
mort_files <- list(
  "1999-2000"=file.path(mort_dir,"NHANES_1999_2000_MORT_2019_PUBLIC.dat"),
  "2001-2002"=file.path(mort_dir,"NHANES_2001_2002_MORT_2019_PUBLIC.dat"),
  "2003-2004"=file.path(mort_dir,"NHANES_2003_2004_MORT_2019_PUBLIC.dat"),
  "2005-2006"=file.path(mort_dir,"NHANES_2005_2006_MORT_2019_PUBLIC.dat"),
  "2007-2008"=file.path(mort_dir,"NHANES_2007_2008_MORT_2019_PUBLIC.dat"),
  "2009-2010"=file.path(mort_dir,"NHANES_2009_2010_MORT_2019_PUBLIC.dat"),
  "2015-2016"=file.path(mort_dir,"NHANES_2015_2016_MORT_2019_PUBLIC.dat"),
  "2017-2018"=file.path(mort_dir,"NHANES_2017_2018_MORT_2019_PUBLIC.dat")
)
all_mort <- bind_rows(lapply(mort_files, parse_mort))
all_mort$SEQN <- as.character(all_mort$SEQN)
d$SEQN <- as.character(d$SEQN)
d <- left_join(d, all_mort, by="SEQN")

# 解码随访时间
d$surv_months <- floor(d$PERMTH_INT / 100) * 12 + (d$PERMTH_INT %% 100)
d$surv_years <- d$surv_months / 12
d$death_allcause <- as.numeric(d$MORTSTAT == 1)

# 补全存活者随访时间
cycle_max <- c("1999-2000"=20,"2001-2002"=18,"2003-2004"=16,
               "2005-2006"=14,"2007-2008"=12,"2009-2010"=10,
               "2015-2016"=4,"2017-2018"=2)
for (cyc in names(cycle_max)) {
  idx <- which(d$cycle == cyc & is.na(d$surv_years))
  d$surv_years[idx] <- cycle_max[cyc]
}

# ---- 6. 筛选diabesity ----
diab <- subset(d, age >= 18 & diabesity == 1 & !is.na(shr) & !is.na(surv_years))
cat(sprintf("\nDiabesity + SHR non-missing: %d\n", nrow(diab)))
cat(sprintf("All-cause deaths: %d (%.1f%%)\n", 
    sum(diab$death_allcause, na.rm=TRUE), 100*mean(diab$death_allcause == 1, na.rm=TRUE)))
cat(sprintf("SHR mean: %.3f\n", mean(diab$shr, na.rm=TRUE)))

# ---- 7. 保存 ----
saveRDS(diab, file.path(PROC, "diabesity_8cycle_v2.0.rds"))
saveRDS(d, file.path(PROC, "nhanes_8cycle_clean_v2.0.rds"))
cat("Saved: diabesity_8cycle_v2.0.rds\n")
cat("===== DONE =====\n")
