# Time Series Course Data

This repository contains curated teaching datasets for the time-series
econometrics course. The files are derived from the sources documented below.

The data have been downloaded, filtered, reformatted, and saved as `.rds`
files by the course author. The transformations include selecting Germany and
the relevant variables (for GDP, two units and seasonal adjustments, and the
implicit price deflator), removing
missing observations, deflating household disposable income with the
consumption deflator, averaging the monthly unemployment rate within
quarters, bundling GDP growth and the change of the unemployment rate into
one time series object, bundling the logarithms of consumption and household
income into one time series object, and converting the
DWD temperature file into a two-column time-series dataset. These files are
not the original source files and should be cited together with their original
sources.

## Sources and reuse conditions

### German GDP and consumption

Source dataset: Eurostat, `namq_10_gdp`, *GDP and main components (output,
expenditure and income)*:

<https://ec.europa.eu/eurostat/databrowser/view/namq_10_gdp/>

Four series are retrieved for Germany (`DE`):

- `gdp.rds` (accessed 16 September 2026): gross domestic product (`B1GQ`),
  current prices in million euro (`CP_MEUR`), seasonally and calendar
  unadjusted (`NSA`).
- `gdp_clv.rds` (accessed 31 October 2026): gross domestic product (`B1GQ`),
  chain-linked volumes, reference year 2010, in million euro (`CLV10_MEUR`),
  seasonally and calendar adjusted (`SCA`). This is real GDP, i.e. adjusted
  for price changes.
- `gdp_deflator.rds` (accessed 3 December 2026): gross domestic product
  (`B1GQ`), implicit price deflator with 2010 = 100 (`PD10_EUR`), seasonally
  and calendar adjusted (`SCA`). This is the price index that links nominal
  and real GDP.
- `cons_clv.rds` (accessed 1 November 2026): final consumption expenditure of
  households and non-profit institutions serving households (`P31_S14_S15`),
  chain-linked volumes, reference year 2010, in million euro (`CLV10_MEUR`),
  seasonally and calendar adjusted (`SCA`). This is real private consumption.

Eurostat authorises reuse of its statistical data for commercial and
non-commercial purposes provided that the source is acknowledged. Eurostat’s
reuse policy also requires modifications to the data to be stated clearly.
These curated files are therefore redistributed under the applicable Eurostat /
European Commission reuse policy, with the transformations described above.

### German real household disposable income

`income_real.rds` (accessed 28 November 2026) is a derived series: real gross
disposable income of households and non-profit institutions serving
households in Germany, quarterly from 1999Q1, in million euro at 2010 prices.
It is computed from two Eurostat series, both for Germany (`DE`) and
seasonally and calendar adjusted (`SCA`):

- Nominal income: Eurostat, `nasq_10_nf_tr`, gross disposable income (`B6G`)
  of households and non-profit institutions serving households (`S14_S15`),
  current prices in million euro (`CP_MEUR`), received (`RECV`):

  <https://ec.europa.eu/eurostat/databrowser/view/nasq_10_nf_tr/>

- Consumption deflator: Eurostat, `namq_10_gdp`, final consumption expenditure
  of households and non-profit institutions serving households
  (`P31_S14_S15`), implicit price deflator with 2010 = 100 (`PD10_EUR`):

  <https://ec.europa.eu/eurostat/databrowser/view/namq_10_gdp/>

The transformation is

    income_real = 100 * nominal income / consumption deflator

for the quarters in which both series are available. The result is in the
same unit as real private consumption in `cons_clv.rds`. The two source series
themselves are not stored in this repository.

The Eurostat reuse policy described above applies; the deflating is a
modification of the source data.

### Harmonised consumer prices

Source dataset: Eurostat, `prc_hicp_minr`, *Harmonised index of consumer prices
(HICP) – ECOICOP ver. 2 – indices and rates of change, monthly data*, accessed
16 September 2026:

<https://ec.europa.eu/eurostat/databrowser/view/prc_hicp_minr/>

The retrieved series is Germany (`DE`), all-items HICP (`TOTAL`), index
(`I15`, 2015=100).

Eurostat authorises reuse of its statistical data for commercial and
non-commercial purposes provided that the source is acknowledged, and asks
that modifications be identified clearly. This curated file is redistributed
under the applicable Eurostat / European Commission reuse policy, with the
transformations described above.

