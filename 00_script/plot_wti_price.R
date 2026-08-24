library(ggplot2)

if (basename(getwd()) == "00_script") {
  setwd("..")
}

data_directory <- "00_data"
script_output_directory <- "00_script"
price_plot_directory <- "01_price_plot"
price_adf_directory <- "02_price_level_adf"
log_return_directory <- "03_log_return_adf"
acf_pacf_directory <- "04_acf_pacf"
arma_comparison_directory <- "05_arma_aic_bic"
auto_arima_directory <- "06_auto_arima"
arma_ljung_box_directory <- "07_arma_residual_ljung_box"
arma_arch_lm_directory <- "08_arma_arch_lm"
garch_comparison_directory <- "09_garch_model_comparison"
garch_parameter_directory <- "10_garch11_parameter_diagnostics"
garch_residual_directory <- "11_garch11_residual_diagnostics"
garch_forecast_directory <- "12_garch11_30day_forecast"
rolling_forecast_directory <- "13_2020_rolling_forecast"

project_subdirectories <- c(
  data_directory,
  script_output_directory,
  price_plot_directory,
  price_adf_directory,
  log_return_directory,
  acf_pacf_directory,
  arma_comparison_directory,
  auto_arima_directory,
  arma_ljung_box_directory,
  arma_arch_lm_directory,
  garch_comparison_directory,
  garch_parameter_directory,
  garch_residual_directory,
  garch_forecast_directory,
  rolling_forecast_directory
)
for (directory_path in project_subdirectories) {
  if (!dir.exists(directory_path)) {
    dir.create(directory_path, recursive = TRUE)
  }
}

# One-time migration for results created before the step folders existed.
# Subsequent runs skip these moves because the legacy root files are absent.
legacy_file_locations <- c(
  "WTI_ARIMA_GARCH_ready_2010_2019.csv" = data_directory,
  "WTI_ARIMA_GARCH_test.xlsx" = data_directory,
  "wti_price_time_plot.png" = price_plot_directory,
  "adf_test_price_level.txt" = price_adf_directory,
  "wti_log_returns.csv" = log_return_directory,
  "adf_test_log_returns.txt" = log_return_directory,
  "wti_log_returns_acf_pacf.png" = acf_pacf_directory,
  "wti_log_returns_acf_pacf_values.csv" = acf_pacf_directory,
  "acf_pacf_significant_lags.txt" = acf_pacf_directory,
  "arma_aic_bic_comparison.csv" = arma_comparison_directory,
  "arma_aic_bic_comparison.txt" = arma_comparison_directory,
  "auto_arima_validation.csv" = auto_arima_directory,
  "auto_arima_validation.txt" = auto_arima_directory,
  "selected_arma_coefficients.csv" = arma_ljung_box_directory,
  "selected_arma_ljung_box_results.csv" = arma_ljung_box_directory,
  "selected_arma_ljung_box_report.txt" = arma_ljung_box_directory,
  "arma10_arch_lm_results.csv" = arma_arch_lm_directory,
  "arma10_arch_lm_report.txt" = arma_arch_lm_directory,
  "arma10_garch_aic_bic_comparison.csv" = garch_comparison_directory,
  "arma10_garch_candidate_parameters.csv" = garch_comparison_directory,
  "arma10_garch_aic_bic_report.txt" = garch_comparison_directory,
  "arma10_garch_candidate_fits.rds" = garch_comparison_directory,
  "arma10_garch11_parameter_significance.csv" = garch_parameter_directory,
  "arma10_garch11_convergence_persistence.csv" = garch_parameter_directory,
  "arma10_garch11_diagnostics_report.txt" = garch_parameter_directory,
  "garch11_standardized_residual_ljung_box.csv" = garch_residual_directory,
  "garch11_standardized_residual_arch_lm.csv" = garch_residual_directory,
  "garch11_standardized_residual_diagnostics.txt" = garch_residual_directory,
  "arma10_garch11_30day_forecast.csv" = garch_forecast_directory,
  "arma10_garch11_30day_forecast.png" = garch_forecast_directory,
  "arma10_garch11_30day_forecast_report.txt" = garch_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual.csv" = rolling_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual.png" = rolling_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual_report.txt" = rolling_forecast_directory
)
for (legacy_file in names(legacy_file_locations)) {
  if (file.exists(legacy_file)) {
    migrated_file <- file.path(
      legacy_file_locations[[legacy_file]],
      legacy_file
    )
    if (file.exists(migrated_file)) {
      stop("Refusing to overwrite existing migrated file: ", migrated_file)
    }
    if (!file.rename(legacy_file, migrated_file)) {
      stop("Could not move legacy file: ", legacy_file)
    }
  }
}
if (file.exists(".Rhistory") && file.info(".Rhistory")$size == 0) {
  unlink(".Rhistory")
}

input_file <- file.path(
  data_directory,
  "WTI_ARIMA_GARCH_ready_2010_2019.csv"
)
output_file <- file.path(price_plot_directory, "wti_price_time_plot.png")
adf_output_file <- file.path(price_adf_directory, "adf_test_price_level.txt")
log_return_output_file <- file.path(log_return_directory, "wti_log_returns.csv")
log_return_adf_output_file <- file.path(
  log_return_directory,
  "adf_test_log_returns.txt"
)
acf_pacf_output_file <- file.path(acf_pacf_directory, "wti_log_returns_acf_pacf.png")
acf_pacf_values_file <- file.path(acf_pacf_directory, "wti_log_returns_acf_pacf_values.csv")
acf_pacf_report_file <- file.path(acf_pacf_directory, "acf_pacf_significant_lags.txt")
arma_comparison_file <- file.path(arma_comparison_directory, "arma_aic_bic_comparison.csv")
arma_comparison_report_file <- file.path(arma_comparison_directory, "arma_aic_bic_comparison.txt")
auto_arima_comparison_file <- file.path(auto_arima_directory, "auto_arima_validation.csv")
auto_arima_report_file <- file.path(auto_arima_directory, "auto_arima_validation.txt")
selected_arma_coefficients_file <- file.path(
  arma_ljung_box_directory,
  "selected_arma_coefficients.csv"
)
ljung_box_results_file <- file.path(
  arma_ljung_box_directory,
  "selected_arma_ljung_box_results.csv"
)
ljung_box_report_file <- file.path(
  arma_ljung_box_directory,
  "selected_arma_ljung_box_report.txt"
)
arch_lm_results_file <- file.path(arma_arch_lm_directory, "arma10_arch_lm_results.csv")
arch_lm_report_file <- file.path(arma_arch_lm_directory, "arma10_arch_lm_report.txt")
garch_comparison_file <- file.path(
  garch_comparison_directory,
  "arma10_garch_aic_bic_comparison.csv"
)
garch_parameters_file <- file.path(
  garch_comparison_directory,
  "arma10_garch_candidate_parameters.csv"
)
garch_comparison_report_file <- file.path(
  garch_comparison_directory,
  "arma10_garch_aic_bic_report.txt"
)
garch_fits_file <- file.path(
  garch_comparison_directory,
  "arma10_garch_candidate_fits.rds"
)
garch11_significance_file <- file.path(
  garch_parameter_directory,
  "arma10_garch11_parameter_significance.csv"
)
garch11_diagnostics_file <- file.path(
  garch_parameter_directory,
  "arma10_garch11_convergence_persistence.csv"
)
garch11_diagnostics_report_file <- file.path(
  garch_parameter_directory,
  "arma10_garch11_diagnostics_report.txt"
)
garch11_std_residual_ljung_box_file <- file.path(
  garch_residual_directory,
  "garch11_standardized_residual_ljung_box.csv"
)
garch11_std_residual_arch_lm_file <- file.path(
  garch_residual_directory,
  "garch11_standardized_residual_arch_lm.csv"
)
garch11_residual_diagnostics_report_file <- file.path(
  garch_residual_directory,
  "garch11_standardized_residual_diagnostics.txt"
)
garch11_forecast_file <- file.path(
  garch_forecast_directory,
  "arma10_garch11_30day_forecast.csv"
)
garch11_forecast_plot_file <- file.path(
  garch_forecast_directory,
  "arma10_garch11_30day_forecast.png"
)
garch11_forecast_report_file <- file.path(
  garch_forecast_directory,
  "arma10_garch11_30day_forecast_report.txt"
)
test_workbook_file <- file.path(data_directory, "WTI_ARIMA_GARCH_test.xlsx")
forecast_actual_comparison_file <- file.path(
  rolling_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual.csv"
)
forecast_actual_plot_file <- file.path(
  rolling_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual.png"
)
forecast_actual_report_file <- file.path(
  rolling_forecast_directory,
  "garch11_rolling_2020_forecast_vs_actual_report.txt"
)
correlation_lag_max <- 30
forecast_horizon <- 30

