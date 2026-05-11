# ============================================================
# 06_full_data_v2.0.R — Xu 2025 复现 | 8周期本地数据加载
# 版本: v2.0
# 数据来源: /Volumes/科研/数据库资料/NHANES/NHANES_basic/
# 目标: 从本地文件直接加载全部8周期(NHANES 1999-2010 + 2015-2018)
# 规避nhanesA在线接口的GLU/GHB缺失问题
# ============================================================

library(tidyverse)
library(haven)
library(survival)

BASE <- "/Volumes/科研/数据库资料/NHANES/NHANES_basic"
WORK <- "/Volumes/寻找研究方向/研究方向01/Xu_2025_shr_mortality_复现"
RAW <- file.path(WORK, "data/raw")
PROC <- file.path(WORK, "data/processed")
setwd(WORK)

# ---- 1. 定义8周期配置 ----
cycles <- list(
  list(yr="1999-2000", suf="", dir_yr="1999-2000"),
  list(yr="2001-2002", suf="_b", dir_yr="2001-2002"),
  list(yr="2003-2004", suf="_c", dir_yr="2003-2004"),
  list(yr="2005-2006", suf="_d", dir_yr="2005-2006"),
  list(yr="2007-2008", suf="_e", dir_yr="2007-2008"),
  list(yr="2009-2010", suf="_f", dir_yr="2009-2010"),
  list(yr="2015-2016", suf="_i", dir_yr="2015-2016"),
  list(yr="2017-2018", suf="_j", dir_yr="2017-2018")
)

# ---- 2. 文件读取辅助函数 ----
read_lab <- function(cycle_dir, filename) {
  path <- file.path(BASE, cycle_dir, "Laboratory", filename)
  if (file.exists(path)) {
    read_xpt(path)
  } else {
    NULL
  }
}

read_demo <- function(cycle_dir, filename) {
  path <- file.path(BASE, cycle_dir, "Demographics", filename)
  if (file.exists(path)) read_xpt(path) else NULL
}

read_exam <- function(cycle_dir, filename) {
  path <- file.path(BASE, cycle_dir, "Examination", filename)
  if (file.exists(path)) read_xpt(path) else NULL
}

read_q <- function(cycle_dir, filename) {
  path <- file.path(BASE, cycle_dir, "Questionnaire", filename)
  if (file.exists(path)) read_xpt(path) else NULL
}

safe_merge <- function(base, new, by="SEQN") {
  if (is.null(new) || nrow(new) == 0) return(base)
  common <- intersect(names(base), names(new))
  common <- setdiff(common, by)
  if (length(common) > 0) new <- new[, !(names(new) %in% common), drop=FALSE]
  merge(base, new, by=by, all.x=TRUE)
}

# ---- 3. 逐周期加载 ----
all_data <- list()

