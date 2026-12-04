# install.packages("eurostat")
# install.packages("tidyverse")
# install.packages("worldbank")
library(eurostat)
library(tidyverse)
library(worldbank)

# download GDP data
gdp <- get_eurostat(
  id = "namq_10_gdp",
  filters = list(
    unit = "CP_MEUR",
    geo = "DE",
    na_item = "B1GQ",
    s_adj = "NSA"
  )
) |> 
  select(time, values) |> 
  rename(gdp = values) |> 
  drop_na()

gdp_clv <- get_eurostat(
  id = "namq_10_gdp",
  filters = list(
    unit = "CLV10_MEUR",
    geo = "DE",
    na_item = "B1GQ",
    s_adj = "SCA"
  )
) |> 
  select(time, values) |> 
  rename(gdp_clv = values) |>
  drop_na()

gdp_deflator <- get_eurostat(
  id = "namq_10_gdp",
  filters = list(
    unit = "PD10_EUR",
    geo = "DE",
    na_item = "B1GQ",
    s_adj = "SCA"
  )
) |>
  select(time, values) |>
  rename(gdp_deflator = values) |>
  drop_na()

cons_clv <- get_eurostat(
  id = "namq_10_gdp",
  filters = list(
    unit = "CLV10_MEUR",
    geo = "DE",
    na_item = "P31_S14_S15",
    s_adj = "SCA"
  )
) |> 
  select(time, values) |> 
  rename(cons_clv = values) |> 
  drop_na()

cons_deflator <- get_eurostat(
  id = "namq_10_gdp",
  filters = list(
    unit = "PD10_EUR",
    geo = "DE",
    na_item = "P31_S14_S15",
    s_adj = "SCA"
  )
) |> 
  select(time, values) |> 
  rename(cons_deflator = values) |> 
  drop_na()

income <- get_eurostat(
  id = "nasq_10_nf_tr",
  filters = list(
    unit = "CP_MEUR",
    geo = "DE",
    s_adj = "SCA",
    na_item = "B6G",
    direct = "RECV",
    sector = "S14_S15"
  )
) |> 
  select(time, values) |> 
  rename(income = values) |> 
  drop_na()

income_real <- inner_join(
  x = cons_deflator,
  y = income,
  by = "time"
) |> 
  mutate(income_real = income / cons_deflator * 100) |> 
  select(time, income_real)

# download hicp
hicp <- get_eurostat(
  id = "prc_hicp_minr",
  filters = list(
    unit = "I15",
    geo = "DE",
    coicop18 = "TOTAL"
  )
) |> 
  select(time, values) |> 
  rename(hicp = values) |>
  drop_na()

# download monthly unemployment rate and average within quarters
unemp <- get_eurostat(
  id = "une_rt_m",
  filters = list(
    unit = "PC_ACT",
    geo = "DE",
    s_adj = "SA",
    sex = "T",
    age = "TOTAL"
  )
) |>
  select(time, values) |>
  rename(unemp = values) |>
  drop_na() |>
  mutate(time = floor_date(time, unit = "quarter")) |>
  group_by(time) |>
  filter(n() == 3) |>
  summarise(unemp = mean(unemp))

# donwload temperature data
link <- "https://opendata.dwd.de/climate_environment/CDC/regional_averages_DE/annual/air_temperature_mean/regional_averages_tm_year.txt"
temp <- read_delim(
  file = link,
  delim = ";",
  escape_double = FALSE,
  trim_ws = TRUE, 
  skip = 1
) |> 
  select(`Jahr...1`, "Deutschland") |> 
  mutate(year = as.Date(paste0(`Jahr...1`, "-01-01"))) |> 
  rename(temperature = Deutschland) |> 
  select(year, temperature)

# download Egyptian exports of goods and services (% of GDP) from the World Bank
exports_egy <- wb_data(
  indicator = "NE.EXP.GNFS.ZS",
  country = "EG"
) |>
  as_tibble() |>
  select(date, value) |>
  drop_na() |>
  arrange(date) |>
  mutate(year = as.Date(paste0(date, "-01-01"))) |>
  rename(exports = value) |>
  select(year, exports)

# save data
saveRDS(gdp, file = "./data/gdp.rds")
saveRDS(gdp_clv, file = "./data/gdp_clv.rds")
saveRDS(gdp_deflator, file = "./data/gdp_deflator.rds")
saveRDS(cons_clv, file = "./data/cons_clv.rds")
saveRDS(income_real, file = "./data/income_real.rds")
saveRDS(hicp, file = "./data/hicp.rds")
saveRDS(unemp, file = "./data/unemp.rds")
saveRDS(temp, file = "./data/temp.rds")
saveRDS(exports_egy, file = "./data/exports_egy.rds")