wti_data <- read.csv(
  input_file,
  fileEncoding = "UTF-8-BOM",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

names(wti_data)[1] <- sub("^\\ufeff", "", names(wti_data)[1])
wti_data$date <- as.Date(wti_data$date, format = "%Y/%m/%d")
wti_data$wti_price_usd <- as.numeric(wti_data$wti_price_usd)

stopifnot(
  !anyNA(wti_data$date),
  !anyNA(wti_data$wti_price_usd)
)

price_plot <- ggplot(wti_data, aes(x = date, y = wti_price_usd)) +
  geom_line(linewidth = 0.55, colour = "#2C6E9B") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(
    title = "WTI Crude Oil Price (2010-2019)",
    x = "Date",
    y = "Price (USD per barrel)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

ggsave(
  filename = output_file,
  plot = price_plot,
  width = 11,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)

message("Saved plot to: ", normalizePath(output_file))

# Augmented Dickey-Fuller test for the price-level series.
# H0: the series has a unit root and is non-stationary.
# H1: the series is stationary.
adf_result <- tseries::adf.test(
  wti_data$wti_price_usd,
  alternative = "stationary"
)

adf_conclusion <- if (adf_result$p.value < 0.05) {
  "Reject H0 at the 5% level: the price-level series is stationary."
} else {
  "Do not reject H0 at the 5% level: the price-level series is non-stationary."
}

adf_report <- c(
  "ADF test for WTI price-level series",
  "===================================",
  capture.output(print(adf_result)),
  paste0("Conclusion: ", adf_conclusion)
)

writeLines(adf_report, con = adf_output_file, useBytes = TRUE)
cat(paste(adf_report, collapse = "\n"), "\n")
message("Saved ADF result to: ", normalizePath(adf_output_file))

# First log difference: r_t = log(P_t) - log(P_{t-1}).
log_return_data <- data.frame(
  date = wti_data$date[-1],
  log_return = diff(log(wti_data$wti_price_usd))
)

stopifnot(!anyNA(log_return_data$log_return))

write.csv(
  log_return_data,
  file = log_return_output_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# ADF test for the log-return series.
log_return_adf_result <- tseries::adf.test(
  log_return_data$log_return,
  alternative = "stationary"
)

log_return_adf_conclusion <- if (log_return_adf_result$p.value < 0.05) {
  "Reject H0 at the 5% level: the log-return series is stationary."
} else {
  "Do not reject H0 at the 5% level: the log-return series is non-stationary."
}

log_return_adf_report <- c(
  "ADF test for WTI log-return series",
  "==================================",
  capture.output(print(log_return_adf_result)),
  "Note: tseries reports 0.01 when the actual p-value is below 0.01.",
  paste0("Conclusion: ", log_return_adf_conclusion)
)

writeLines(
  log_return_adf_report,
  con = log_return_adf_output_file,
  useBytes = TRUE
)
cat(paste(log_return_adf_report, collapse = "\n"), "\n")
message("Saved log returns to: ", normalizePath(log_return_output_file))
message(
  "Saved log-return ADF result to: ",
  normalizePath(log_return_adf_output_file)
)

# ACF and PACF of log returns for preliminary ARMA order identification.
acf_result <- stats::acf(
  log_return_data$log_return,
  lag.max = correlation_lag_max,
  plot = FALSE
)
pacf_result <- stats::pacf(
  log_return_data$log_return,
  lag.max = correlation_lag_max,
  plot = FALSE
)

correlation_data <- rbind(
  data.frame(
    type = "ACF",
    lag = seq_len(correlation_lag_max),
    correlation = as.numeric(acf_result$acf)[-1]
  ),
  data.frame(
    type = "PACF",
    lag = seq_len(correlation_lag_max),
    correlation = as.numeric(pacf_result$acf)
  )
)

confidence_bound <- 1.96 / sqrt(nrow(log_return_data))
correlation_data$significant <-
  abs(correlation_data$correlation) > confidence_bound

write.csv(
  correlation_data,
  file = acf_pacf_values_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

acf_pacf_plot <- ggplot(
  correlation_data,
  aes(x = lag, y = correlation)
) +
  geom_hline(yintercept = 0, linewidth = 0.35, colour = "grey35") +
  geom_hline(
    yintercept = c(-confidence_bound, confidence_bound),
    linetype = "dashed",
    linewidth = 0.45,
    colour = "#B54747"
  ) +
  geom_segment(
    aes(xend = lag, y = 0, yend = correlation),
    linewidth = 0.6,
    colour = "#2C6E9B"
  ) +
  geom_point(size = 1.6, colour = "#2C6E9B") +
  facet_wrap(~type, ncol = 2) +
  scale_x_continuous(breaks = seq(0, correlation_lag_max, by = 5)) +
  labs(
    title = "ACF and PACF of WTI Log Returns",
    subtitle = "Dashed lines show approximate 95% confidence bounds",
    x = "Lag",
    y = "Correlation"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5),
    strip.text = element_text(face = "bold"),
    panel.grid.minor = element_blank()
  )

ggsave(
  filename = acf_pacf_output_file,
  plot = acf_pacf_plot,
  width = 12,
  height = 5.8,
  units = "in",
  dpi = 300,
  bg = "white"
)

significant_lags <- subset(correlation_data, significant)
acf_significant <- significant_lags$lag[significant_lags$type == "ACF"]
pacf_significant <- significant_lags$lag[significant_lags$type == "PACF"]

acf_pacf_report <- c(
  "ACF/PACF significant lags for WTI log returns",
  "==============================================",
  paste0("Observations: ", nrow(log_return_data)),
  paste0("Maximum lag: ", correlation_lag_max),
  paste0("Approximate 95% confidence bound: +/-", round(confidence_bound, 6)),
  paste0("Significant ACF lags: ", paste(acf_significant, collapse = ", ")),
  paste0("Significant PACF lags: ", paste(pacf_significant, collapse = ", ")),
  "Note: ACF/PACF suggests candidate orders; compare candidate ARMA models using AIC/BIC and residual diagnostics."
)

writeLines(acf_pacf_report, con = acf_pacf_report_file, useBytes = TRUE)
cat(paste(acf_pacf_report, collapse = "\n"), "\n")
message("Saved ACF/PACF plot to: ", normalizePath(acf_pacf_output_file))
message("Saved ACF/PACF values to: ", normalizePath(acf_pacf_values_file))
message("Saved ACF/PACF report to: ", normalizePath(acf_pacf_report_file))

# Compare candidate ARMA(p, q) mean models using maximum likelihood.
arma_candidates <- data.frame(
  p = c(0, 1, 0, 1, 2, 0, 2, 1),
  q = c(0, 0, 1, 1, 0, 2, 1, 2)
)

arma_fits <- lapply(seq_len(nrow(arma_candidates)), function(i) {
  stats::arima(
    log_return_data$log_return,
    order = c(arma_candidates$p[i], 0, arma_candidates$q[i]),
    include.mean = TRUE,
    method = "ML"
  )
})

arma_comparison <- data.frame(
  model = sprintf(
    "ARMA(%d,%d)",
    arma_candidates$p,
    arma_candidates$q
  ),
  p = arma_candidates$p,
  q = arma_candidates$q,
  log_likelihood = vapply(
    arma_fits,
    function(model) as.numeric(stats::logLik(model)),
    numeric(1)
  ),
  AIC = vapply(arma_fits, stats::AIC, numeric(1)),
  BIC = vapply(arma_fits, stats::BIC, numeric(1))
)

arma_comparison$delta_AIC <-
  arma_comparison$AIC - min(arma_comparison$AIC)
arma_comparison$delta_BIC <-
  arma_comparison$BIC - min(arma_comparison$BIC)
arma_comparison$AIC_rank <- rank(arma_comparison$AIC, ties.method = "min")
arma_comparison$BIC_rank <- rank(arma_comparison$BIC, ties.method = "min")
arma_comparison <- arma_comparison[order(arma_comparison$AIC), ]
row.names(arma_comparison) <- NULL

write.csv(
  arma_comparison,
  file = arma_comparison_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

best_aic_model <- arma_comparison$model[which.min(arma_comparison$AIC)]
best_bic_model <- arma_comparison$model[which.min(arma_comparison$BIC)]

arma_comparison_report <- c(
  "ARMA model comparison for WTI log returns",
  "=========================================",
  "Estimation method: maximum likelihood (ML)",
  "All models include a mean term.",
  "Lower AIC/BIC indicates a preferred model.",
  "",
  capture.output(
    print(
      arma_comparison,
      row.names = FALSE,
      digits = 6
    )
  ),
  "",
  paste0("Best model by AIC: ", best_aic_model),
  paste0("Best model by BIC: ", best_bic_model)
)

writeLines(
  arma_comparison_report,
  con = arma_comparison_report_file,
  useBytes = TRUE
)
cat(paste(arma_comparison_report, collapse = "\n"), "\n")
message("Saved ARMA comparison to: ", normalizePath(arma_comparison_file))
message(
  "Saved ARMA comparison report to: ",
  normalizePath(arma_comparison_report_file)
)

# Use exhaustive auto.arima searches to validate the manual ARMA comparison.
auto_arima_criteria <- c("aic", "aicc", "bic")

auto_arima_fits <- lapply(auto_arima_criteria, function(criterion) {
  forecast::auto.arima(
    log_return_data$log_return,
    d = 0,
    max.p = 5,
    max.q = 5,
    max.order = 10,
    seasonal = FALSE,
    stationary = TRUE,
    ic = criterion,
    stepwise = FALSE,
    approximation = FALSE,
    allowmean = TRUE,
    allowdrift = FALSE,
    trace = FALSE
  )
})

auto_arima_orders <- lapply(auto_arima_fits, forecast::arimaorder)

auto_arima_comparison <- data.frame(
  selection_criterion = toupper(auto_arima_criteria),
  model = vapply(
    auto_arima_orders,
    function(order) sprintf("ARMA(%d,%d)", order["p"], order["q"]),
    character(1)
  ),
  p = vapply(auto_arima_orders, function(order) order["p"], numeric(1)),
  q = vapply(auto_arima_orders, function(order) order["q"], numeric(1)),
  log_likelihood = vapply(
    auto_arima_fits,
    function(model) as.numeric(stats::logLik(model)),
    numeric(1)
  ),
  AIC = vapply(auto_arima_fits, stats::AIC, numeric(1)),
  AICc = vapply(auto_arima_fits, function(model) model$aicc, numeric(1)),
  BIC = vapply(auto_arima_fits, stats::BIC, numeric(1))
)

write.csv(
  auto_arima_comparison,
  file = auto_arima_comparison_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

auto_arima_report <- c(
  "auto.arima validation for WTI log returns",
  "==========================================",
  "Search settings: d=0, non-seasonal, p/q=0..5, exact exhaustive search.",
  "A mean term was permitted; drift was disabled.",
  "",
  capture.output(
    print(
      auto_arima_comparison,
      row.names = FALSE,
      digits = 7
    )
  ),
  "",
  paste0(
    "AIC-selected model: ",
    auto_arima_comparison$model[
      auto_arima_comparison$selection_criterion == "AIC"
    ]
  ),
  paste0(
    "AICc-selected model: ",
    auto_arima_comparison$model[
      auto_arima_comparison$selection_criterion == "AICC"
    ]
  ),
  paste0(
    "BIC-selected model: ",
    auto_arima_comparison$model[
      auto_arima_comparison$selection_criterion == "BIC"
    ]
  )
)

writeLines(auto_arima_report, con = auto_arima_report_file, useBytes = TRUE)
cat(paste(auto_arima_report, collapse = "\n"), "\n")
message(
  "Saved auto.arima validation to: ",
  normalizePath(auto_arima_comparison_file)
)
message(
  "Saved auto.arima report to: ",
  normalizePath(auto_arima_report_file)
)

# Fit selected ARMA models and test residual serial correlation.
selected_arma_orders <- data.frame(
  model = c("ARMA(1,0)", "ARMA(0,0)", "ARMA(3,2)"),
  p = c(1, 0, 3),
  q = c(0, 0, 2)
)
ljung_box_lags <- c(10, 20, 30)

selected_arma_fits <- lapply(seq_len(nrow(selected_arma_orders)), function(i) {
  stats::arima(
    log_return_data$log_return,
    order = c(selected_arma_orders$p[i], 0, selected_arma_orders$q[i]),
    include.mean = TRUE,
    method = "ML"
  )
})
names(selected_arma_fits) <- selected_arma_orders$model

selected_arma_coefficients <- do.call(
  rbind,
  lapply(seq_along(selected_arma_fits), function(i) {
    model_fit <- selected_arma_fits[[i]]
    standard_errors <- sqrt(diag(model_fit$var.coef))
    z_statistics <- model_fit$coef / standard_errors

    data.frame(
      model = selected_arma_orders$model[i],
      parameter = names(model_fit$coef),
      estimate = as.numeric(model_fit$coef),
      standard_error = as.numeric(standard_errors),
      z_statistic = as.numeric(z_statistics),
      p_value = 2 * stats::pnorm(-abs(z_statistics)),
      row.names = NULL
    )
  })
)

write.csv(
  selected_arma_coefficients,
  file = selected_arma_coefficients_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

ljung_box_results <- do.call(
  rbind,
  lapply(seq_along(selected_arma_fits), function(i) {
    model_fit <- selected_arma_fits[[i]]
    model_residuals <- stats::na.omit(stats::residuals(model_fit))
    model_fit_df <- selected_arma_orders$p[i] + selected_arma_orders$q[i]

    do.call(
      rbind,
      lapply(ljung_box_lags, function(test_lag) {
        test_result <- stats::Box.test(
          model_residuals,
          lag = test_lag,
          type = "Ljung-Box",
          fitdf = model_fit_df
        )

        data.frame(
          model = selected_arma_orders$model[i],
          lag = test_lag,
          fitdf = model_fit_df,
          statistic = as.numeric(test_result$statistic),
          test_df = as.numeric(test_result$parameter),
          p_value = test_result$p.value,
          residual_white_noise = test_result$p.value >= 0.05,
          row.names = NULL
        )
      })
    )
  })
)

write.csv(
  ljung_box_results,
  file = ljung_box_results_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

selected_model_fit_metrics <- data.frame(
  model = selected_arma_orders$model,
  log_likelihood = vapply(
    selected_arma_fits,
    function(model) as.numeric(stats::logLik(model)),
    numeric(1)
  ),
  AIC = vapply(selected_arma_fits, stats::AIC, numeric(1)),
  BIC = vapply(selected_arma_fits, stats::BIC, numeric(1))
)

ljung_box_report <- c(
  "Selected ARMA residual Ljung-Box tests",
  "=======================================",
  "Estimation method: maximum likelihood (ML); all models include a mean term.",
  "H0: residual autocorrelations through the specified lag are jointly zero.",
  "The Ljung-Box degrees of freedom are adjusted by p+q.",
  "",
  "Model fit metrics:",
  capture.output(
    print(selected_model_fit_metrics, row.names = FALSE, digits = 7)
  ),
  "",
  "Ljung-Box results:",
  capture.output(print(ljung_box_results, row.names = FALSE, digits = 7))
)

writeLines(ljung_box_report, con = ljung_box_report_file, useBytes = TRUE)
cat(paste(ljung_box_report, collapse = "\n"), "\n")
message(
  "Saved selected ARMA coefficients to: ",
  normalizePath(selected_arma_coefficients_file)
)
message(
  "Saved Ljung-Box results to: ",
  normalizePath(ljung_box_results_file)
)
message(
  "Saved Ljung-Box report to: ",
  normalizePath(ljung_box_report_file)
)

# Final mean model: ARMA(1,0). Test its residuals for ARCH effects.
# H0: there are no ARCH effects through the specified lag.
final_mean_model <- "ARMA(1,0)"
arch_lm_lags <- c(5, 10, 15, 20)
arma10_residuals <- stats::na.omit(
  stats::residuals(selected_arma_fits[[final_mean_model]])
)

arch_lm_test <- function(residuals, lags) {
  squared_residuals <- as.numeric(residuals)^2
  auxiliary_data <- embed(squared_residuals, lags + 1)
  response <- auxiliary_data[, 1]
  lagged_squared_residuals <- auxiliary_data[, -1, drop = FALSE]
  auxiliary_model <- stats::lm(response ~ lagged_squared_residuals)
  r_squared <- summary(auxiliary_model)$r.squared
  lm_statistic <- length(response) * r_squared

  data.frame(
    lag = lags,
    observations = length(response),
    LM_statistic = lm_statistic,
    df = lags,
    p_value = stats::pchisq(
      lm_statistic,
      df = lags,
      lower.tail = FALSE
    ),
    ARCH_effect = stats::pchisq(
      lm_statistic,
      df = lags,
      lower.tail = FALSE
    ) < 0.05
  )
}

arch_lm_results <- do.call(
  rbind,
  lapply(arch_lm_lags, function(test_lag) {
    arch_lm_test(arma10_residuals, test_lag)
  })
)

write.csv(
  arch_lm_results,
  file = arch_lm_results_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

arch_lm_report <- c(
  "ARCH-LM tests for ARMA(1,0) residuals",
  "====================================",
  "H0: there are no ARCH effects through the specified lag.",
  "H1: ARCH effects are present.",
  "The LM statistic is n * R-squared from the auxiliary regression of squared residuals on their lags.",
  "",
  capture.output(print(arch_lm_results, row.names = FALSE, digits = 7)),
  "",
  if (all(arch_lm_results$ARCH_effect)) {
    "Conclusion: Reject H0 at every tested lag; strong ARCH effects are present, supporting GARCH modeling."
  } else {
    "Conclusion: ARCH effects are not consistently significant across all tested lags."
  }
)

writeLines(arch_lm_report, con = arch_lm_report_file, useBytes = TRUE)
cat(paste(arch_lm_report, collapse = "\n"), "\n")
message("Saved ARCH-LM results to: ", normalizePath(arch_lm_results_file))
message("Saved ARCH-LM report to: ", normalizePath(arch_lm_report_file))

# Compare ARMA(1,0)-GARCH(p,q) variance models.
# Project convention: p is the ARCH order and q is the GARCH order.
garch_candidates <- data.frame(
  p_ARCH = c(1, 2, 1, 1, 2, 2),
  q_GARCH = c(0, 0, 1, 2, 1, 2)
)
garch_candidates$model <- sprintf(
  "ARMA(1,0)-GARCH(%d,%d)",
  garch_candidates$p_ARCH,
  garch_candidates$q_GARCH
)

# Percentage log returns improve numerical conditioning. This scaling adds the
# same likelihood constant to every candidate and therefore does not change
# their AIC/BIC ranking.
garch_return_series <- 100 * log_return_data$log_return

garch_fits <- lapply(seq_len(nrow(garch_candidates)), function(i) {
  model_specification <- rugarch::ugarchspec(
    variance.model = list(
      model = "sGARCH",
      garchOrder = c(
        garch_candidates$p_ARCH[i],
        garch_candidates$q_GARCH[i]
      )
    ),
    mean.model = list(
      armaOrder = c(1, 0),
      include.mean = TRUE
    ),
    distribution.model = "norm"
  )

  rugarch::ugarchfit(
    spec = model_specification,
    data = garch_return_series,
    solver = "hybrid",
    fit.control = list(stationarity = 1, scale = 0)
  )
})
names(garch_fits) <- garch_candidates$model

saveRDS(garch_fits, file = garch_fits_file)

garch_comparison <- do.call(
  rbind,
  lapply(seq_along(garch_fits), function(i) {
    model_fit <- garch_fits[[i]]
    log_likelihood <- as.numeric(rugarch::likelihood(model_fit))
    parameter_count <- length(model_fit@fit$coef)
    observation_count <- length(garch_return_series)

    data.frame(
      model = garch_candidates$model[i],
      p_ARCH = garch_candidates$p_ARCH[i],
      q_GARCH = garch_candidates$q_GARCH[i],
      convergence = model_fit@fit$convergence,
      parameters = parameter_count,
      log_likelihood = log_likelihood,
      AIC = -2 * log_likelihood + 2 * parameter_count,
      BIC = -2 * log_likelihood + log(observation_count) * parameter_count,
      row.names = NULL
    )
  })
)

garch_comparison$delta_AIC <-
  garch_comparison$AIC - min(garch_comparison$AIC)
garch_comparison$delta_BIC <-
  garch_comparison$BIC - min(garch_comparison$BIC)
garch_comparison$AIC_rank <- rank(garch_comparison$AIC, ties.method = "min")
garch_comparison$BIC_rank <- rank(garch_comparison$BIC, ties.method = "min")
garch_comparison <- garch_comparison[order(garch_comparison$AIC), ]
row.names(garch_comparison) <- NULL

write.csv(
  garch_comparison,
  file = garch_comparison_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

garch_parameters <- do.call(
  rbind,
  lapply(seq_along(garch_fits), function(i) {
    robust_matrix <- garch_fits[[i]]@fit$robust.matcoef

    data.frame(
      model = garch_candidates$model[i],
      parameter = row.names(robust_matrix),
      estimate = robust_matrix[, 1],
      robust_standard_error = robust_matrix[, 2],
      robust_t_statistic = robust_matrix[, 3],
      robust_p_value = robust_matrix[, 4],
      row.names = NULL
    )
  })
)

write.csv(
  garch_parameters,
  file = garch_parameters_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

best_garch_aic <- garch_comparison$model[which.min(garch_comparison$AIC)]
best_garch_bic <- garch_comparison$model[which.min(garch_comparison$BIC)]

garch_comparison_report <- c(
  "ARMA(1,0)-GARCH model comparison",
  "================================",
  "Convention: p = ARCH order; q = GARCH order.",
  "Innovation distribution: normal.",
  "Estimation: joint maximum likelihood using rugarch with the hybrid solver.",
  "Input scale: percentage log returns.",
  "AIC and BIC below are standard full-sample information criteria; lower is preferred.",
  "",
  capture.output(print(garch_comparison, row.names = FALSE, digits = 7)),
  "",
  paste0("Best model by AIC: ", best_garch_aic),
  paste0("Best model by BIC: ", best_garch_bic)
)

writeLines(
  garch_comparison_report,
  con = garch_comparison_report_file,
  useBytes = TRUE
)
cat(paste(garch_comparison_report, collapse = "\n"), "\n")
message("Saved GARCH comparison to: ", normalizePath(garch_comparison_file))
message("Saved GARCH parameters to: ", normalizePath(garch_parameters_file))
message("Saved GARCH report to: ", normalizePath(garch_comparison_report_file))
message("Saved fitted GARCH models to: ", normalizePath(garch_fits_file))

# Diagnose convergence, robust parameter significance, and volatility
# persistence for the selected ARMA(1,0)-GARCH(1,1) model.
selected_garch_model <- "ARMA(1,0)-GARCH(1,1)"
selected_garch_fit <- garch_fits[[selected_garch_model]]
selected_robust_matrix <- selected_garch_fit@fit$robust.matcoef

garch11_significance <- data.frame(
  parameter = row.names(selected_robust_matrix),
  estimate = selected_robust_matrix[, 1],
  robust_standard_error = selected_robust_matrix[, 2],
  robust_t_statistic = selected_robust_matrix[, 3],
  robust_p_value = selected_robust_matrix[, 4],
  significant_5pct = selected_robust_matrix[, 4] < 0.05,
  row.names = NULL
)

write.csv(
  garch11_significance,
  file = garch11_significance_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

garch11_estimates <- setNames(
  selected_garch_fit@fit$coef,
  names(selected_garch_fit@fit$coef)
)
arch_parameters <- garch11_estimates[grep("^alpha", names(garch11_estimates))]
garch_parameters <- garch11_estimates[grep("^beta", names(garch11_estimates))]
volatility_persistence <- sum(arch_parameters) + sum(garch_parameters)
covariance_stationary <- volatility_persistence < 1
shock_half_life <- if (
  volatility_persistence > 0 && volatility_persistence < 1
) {
  log(0.5) / log(volatility_persistence)
} else {
  NA_real_
}
long_run_variance <- if (covariance_stationary) {
  garch11_estimates["omega"] / (1 - volatility_persistence)
} else {
  NA_real_
}
long_run_daily_volatility <- sqrt(long_run_variance)

garch11_diagnostics <- data.frame(
  model = selected_garch_model,
  convergence_code = selected_garch_fit@fit$convergence,
  converged = selected_garch_fit@fit$convergence == 0,
  finite_robust_standard_errors = all(
    is.finite(garch11_significance$robust_standard_error)
  ),
  omega_positive = garch11_estimates["omega"] > 0,
  ARCH_parameters_nonnegative = all(arch_parameters >= 0),
  GARCH_parameters_nonnegative = all(garch_parameters >= 0),
  persistence_alpha_plus_beta = volatility_persistence,
  covariance_stationary = covariance_stationary,
  shock_half_life_trading_days = shock_half_life,
  long_run_variance_percent_squared = long_run_variance,
  long_run_daily_volatility_percent = long_run_daily_volatility,
  row.names = NULL
)

write.csv(
  garch11_diagnostics,
  file = garch11_diagnostics_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

garch11_diagnostics_report <- c(
  "ARMA(1,0)-GARCH(1,1) convergence and persistence diagnostics",
  "============================================================",
  "Parameter inference uses robust standard errors.",
  "Returns were modeled in percentage units.",
  "",
  "Robust parameter significance:",
  capture.output(print(garch11_significance, row.names = FALSE, digits = 7)),
  "",
  "Convergence and persistence:",
  capture.output(print(garch11_diagnostics, row.names = FALSE, digits = 7)),
  "",
  paste0(
    "Conclusion: convergence code = ",
    selected_garch_fit@fit$convergence,
    "; alpha1 + beta1 = ",
    round(volatility_persistence, 6),
    "; covariance stationary = ",
    covariance_stationary,
    "; shock half-life = ",
    round(shock_half_life, 2),
    " trading days."
  )
)

writeLines(
  garch11_diagnostics_report,
  con = garch11_diagnostics_report_file,
  useBytes = TRUE
)
cat(paste(garch11_diagnostics_report, collapse = "\n"), "\n")
message(
  "Saved GARCH(1,1) parameter significance to: ",
  normalizePath(garch11_significance_file)
)
message(
  "Saved GARCH(1,1) diagnostics to: ",
  normalizePath(garch11_diagnostics_file)
)
message(
  "Saved GARCH(1,1) diagnostic report to: ",
  normalizePath(garch11_diagnostics_report_file)
)

# Diagnose the selected GARCH model using standardized residuals.
standardized_residuals <- stats::na.omit(
  as.numeric(selected_garch_fit@fit$z)
)
standardized_residual_ljung_box_lags <- c(10, 20, 30)

standardized_residual_ljung_box <- do.call(
  rbind,
  lapply(standardized_residual_ljung_box_lags, function(test_lag) {
    test_result <- stats::Box.test(
      standardized_residuals,
      lag = test_lag,
      type = "Ljung-Box",
      fitdf = 1
    )

    data.frame(
      lag = test_lag,
      ARMA_fitdf = 1,
      statistic = as.numeric(test_result$statistic),
      test_df = as.numeric(test_result$parameter),
      p_value = test_result$p.value,
      no_residual_autocorrelation = test_result$p.value >= 0.05,
      row.names = NULL
    )
  })
)

write.csv(
  standardized_residual_ljung_box,
  file = garch11_std_residual_ljung_box_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# Reuse the standard LM auxiliary regression on standardized residuals.
standardized_residual_arch_lm_lags <- c(5, 10, 15, 20)
standardized_residual_arch_lm <- do.call(
  rbind,
  lapply(standardized_residual_arch_lm_lags, function(test_lag) {
    arch_lm_test(standardized_residuals, test_lag)
  })
)
names(standardized_residual_arch_lm)[
  names(standardized_residual_arch_lm) == "ARCH_effect"
] <- "remaining_ARCH_effect"

write.csv(
  standardized_residual_arch_lm,
  file = garch11_std_residual_arch_lm_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

garch11_residual_diagnostics_report <- c(
  "ARMA(1,0)-GARCH(1,1) standardized residual diagnostics",
  "======================================================",
  "Ljung-Box H0: standardized residuals have no autocorrelation through the specified lag.",
  "The Ljung-Box degrees of freedom are adjusted for the ARMA(1,0) mean model.",
  "ARCH-LM H0: squared standardized residuals have no remaining ARCH effects through the specified lag.",
  "",
  "Standardized residual Ljung-Box tests:",
  capture.output(
    print(standardized_residual_ljung_box, row.names = FALSE, digits = 7)
  ),
  "",
  "Standardized residual ARCH-LM tests:",
  capture.output(
    print(standardized_residual_arch_lm, row.names = FALSE, digits = 7)
  ),
  "",
  if (
    all(standardized_residual_ljung_box$no_residual_autocorrelation) &&
      !any(standardized_residual_arch_lm$remaining_ARCH_effect)
  ) {
    "Conclusion: no significant standardized-residual autocorrelation or remaining ARCH effects were detected."
  } else {
    "Conclusion: at least one residual diagnostic remains significant and requires further model refinement."
  }
)

writeLines(
  garch11_residual_diagnostics_report,
  con = garch11_residual_diagnostics_report_file,
  useBytes = TRUE
)
cat(paste(garch11_residual_diagnostics_report, collapse = "\n"), "\n")
message(
  "Saved standardized-residual Ljung-Box results to: ",
  normalizePath(garch11_std_residual_ljung_box_file)
)
message(
  "Saved standardized-residual ARCH-LM results to: ",
  normalizePath(garch11_std_residual_arch_lm_file)
)
message(
  "Saved standardized-residual diagnostic report to: ",
  normalizePath(garch11_residual_diagnostics_report_file)
)

# Forecast the conditional mean and volatility for the next 30 trading days.
garch11_forecast <- rugarch::ugarchforecast(
  selected_garch_fit,
  n.ahead = forecast_horizon
)

forecast_mean <- as.numeric(garch11_forecast@forecast$seriesFor)
forecast_volatility <- as.numeric(garch11_forecast@forecast$sigmaFor)
normal_critical_value <- stats::qnorm(0.975)

garch11_forecast_data <- data.frame(
  trading_day_ahead = seq_len(forecast_horizon),
  mean_return_percent = forecast_mean,
  volatility_percent = forecast_volatility,
  lower_95_return_percent =
    forecast_mean - normal_critical_value * forecast_volatility,
  upper_95_return_percent =
    forecast_mean + normal_critical_value * forecast_volatility
)

write.csv(
  garch11_forecast_data,
  file = garch11_forecast_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

mean_forecast_plot_data <- data.frame(
  trading_day_ahead = garch11_forecast_data$trading_day_ahead,
  value = garch11_forecast_data$mean_return_percent,
  lower = garch11_forecast_data$lower_95_return_percent,
  upper = garch11_forecast_data$upper_95_return_percent,
  panel = factor(
    "Conditional mean return",
    levels = c("Conditional mean return", "Conditional volatility")
  )
)

volatility_forecast_plot_data <- data.frame(
  trading_day_ahead = garch11_forecast_data$trading_day_ahead,
  value = garch11_forecast_data$volatility_percent,
  panel = factor(
    "Conditional volatility",
    levels = c("Conditional mean return", "Conditional volatility")
  )
)

forecast_plot_data <- rbind(
  mean_forecast_plot_data[c("trading_day_ahead", "value", "panel")],
  volatility_forecast_plot_data
)

garch11_forecast_plot <- ggplot(
  forecast_plot_data,
  aes(x = trading_day_ahead, y = value, colour = panel)
) +
  geom_line(linewidth = 0.85) +
  geom_point(size = 1.25) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_colour_manual(
    values = c(
      "Conditional mean return" = "#2C6E9B",
      "Conditional volatility" = "#B56A2D"
    ),
    guide = "none"
  ) +
  scale_x_continuous(
    breaks = seq(0, forecast_horizon, by = 5),
    limits = c(1, forecast_horizon)
  ) +
  labs(
    title = "ARMA(1,0)-GARCH(1,1): 30-Day Forecast",
    subtitle = "Conditional mean return and conditional volatility",
    x = "Trading days ahead",
    y = "Percent"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5),
    strip.text = element_text(face = "bold"),
    panel.grid.minor = element_blank()
  )

ggsave(
  filename = garch11_forecast_plot_file,
  plot = garch11_forecast_plot,
  width = 11,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)

garch11_forecast_report <- c(
  "ARMA(1,0)-GARCH(1,1) 30-trading-day forecast",
  "================================================",
  "Forecasts are expressed in percentage return units.",
  "The 95% return interval uses the fitted normal innovation distribution.",
  "",
  "First 10 forecast horizons:",
  capture.output(
    print(head(garch11_forecast_data, 10), row.names = FALSE, digits = 7)
  ),
  "",
  paste0(
    "Day 1 mean return: ",
    round(garch11_forecast_data$mean_return_percent[1], 6),
    "%"
  ),
  paste0(
    "Day 1 volatility: ",
    round(garch11_forecast_data$volatility_percent[1], 6),
    "%"
  ),
  paste0(
    "Day ",
    forecast_horizon,
    " mean return: ",
    round(garch11_forecast_data$mean_return_percent[forecast_horizon], 6),
    "%"
  ),
  paste0(
    "Day ",
    forecast_horizon,
    " volatility: ",
    round(garch11_forecast_data$volatility_percent[forecast_horizon], 6),
    "%"
  )
)

writeLines(
  garch11_forecast_report,
  con = garch11_forecast_report_file,
  useBytes = TRUE
)
cat(paste(garch11_forecast_report, collapse = "\n"), "\n")
message("Saved GARCH forecast to: ", normalizePath(garch11_forecast_file))
message(
  "Saved GARCH forecast plot to: ",
  normalizePath(garch11_forecast_plot_file)
)
message(
  "Saved GARCH forecast report to: ",
  normalizePath(garch11_forecast_report_file)
)

# Compare rolling one-step forecasts with actual 2020 log returns from Full_Raw.
# readxl cannot unzip a workbook from this Chinese project path under the
# current locale, so copy it to R's ASCII temporary directory before reading.
test_workbook_temp_file <- file.path(
  tempdir(),
  "WTI_ARIMA_GARCH_test.xlsx"
)
workbook_copied <- file.copy(
  test_workbook_file,
  test_workbook_temp_file,
  overwrite = TRUE
)
stopifnot(workbook_copied)

test_raw_data <- readxl::read_excel(
  test_workbook_temp_file,
  sheet = "Full_Raw"
)
unlink(test_workbook_temp_file)

stopifnot(ncol(test_raw_data) >= 2)
test_raw_data <- data.frame(
  date = as.Date(test_raw_data[[1]]),
  wti_price_usd = as.numeric(test_raw_data[[2]])
)
test_raw_data <- test_raw_data[
  stats::complete.cases(test_raw_data),
]
test_raw_data <- test_raw_data[order(test_raw_data$date), ]
test_raw_data <- test_raw_data[!duplicated(test_raw_data$date), ]

test_2020_prices <- test_raw_data[
  format(test_raw_data$date, "%Y") == "2020",
]
stopifnot(nrow(test_2020_prices) > 0)

previous_price_index <- max(
  which(test_raw_data$date < min(test_2020_prices$date))
)
previous_price <- test_raw_data$wti_price_usd[previous_price_index]

# Confirm that the test workbook joins exactly to the training sample.
stopifnot(
  test_raw_data$date[previous_price_index] == max(wti_data$date),
  abs(previous_price - tail(wti_data$wti_price_usd, 1)) < 1e-8
)

# Treat non-positive prices as missing and replace them using linear time
# interpolation between adjacent positive observations.
test_2020_prices$original_wti_price_usd <- test_2020_prices$wti_price_usd
nonpositive_price_index <- which(
  !is.finite(test_2020_prices$wti_price_usd) |
    test_2020_prices$wti_price_usd <= 0
)
test_2020_prices$price_was_interpolated <-
  seq_len(nrow(test_2020_prices)) %in% nonpositive_price_index
test_2020_prices$wti_price_usd[nonpositive_price_index] <- NA_real_

valid_price_index <- which(!is.na(test_2020_prices$wti_price_usd))
test_2020_prices$wti_price_usd <- stats::approx(
  x = as.numeric(test_2020_prices$date[valid_price_index]),
  y = test_2020_prices$wti_price_usd[valid_price_index],
  xout = as.numeric(test_2020_prices$date),
  method = "linear",
  rule = 2
)$y

stopifnot(
  length(nonpositive_price_index) > 0,
  all(is.finite(test_2020_prices$wti_price_usd)),
  all(test_2020_prices$wti_price_usd > 0)
)

actual_2020_returns <- data.frame(
  date = test_2020_prices$date,
  original_price_usd = test_2020_prices$original_wti_price_usd,
  interpolated_price_usd = test_2020_prices$wti_price_usd,
  price_was_interpolated = test_2020_prices$price_was_interpolated,
  actual_log_return_percent = 100 * diff(
    log(c(previous_price, test_2020_prices$wti_price_usd))
  )
)

rolling_forecast_horizon <- nrow(actual_2020_returns)
selected_garch_coefficients <- selected_garch_fit@fit$coef
required_garch_coefficients <- c(
  "mu",
  "ar1",
  "omega",
  "alpha1",
  "beta1"
)
stopifnot(
  all(required_garch_coefficients %in% names(selected_garch_coefficients)),
  selected_garch_fit@fit$convergence == 0
)

# Fixed-parameter rolling one-step recursion:
#   r_t = mu + ar1 * (r_(t-1) - mu) + epsilon_t
#   sigma_t^2 = omega + alpha1 * epsilon_(t-1)^2
#               + beta1 * sigma_(t-1)^2
# Forecast t first, observe the actual r_t second, and use its innovation only
# when updating the forecast for t + 1. This prevents look-ahead bias.
rolling_forecast_mean <- numeric(rolling_forecast_horizon)
rolling_forecast_volatility <- numeric(rolling_forecast_horizon)
rolling_forecast_residual <- numeric(rolling_forecast_horizon)

previous_return <- tail(garch_return_series, 1)
previous_residual <- tail(selected_garch_fit@fit$residuals, 1)
previous_volatility <- tail(selected_garch_fit@fit$sigma, 1)

for (forecast_index in seq_len(rolling_forecast_horizon)) {
  rolling_forecast_mean[forecast_index] <-
    selected_garch_coefficients[["mu"]] +
    selected_garch_coefficients[["ar1"]] *
      (previous_return - selected_garch_coefficients[["mu"]])

  rolling_variance <-
    selected_garch_coefficients[["omega"]] +
    selected_garch_coefficients[["alpha1"]] * previous_residual^2 +
    selected_garch_coefficients[["beta1"]] * previous_volatility^2
  stopifnot(is.finite(rolling_variance), rolling_variance > 0)
  rolling_forecast_volatility[forecast_index] <- sqrt(rolling_variance)

  rolling_forecast_residual[forecast_index] <-
    actual_2020_returns$actual_log_return_percent[forecast_index] -
    rolling_forecast_mean[forecast_index]

  previous_return <-
    actual_2020_returns$actual_log_return_percent[forecast_index]
  previous_residual <- rolling_forecast_residual[forecast_index]
  previous_volatility <- rolling_forecast_volatility[forecast_index]
}

# The first manual recursion must equal rugarch's one-step forecast from the
# training endpoint; this validates the parameterization and initial state.
training_endpoint_forecast <- rugarch::ugarchforecast(
  selected_garch_fit,
  n.ahead = 1
)
training_endpoint_mean <- as.numeric(
  training_endpoint_forecast@forecast$seriesFor
)
training_endpoint_volatility <- as.numeric(
  training_endpoint_forecast@forecast$sigmaFor
)
stopifnot(
  abs(rolling_forecast_mean[1] - training_endpoint_mean) < 1e-8,
  abs(
    rolling_forecast_volatility[1] - training_endpoint_volatility
  ) < 1e-8
)

forecast_actual_comparison <- data.frame(
  rolling_forecast_number = seq_len(rolling_forecast_horizon),
  date = actual_2020_returns$date,
  original_price_usd = actual_2020_returns$original_price_usd,
  interpolated_price_usd = actual_2020_returns$interpolated_price_usd,
  price_was_interpolated = actual_2020_returns$price_was_interpolated,
  actual_log_return_percent = actual_2020_returns$actual_log_return_percent,
  forecast_mean_return_percent = rolling_forecast_mean,
  forecast_volatility_percent = rolling_forecast_volatility,
  lower_95_return_percent =
    rolling_forecast_mean -
      normal_critical_value * rolling_forecast_volatility,
  upper_95_return_percent =
    rolling_forecast_mean +
      normal_critical_value * rolling_forecast_volatility
)

forecast_actual_comparison$forecast_error_percent <-
  forecast_actual_comparison$actual_log_return_percent -
  forecast_actual_comparison$forecast_mean_return_percent
forecast_actual_comparison$inside_95_interval <-
  forecast_actual_comparison$actual_log_return_percent >=
    forecast_actual_comparison$lower_95_return_percent &
  forecast_actual_comparison$actual_log_return_percent <=
    forecast_actual_comparison$upper_95_return_percent

write.csv(
  forecast_actual_comparison,
  file = forecast_actual_comparison_file,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

forecast_actual_plot <- ggplot(
  forecast_actual_comparison,
  aes(x = date)
) +
  geom_ribbon(
    aes(
      ymin = lower_95_return_percent,
      ymax = upper_95_return_percent,
      fill = "95% forecast interval"
    ),
    alpha = 0.18
  ) +
  geom_hline(yintercept = 0, linewidth = 0.4, colour = "grey40") +
  geom_line(
    aes(
      y = actual_log_return_percent,
      colour = "Actual log return"
    ),
    linewidth = 0.55
  ) +
  geom_line(
    aes(
      y = forecast_mean_return_percent,
      colour = "Forecast mean return"
    ),
    linewidth = 0.9
  ) +
  scale_colour_manual(
    name = NULL,
    values = c(
      "Actual log return" = "#2C6E9B",
      "Forecast mean return" = "#B56A2D"
    )
  ) +
  scale_fill_manual(
    name = NULL,
    values = c("95% forecast interval" = "#7F8C8D")
  ) +
  scale_x_date(date_breaks = "2 months", date_labels = "%Y-%m") +
  labs(
    title = "WTI 2020: Actual vs ARMA(1,0)-GARCH(1,1) Forecast",
    subtitle = "Rolling one-step forecast; each prior actual return updates the next-day volatility",
    x = "Date",
    y = "Daily log return (%)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )

ggsave(
  filename = forecast_actual_plot_file,
  plot = forecast_actual_plot,
  width = 13,
  height = 7.2,
  units = "in",
  dpi = 300,
  bg = "white"
)

forecast_mae <- mean(abs(forecast_actual_comparison$forecast_error_percent))
forecast_rmse <- sqrt(
  mean(forecast_actual_comparison$forecast_error_percent^2)
)
forecast_interval_coverage <- mean(
  forecast_actual_comparison$inside_95_interval
)
interpolation_records <- forecast_actual_comparison[
  forecast_actual_comparison$price_was_interpolated,
  c(
    "date",
    "original_price_usd",
    "interpolated_price_usd"
  )
]

forecast_actual_report <- c(
  "WTI 2020 actual versus rolling ARMA(1,0)-GARCH(1,1) forecast",
  "=================================================================",
  "Evaluation window: all trading-day observations in 2020.",
  "Forecast type: fixed-parameter rolling one-step-ahead forecast.",
  "Model parameters were estimated once on 2010-2019 data and were not re-estimated during 2020.",
  "Each forecast uses information available through the previous trading day only.",
  "After the actual return is observed, its residual updates the next day's GARCH variance.",
  "No random simulation is used; conditional volatility is computed by the GARCH recursion.",
  "Actual returns are log differences of Full_Raw WTI prices, expressed in percent.",
  "Non-positive prices were set to missing and linearly interpolated over calendar time.",
  "The first return uses the verified 2019-12-31 price of USD 61.14 as its base.",
  "",
  paste0("Date range: ", min(actual_2020_returns$date), " to ", max(actual_2020_returns$date)),
  paste0("Rolling one-step forecasts: ", rolling_forecast_horizon),
  paste0(
    "First-step mean recursion check versus rugarch: ",
    format(
      abs(rolling_forecast_mean[1] - training_endpoint_mean),
      scientific = TRUE
    )
  ),
  paste0(
    "First-step volatility recursion check versus rugarch: ",
    format(
      abs(
        rolling_forecast_volatility[1] -
          training_endpoint_volatility
      ),
      scientific = TRUE
    )
  ),
  paste0("Interpolated price observations: ", nrow(interpolation_records)),
  capture.output(print(interpolation_records, row.names = FALSE, digits = 7)),
  paste0("Mean absolute error: ", round(forecast_mae, 6), " percentage points"),
  paste0("Root mean squared error: ", round(forecast_rmse, 6), " percentage points"),
  paste0("95% interval coverage: ", round(100 * forecast_interval_coverage, 2), "%"),
  paste0(
    "Average forecast volatility: ",
    round(mean(forecast_actual_comparison$forecast_volatility_percent), 6),
    "%"
  ),
  "",
  "First 5 comparison rows:",
  capture.output(
    print(
      head(forecast_actual_comparison, 5),
      row.names = FALSE,
      digits = 7
    )
  )
)

writeLines(
  forecast_actual_report,
  con = forecast_actual_report_file,
  useBytes = TRUE
)
cat(paste(forecast_actual_report, collapse = "\n"), "\n")
message(
  "Saved forecast-versus-actual data to: ",
  normalizePath(forecast_actual_comparison_file)
)
message(
  "Saved forecast-versus-actual plot to: ",
  normalizePath(forecast_actual_plot_file)
)
message(
  "Saved forecast-versus-actual report to: ",
  normalizePath(forecast_actual_report_file)
)
