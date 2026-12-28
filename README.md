# Do Indian companies register on auspicious days?

Hindu almanacs (the *panchang*) mark some days as good for starting a business and some as
bad. This project asks whether that shows up in when Indian companies are registered, using
about 1.1 million approvals in the Ministry of Corporate Affairs register from January 2007
to January 2020, counted by registrar and business day.

## Findings

<!-- RESULTS:START -->
| Pre-specified test | Effect, % [95% CI] | p, calendar shift (Holm) | p, Driscoll–Kraay (Holm) | MDE, % |
|---|---|---|---|---|
| P1: Pitru Paksha | -0.5 [-9.7, +9.5] | 0.433 (0.865) | 0.458 (0.916) | 12.3 |
| P2: Named muhurat day | +13.1 [-0.9, +29.1] | 0.008 (0.025) | 0.034 (0.103) | 10.2 |
| P3: Tithi index | -0.4 [-1.4, +0.7] | 0.807 (0.865) | 0.754 (0.916) | 1.2 |
<!-- RESULTS:END -->

- **Pitru Paksha** (the fortnight avoided for new beginnings): registrations change little;
  a drop of more than about a tenth is unlikely.
- **Lunar day (tithi)**: auspicious and inauspicious days are within a few percent of each
  other.
- **Named muhurat days**: registrations rise, driven by Dhanteras, two days before Diwali.
  After adjustment for three tests, the rise clears the 5% threshold under the pre-specified
  calendar shifts but falls short under Driscoll–Kraay inference. The comparisons within
  weeks cannot tell whether the rise adds registrations or moves them from nearby days.

Effects are percentage changes in daily registrations at a registrar. MDE is the minimum
detectable change in the predicted direction at approximately 80% power for a single
one-sided 5% test. The paper is `ms/main.tex` and the
pre-analysis plan, with its timestamped revision, is `ms/pap.md`.

## Design

- **Tests** (Poisson regressions of registrar-day counts):
  - P1 compares the same week of the year across years; Pitru Paksha moves about 11 days a
    year against the Gregorian calendar.
  - P2 and P3 compare a day only with other weekdays of the same week at the same registrar.
- **Inference**: each model is re-estimated with the whole panchang shifted by 20–300 days
  (482 shifts). Interpreting this comparison as a test assumes the actual and shifted
  calendars are comparable under the null. Only whole-week shifts preserve weekdays.
  Both methods use one-sided p-values with Holm adjustments in parentheses. The 95%
  intervals use Driscoll–Kraay standard errors.
- **Closures**: registrars are central government offices. Their holidays come from the
  government's annual holiday orders, and a listed holiday is excluded only where the registry
  shows the office actually stopped approving.

## Data

All inputs are committed; `data/README.md` lists sources and licenses.

- **Companies**: MCA company master data, December 2020 snapshot (Government Open Data
  License – India), as a slim parquet of the columns used.
- **Panchang**: tithi and nakshatra at New Delhi sunrise from the Swiss Ephemeris, checked
  against Drik Panchang on random days in every year. Festival dates are taken from the
  almanac itself.
- **Holidays**: DoPT office memoranda for 2007–2020, transcribed from the scans in
  `data/sources/dopt/`.

## Reproduce

Requires R (tidyverse, arrow, fixest, zoo), [uv](https://docs.astral.sh/uv/) and LaTeX.

```bash
uv sync
make all        # data, analysis, paper (about 10 minutes)
make check      # sample, weekday controls, inference, and event study
make lint       # black, isort, flake8
```

`make sources` and `make validate` re-fetch the almanac pages; Drik Panchang rate-limits, and
`scripts/drik_browser_fetch.py` handles its captcha through a browser window.

## Layout

```
scripts/   00–08 pipeline, specs.R (model specifications), source fetchers and checks
data/      sources/ (registry, DoPT orders), almanac and holiday tables, validation output
tabs/      generated tables and the LaTeX macros the paper's numbers come from
figs/      generated figures
ms/        paper, pre-analysis plan, references
```