for (cyc in cycles) {
  yr <- cyc$yr
  dir_yr <- cyc$dir_yr
  suf <- cyc$suf
  cat(sprintf("\n===== Loading %s =====\n", yr))
  
  # DEMO
  demo_file <- ifelse(suf == "", "DEMO.XPT", paste0("demo", suf, ".xpt"))
  demo <- read_demo(dir_yr, demo_file)
  if (is.null(demo)) { cat("  DEMO missing, skipping\n"); next }
  cat(sprintf("  DEMO: %d rows\n", nrow(demo)))
  
  # BMX
  bmx_file <- ifelse(suf == "", "bmx.xpt", paste0("bmx", suf, ".xpt"))
  bmx <- read_exam(dir_yr, bmx_file)
  
  # BPX
  bpx_file <- ifelse(suf == "", "bpx.xpt", paste0("bpx", suf, ".xpt"))
  bpx <- read_exam(dir_yr, bpx_file)
  
  # GLU (FPG) — 不同周期文件名不同
  glu <- NULL
  if (yr == "1999-2000") glu <- read_lab(dir_yr, "lab10am.xpt")
  else if (yr %in% c("2001-2002")) glu <- read_lab(dir_yr, "l10am_b.xpt")
  else if (yr %in% c("2003-2004")) glu <- read_lab(dir_yr, "l10am_c.xpt")
  else glu <- read_lab(dir_yr, paste0("glu", suf, ".xpt"))
  
  # GHB (HbA1c)
  ghb <- NULL
  if (yr == "1999-2000") ghb <- read_lab(dir_yr, "lab10.xpt")  # lab10.xpt has LBXGH
  else if (yr %in% c("2001-2002")) {  # search for GHB file
    for (fn in c("l10_2_b.xpt", "l10_b.xpt", paste0("ghb", suf, ".xpt"))) {
      tmp <- read_lab(dir_yr, fn)
      if (!is.null(tmp) && "LBXGH" %in% names(tmp)) { ghb <- tmp; break }
    }
  }
  else if (yr %in% c("2003-2004")) {
    for (fn in c("l10_c.xpt", paste0("ghb", suf, ".xpt"))) {
      tmp <- read_lab(dir_yr, fn)
      if (!is.null(tmp) && "LBXGH" %in% names(tmp)) { ghb <- tmp; break }
    }
  }
  else ghb <- read_lab(dir_yr, paste0("ghb", suf, ".xpt"))
  
  # TRIGLY (TG)
  trigly <- NULL
  if (yr == "1999-2000") trigly <- read_lab(dir_yr, "lab13am.xpt")
  else if (yr == "2001-2002") {
    for (fn in c("l13am_b.xpt", "l13_2_b.xpt")) {
      tmp <- read_lab(dir_yr, fn)
      if (!is.null(tmp) && "LBXTR" %in% names(tmp)) { trigly <- tmp; break }
    }
  }
  else if (yr == "2003-2004") trigly <- read_lab(dir_yr, "l13am_c.xpt")
  else trigly <- read_lab(dir_yr, paste0("trigly", suf, ".xpt"))
  
  # BIOPRO (生化指标 — 2007+)
  biopro <- NULL
  if (yr >= "2005-2006" && yr <= "2009-2010") {
    biopro <- read_lab(dir_yr, paste0("biopro", suf, ".xpt"))
  }
  
  # CRP
  crp <- NULL
  if (yr %in% c("1999-2000")) crp <- read_lab(dir_yr, "lab11.xpt")
  else if (yr == "2001-2002") crp <- read_lab(dir_yr, "l11_b.xpt")
  else if (yr == "2003-2004") crp <- read_lab(dir_yr, "l11_c.xpt")
  else if (yr %in% c("2015-2016", "2017-2018")) {
    hscrp <- read_lab(dir_yr, paste0("hscrp", suf, ".xpt"))
    if (!is.null(hscrp) && "LBXHSCRP" %in% names(hscrp)) {
      names(hscrp)[names(hscrp) == "LBXHSCRP"] <- "LBXCRP"
      crp <- hscrp
    }
  }
  else crp <- read_lab(dir_yr, paste0("crp", suf, ".xpt"))
  
  # CBC (血常规)
  cbc <- NULL
  if (yr == "1999-2000") cbc <- read_lab(dir_yr, "lab18.xpt")
  else if (yr == "2001-2002") {
    for (fn in c("L10_B.xpt", "l10_b.xpt")) {
      tmp <- read_lab(dir_yr, fn)
      if (!is.null(tmp) && "LBXMCV" %in% names(tmp)) { cbc <- tmp; break }
    }
  }
  else if (yr == "2003-2004") cbc <- read_lab(dir_yr, "L13_C.xpt")
  else cbc <- read_lab(dir_yr, paste0("cbc", suf, ".xpt"))
  
  # MCQ
  mcq <- read_q(dir_yr, paste0("mcq", suf, ".xpt"))
  
  # SMQ
  smq <- read_q(dir_yr, paste0("smq", suf, ".xpt"))
  
  # ALQ
  alq <- NULL
  alq_file <- paste0("alq", suf, ".xpt")
  if (file.exists(file.path(BASE, dir_yr, "Questionnaire", alq_file))) {
    alq <- read_q(dir_yr, alq_file)
  }
  
  # 合并该周期所有数据
  merged <- demo
  merged <- safe_merge(merged, bmx)
  merged <- safe_merge(merged, bpx)
  merged <- safe_merge(merged, glu)
  merged <- safe_merge(merged, ghb)
  merged <- safe_merge(merged, trigly)
  merged <- safe_merge(merged, biopro)
  merged <- safe_merge(merged, crp)
  merged <- safe_merge(merged, cbc)
  merged <- safe_merge(merged, mcq)
  merged <- safe_merge(merged, smq)
  merged <- safe_merge(merged, alq)
  
  merged$cycle <- yr
  cat(sprintf("  Merged: %d rows x %d cols\n", nrow(merged), ncol(merged)))
  
  # 保存该周期原始合并数据
  saveRDS(merged, file.path(RAW, paste0("nhanes_full_", gsub("-", "_", yr), ".rds")))
  all_data[[yr]] <- merged
}

# ---- 4. 合并全部8周期 ----
cat("\n===== Merging all 8 cycles =====\n")
# 统一列类型（全部转character避免类型冲突）
all_names <- unique(unlist(lapply(all_data, names)))
cat(sprintf("Total unique columns: %d\n", length(all_names)))

for (i in seq_along(all_data)) {
  missing <- setdiff(all_names, names(all_data[[i]]))
  for (col in missing) all_data[[i]][[col]] <- NA
  all_data[[i]] <- all_data[[i]] %>% mutate(across(everything(), as.character))
}

combined <- bind_rows(all_data)
cat(sprintf("Combined: %d rows x %d cols\n", nrow(combined), ncol(combined)))

# ---- 5. 保存原始合并数据 ----
saveRDS(combined, file.path(PROC, "nhanes_8cycle_combined_raw_v2.0.rds"))
cat("Saved: nhanes_8cycle_combined_raw_v2.0.rds\n")

# ---- 6. 基线统计（快速检查） ----
cat("\n===== Quick baseline check =====\n")
num_cols <- c("RIDAGEYR","RIAGENDR","BMXBMI","LBXGLU","LBXGH")
for (col in intersect(num_cols, names(combined))) {
  vals <- suppressWarnings(as.numeric(combined[[col]]))
  cat(sprintf("  %s: mean=%.2f, N=%d\n", col, mean(vals, na.rm=TRUE), sum(!is.na(vals))))
}

cat("\n===== Script complete =====\n")
cat(sprintf("8周期完整数据已加载并保存\n"))
cat(sprintf("文件位置: %s\n", file.path(PROC, "nhanes_8cycle_combined_raw_v2.0.rds")))
