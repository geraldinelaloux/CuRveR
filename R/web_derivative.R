# CuRveR 2.1 — model-free analysis: smoothing spline and its first derivative.
# Complements Richard and segments for curves without a parametric shape.

web_spar <- function(smoothing) {
  if (is.null(smoothing) || identical(smoothing, "auto") || !nzchar(smoothing)) return(NULL)
  value <- suppressWarnings(as.numeric(smoothing))
  if (!is.finite(value) || value <= 0 || value > 1.5) stop("Smoothing must be 'auto' or a number in (0, 1.5].")
  value
}

# x, y: one curve (corrected signal). log_scale: OD-like signal, so the specific
# rate (d ln y / dt), doubling time and lag are meaningful.
web_fit_derivative <- function(x, y, smoothing = "auto", log_scale = FALSE, grid_n = 200L) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]
  if (length(unique(x)) < 5) stop("At least five distinct time points are required.")
  o <- order(x); x <- x[o]; y <- y[o]
  times <- unique(x); values <- vapply(times, function(t) mean(y[x == t]), numeric(1))
  fit <- stats::smooth.spline(times, values, spar = web_spar(smoothing))
  grid <- seq(min(times), max(times), length.out = grid_n)
  s <- stats::predict(fit, grid)$y; d1 <- stats::predict(fit, grid, deriv = 1)$y
  auc <- sum(diff(times) * (utils::head(values, -1) + utils::tail(values, -1)) / 2)
  peak <- which.max(s)
  params <- c(max_rate = max(d1), time_max_rate = grid[which.max(d1)],
    max_decline_rate = min(d1), time_max_decline = grid[which.min(d1)],
    peak_value = s[peak], time_peak = grid[peak], final_value = s[grid_n],
    drop_from_peak_percent = if (s[peak] > 0) 100 * (s[peak] - s[grid_n]) / s[peak] else NA_real_,
    auc = auc)
  mu <- rep(NA_real_, grid_n)
  if (log_scale) {
    # Ignore the noisy region near zero, where d ln y / dt explodes.
    valid <- s > 0 & s > .02 * max(s)
    if (any(valid)) {
      mu[valid] <- d1[valid] / s[valid]
      i <- which.max(mu)
      mu_max <- mu[i]; t_mu <- grid[i]
      # Tangent method: the tangent at µmax meets the initial (observed) level.
      y0 <- if (s[1] > 0) s[1] else s[s > 0][1]
      lag <- if (mu_max > 0) max(min(grid), t_mu - (log(s[i]) - log(y0)) / mu_max) else NA_real_
      params <- c(params, mu_max = mu_max, time_mu_max = t_mu,
        doubling_time = if (mu_max > 0) log(2) / mu_max else NA_real_, lag_time = lag)
    }
  }
  list(params = params, curve = data.frame(Time = grid, smooth = s, derivative = d1, specific_rate = mu),
       df = fit$df, spar = fit$spar)
}

# Per-well derivative analysis on the corrected, windowed result data.
web_derivative_units <- function(data, scales = character(), smoothing = "auto") {
  params <- list(); curves <- list()
  keys <- unique(data[c("signal", "condition", "well")])
  for (i in seq_len(nrow(keys))) {
    key <- keys[i, ]
    u <- data[data$signal == key$signal & data$condition == key$condition & data$well == key$well, ]
    f <- tryCatch(web_fit_derivative(u$Time, u$value, smoothing, identical(unname(scales[key$signal]), "log")), error = function(e) e)
    if (inherits(f, "error")) stop(paste0(key$signal, " / ", key$condition, " / ", key$well, ": ", conditionMessage(f)))
    p <- f$params[is.finite(f$params)]
    params[[length(params) + 1L]] <- data.frame(signal = key$signal, condition = key$condition, well = key$well,
      method = "Derivative", parameter = names(p), value = unname(p))
    curves[[length(curves) + 1L]] <- cbind(signal = key$signal, condition = key$condition, well = key$well, f$curve)
  }
  list(params = dplyr::bind_rows(params), curves = dplyr::bind_rows(curves))
}

web_derivative_plot <- function(result, signal, conditions, quantity = "derivative", language = "en", xlim = NULL) {
  fr <- identical(language, "fr")
  cv <- result$derivatives$curves
  cv <- cv[cv$signal == signal & cv$condition %in% conditions & is.finite(cv[[quantity]]), ]
  if (!nrow(cv)) return(ggplot2::ggplot() + ggplot2::theme_void() +
    ggplot2::annotate("text", 0, 0, label = if (fr) "Taux spécifique disponible seulement pour l’OD (échelle log)." else "Specific rate is only available for OD (log scale)."))
  # Mean ± SD of the per-well curves on a shared time grid.
  grid <- seq(min(cv$Time), max(cv$Time), length.out = 200)
  per_well <- dplyr::bind_rows(lapply(split(cv, list(cv$condition, cv$well), drop = TRUE), function(w)
    data.frame(condition = w$condition[1], well = w$well[1], Time = grid,
      y = ifelse(grid >= min(w$Time) & grid <= max(w$Time), stats::approx(w$Time, w[[quantity]], grid, rule = 2)$y, NA_real_))))
  summary <- dplyr::summarise(dplyr::group_by(per_well, condition, Time), mean = mean(y, na.rm = TRUE),
    sd = stats::sd(y, na.rm = TRUE), .groups = "drop")
  label <- switch(quantity,
    derivative = if (fr) paste(signal, "\u2014 dérivée du signal lissé (u.a./min)") else paste(signal, "\u2014 derivative of smoothed signal (a.u./min)"),
    specific_rate = if (fr) paste(signal, "\u2014 taux spécifique d ln(signal)/dt (min\u207b\u00b9)") else paste(signal, "\u2014 specific rate d ln(signal)/dt (min\u207b\u00b9)"),
    if (fr) paste(signal, "\u2014 signal lissé (u.a.)") else paste(signal, "\u2014 smoothed signal (a.u.)"))
  ggplot2::ggplot(summary, ggplot2::aes(Time, mean, color = condition, fill = condition)) +
    ggplot2::geom_hline(yintercept = 0, color = "grey60") +
    ggplot2::geom_line(data = per_well, ggplot2::aes(y = y, group = interaction(condition, well)), alpha = .25, na.rm = TRUE) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = mean - sd, ymax = mean + sd), alpha = .12, colour = NA, na.rm = TRUE) +
    ggplot2::geom_line(linewidth = 1, na.rm = TRUE) +
    ggplot2::theme_minimal(base_size = 13) +
    ggplot2::labs(x = web_time_label(language), y = label, color = "Condition", fill = "Condition") +
    ggplot2::coord_cartesian(xlim = xlim)
}
