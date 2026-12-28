# Run after make analysis. The weekday controls must span weekends even when the
# panel retains Saturdays for robustness checks.
source("scripts/00_setup.R")
source("scripts/specs.R")

panel <- read_parquet(file.path(PATH_DATA, "roc_panel.parquet"))
d <- primary_sample(panel)
closed <- with(filter(panel, closed), paste(roc, date))
stopifnot(
  all(d$after_closure == (with(d, paste(roc, date - if_else(weekday == 1, 3, 1))) %in% closed)),
  all(d$before_closure == (with(d, paste(roc, date + if_else(weekday == 5, 3, 1))) %in% closed)),
  sum(d$n_dom) == 1099015,
  sum(d$muhurat_day) == 623,
  sum(d$vijayadashami) == 0
)

est <- read.csv(file.path(PATH_TABS, "primary_results.csv"))
null <- read_parquet(file.path(PATH_DATA, "null_distributions.parquet"))
stopifnot(identical(est$hypothesis, c("P1", "P2", "P3")))
direction <- c(-1, 1, 1)
p <- pnorm(-direction * est$estimate / est$se_dk)
stopifnot(
  max(abs(est$p_dk - p)) < 1e-10,
  est$p_dk[2] < .05, est$p_dk_holm[2] > .05, est$p_holm[2] < .05,
  all(c("p_dk_holm", "p_week_holm") %in% names(est))
)
for (method in c("shift", "week", "dk")) {
  raw <- est[[paste0("p_", method)]]
  adjusted <- if (method == "shift") est$p_holm else est[[paste0("p_", method, "_holm")]]
  stopifnot(max(abs(adjusted[order(raw)] - pmin(1, cummax(sort(raw) * 3:1)))) < 1e-10)
}
for (i in 1:3) {
  draws <- filter(null, hypothesis == est$hypothesis[i])
  extreme <- direction[i] * (draws$estimate - est$estimate[i]) >= 0
  weekly <- draws$shift %% 7 == 0
  mde <- (qnorm(.95) + qnorm(.8)) * sd(draws$estimate)
  stopifnot(
    nrow(draws) == 482, sum(weekly) == 68,
    abs(est$p_shift[i] - (sum(extreme) + 1) / 483) < 1e-10,
    abs(est$p_week[i] - (sum(extreme & weekly) + 1) / 69) < 1e-10,
    abs(est$mde_pct[i] - 100 * abs(exp(direction[i] * mde) - 1)) < 1e-10
  )
}

s <- readRDS(file.path(PATH_DATA, "secondary.rds"))
festivals <- read.csv(file.path(PATH_DATA, "festivals_drik.csv"))
days <- as.Date(festivals$drik_date[festivals$event %in%
  c("gudi_padwa", "akshaya_tritiya", "dhanteras")])
counts <- vapply(-3:3, function(k) sum(d$date %in% (days + k)), integer(1))
neighbors <- filter(s$event_study, rel != 0)
stopifnot(identical(counts, s$event_study$eligible),
          nrow(neighbors) == 6, all(neighbors$lo <= 0 & neighbors$hi >= 0))
