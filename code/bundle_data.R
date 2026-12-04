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
