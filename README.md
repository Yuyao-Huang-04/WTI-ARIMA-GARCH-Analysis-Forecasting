# WTI Crude Oil Return and Volatility Analysis and Forecasting Using an ARIMA-GARCH Model

This project analyzes WTI crude oil prices, models daily log returns, estimates conditional volatility, and evaluates out-of-sample forecasts using an ARIMA-GARCH framework in R.

## Overview

The workflow uses WTI price data from 2010-2019 for model estimation and 2020 data for forecast evaluation. The original price series is non-stationary, while its log-return series is stationary. The final specification is an ARMA(1,0)-GARCH(1,1) model, equivalent to an ARIMA(1,0,0)-GARCH(1,1) model for the return series.

The 2020 evaluation uses fixed model parameters and rolling one-step-ahead forecasts. Each day's realized return updates the residual and conditional variance used to forecast the following trading day, avoiding look-ahead bias.

## Main Results

- Price-level ADF test: the WTI price series is non-stationary (`p = 0.4933`).
- Log-return ADF test: the return series is stationary (`p < 0.01`).
- Selected mean model: ARMA(1,0).
- Selected volatility model: GARCH(1,1), preferred by both AIC and BIC among the tested GARCH candidates.
- GARCH persistence: `alpha1 + beta1 = 0.9917201`, below one but highly persistent.
- Standardized-residual Ljung-Box and ARCH-LM tests find no significant remaining autocorrelation or ARCH effects at the tested lags.
- 2020 rolling forecasts: 252 trading-day observations.
- 95% forecast-interval coverage: 93.25%.
- Mean absolute error: 3.904696 percentage points.
- Root mean squared error: 7.700156 percentage points.

The negative WTI price recorded on 2020-04-20 is treated as missing and replaced by linear interpolation before log returns are calculated.

## Project Structure

| Directory | Contents |
| --- | --- |
| `00_data` | Training CSV and test Excel workbook |
| `00_script` | Complete R analysis script |
| `01_price_plot` | WTI price time-series plot |
| `02_price_level_adf` | Price-level ADF test |
| `03_log_return_adf` | Log returns and stationarity test |
| `04_acf_pacf` | ACF/PACF plot, values, and significant lags |
| `05_arma_aic_bic` | Manual ARMA model comparison |
| `06_auto_arima` | `auto.arima` validation |
| `07_arma_residual_ljung_box` | ARMA coefficient and residual checks |
| `08_arma_arch_lm` | ARCH-LM tests on ARMA residuals |
| `09_garch_model_comparison` | GARCH candidate estimates and AIC/BIC comparison |
| `10_garch11_parameter_diagnostics` | Convergence, significance, and persistence checks |
| `11_garch11_residual_diagnostics` | Standardized-residual diagnostic tests |
| `12_garch11_30day_forecast` | 30-trading-day forecast outputs |
| `13_2020_rolling_forecast` | 2020 rolling forecast comparison and visualization |

## Forecast Visualization

![WTI 2020 rolling forecast](13_2020_rolling_forecast/garch11_rolling_2020_forecast_vs_actual.png)

## Requirements

- R 4.4 or later
- `ggplot2`
- `tseries`
- `forecast`
- `rugarch`
- `readxl`

## Reproduction

Run the complete workflow from the project root:

```powershell
& "D:\R\R-4.4.2\bin\Rscript.exe" "00_script\plot_wti_price.R"
```

The script creates the numbered output directories when necessary and writes every result to its corresponding analysis step.

## Notes

- Returns and conditional volatility are modeled in percentage units.
- In the GARCH notation used in this project, `p` is the ARCH order and `q` is the GARCH order.
- Model innovations are assumed to follow a normal distribution.

