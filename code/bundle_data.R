# Build bundled datasets from the curated files in ./data.
# Run retrieve_data.R first, so that the source files exist.
library(tidyverse)

# VAR dataset: German real GDP growth and change of the unemployment rate,
# 1991Q2 to 2019Q4
gdp_clv <- readRDS("./data/gdp_clv.rds")
unemp <- readRDS("./data/unemp.rds")

var_df <- inner_join(
  x = gdp_clv,
  y = unemp,
  by = "time"
) |>
  arrange(time) |>
  mutate(
    growth = 100 * (log(gdp_clv) - log(lag(gdp_clv))),
    dunemp = unemp - lag(unemp)
  ) |>
  filter(time >= as.Date("1991-04-01"), time <= as.Date("2019-10-01"))

var_gdp_unemp <- ts(
  cbind(growth = var_df$growth, dunemp = var_df$dunemp),
  start = c(1991, 2),
  frequency = 4
)

# save data
saveRDS(var_gdp_unemp, file = "./data/var_gdp_unemp.rds")

# Cointegration dataset: logarithms of German real private consumption and
# real disposable income of households, 1999Q1 to 2019Q4
cons_clv <- readRDS("./data/cons_clv.rds")
income_real <- readRDS("./data/income_real.rds")

coint_df <- inner_join(
  x = cons_clv,
  y = income_real,
  by = "time"
) |>
  arrange(time) |>
  mutate(
    cons = 100 * log(cons_clv),
    income = 100 * log(income_real)
  ) |>
  filter(time >= as.Date("1999-01-01"), time <= as.Date("2019-10-01"))

coint_cons_income <- ts(
  cbind(cons = coint_df$cons, income = coint_df$income),
  start = c(1999, 1),
  frequency = 4
)

# save data
saveRDS(coint_cons_income, file = "./data/coint_cons_income.rds")