This is the current monthly HICP dataset using the ECOICOP version 2
classification. Eurostat introduced ECOICOP version 2 in 2026 and provides
the complete time series under this new classification.

### German unemployment rate

Source dataset: Eurostat, `une_rt_m`, monthly unemployment by sex and age,
accessed 3 December 2026:

<https://ec.europa.eu/eurostat/databrowser/view/une_rt_m/>

The retrieved series is Germany (`DE`), unemployment rate in percent of the
population in the labour force (`PC_ACT`), both sexes (`T`), all ages
(`TOTAL`), seasonally adjusted (`SA`), monthly from January 1991.

The curated file `unemp.rds` contains quarterly averages of the monthly rate,
from 1991Q1. The date is the first day of the quarter. Quarters with fewer
than three monthly observations are dropped.

The Eurostat reuse policy described above applies; the averaging is a
modification of the source data.

### German GDP growth and unemployment (bundled)

`var_gdp_unemp.rds` is a derived dataset, built by `code/bundle_data.R` from
`gdp_clv.rds` and `unemp.rds`, which are documented above. It is a quarterly
R time series object (`ts`) from 1991Q2 to 2019Q4 with two columns:

- `growth`: quarterly growth rate of real GDP in percent, computed as
  100 times the first difference of the logarithm of `gdp_clv`.
- `dunemp`: quarterly change of the unemployment rate in percentage points,
  computed as the first difference of `unemp`.

The Eurostat reuse policy described above applies; the growth rate, the
difference and the selection of the sample are modifications of the source
data.

### German consumption and household income (bundled)

`coint_cons_income.rds` is a derived dataset, built by `code/bundle_data.R`
from `cons_clv.rds` and `income_real.rds`, which are documented above. It is a
quarterly R time series object (`ts`) from 1999Q1 to 2019Q4 with two columns:

- `cons`: 100 times the logarithm of real private consumption (`cons_clv`).
- `income`: 100 times the logarithm of real household disposable income
  (`income_real`).

The Eurostat reuse policy described above applies; the logarithms and the
selection of the sample are modifications of the source data.

### German annual temperature

Source dataset: Deutscher Wetterdienst (DWD), Climate Data Center, *Annual
regional averages of air temperature (annual mean) in °C (2 m above ground)*,
Germany, accessed 16 September 2026:

<https://opendata.dwd.de/climate_environment/CDC/regional_averages_DE/annual/air_temperature_mean/regional_averages_tm_year.txt>

The accompanying dataset description is available at:

<https://opendata.dwd.de/climate_environment/CDC/regional_averages_DE/annual/air_temperature_mean/DESCRIPTION_regional_averages_DE_annual_air_temperature_mean_en.pdf>

The original file contains annual regional averages for German federal states
and combinations of states, as well as the Germany-wide series. The curated
file retains the year and `Deutschland` columns and converts the year to an R
`Date` representing 1 January of that year.

The DWD CDC OpenData terms apply the Creative Commons Attribution 4.0
International licence (CC BY 4.0). This curated file is redistributed under
CC BY 4.0, with attribution to DWD and with the transformations described
above.

### Egyptian exports

Source dataset: World Bank, World Development Indicators, *Exports of goods
and services (% of GDP)*, indicator `NE.EXP.GNFS.ZS`, accessed 24 November
2026 (last updated by the source on 11 November 2026):

<https://data.worldbank.org/indicator/NE.EXP.GNFS.ZS?locations=EG>

The retrieved series is Egypt (`EGY`), annual, 1960–2025. The curated file
`exports_egy.rds` retains the year and the value, removes missing
observations, and converts the year to an R `Date` representing 1 January of
that year.

The World Bank lists this indicator under the Creative Commons Attribution 4.0
International licence (CC BY 4.0). This curated file is redistributed under
CC BY 4.0, with attribution to the World Bank and with the transformations
described above.

## Attribution

When using these files, please retain the relevant source attribution and
licence information above. Eurostat’s recommended citation for a customised
dataset is the dataset datacode link and access date. The DWD dataset should be
cited by its title, version where available, and access date. The World Bank
dataset should be cited by its title, indicator code, and access date.
