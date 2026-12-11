# Changelog

All notable changes to Episia are listed here. Episia follows
[semantic versioning](https://semver.org); until 1.0.0, minor versions may
change the API.

## 0.1.4 (2026-12-11)

This release addresses the pyOpenSci review
([pyOpenSci/software-submission#317](https://github.com/pyOpenSci/software-submission/issues/317),
issues #12 to #23). Several results were wrong in 0.1.3; if you used the
functions below, please rerun your analyses.

### Fixed: statistical results

- **Clopper-Pearson** interval at 0 and n successes; `proportion_ci` no longer
  falls back silently to Wilson for an unknown method name (`"exact"` and
  `"clopper-pearson"` are accepted) (#14, #15).
- **Risk ratio and odds ratio**: the `"exact"` odds-ratio interval is now the
  exact conditional interval (it was Woolf's), the `"score"` risk-ratio interval
  is the Miettinen-Nurminen interval and uses the confidence level, p-values
  come from the Wald test instead of being rebuilt from the interval, and a zero
  cell gives a finite corrected interval instead of (inf, inf) (#14, #15).
- **Mantel-Haenszel**: pooled risk ratio (wrong cell layout), pooled risk
  difference (wrong scale), Robins-Greenland-Breslow interval for the odds ratio,
  Greenland-Robins intervals for the risk ratio and risk difference, a real
  Breslow-Day test (it ran Woolf's test), and no crash on zero cells (#13).
- **Logistic regression**: the Newton method had a sign error and diverged;
  convergence flags are now correct and a warning is raised when the fit does
  not converge (#14).
- **Population attributable fraction**: Levin's formula now uses the proportion
  of the population exposed (it used the proportion of cases exposed) (#14).
- **Likelihood-ratio intervals** when LR+ < 1 or LR- > 1, the **Fleiss**
  continuity correction, and the **Yates** correction, now capped as in R and
  SciPy (#14).
- **`final_size`** counts everyone infected (including the deaths in SEIRD and
  people still infectious), simulations default to 365 days instead of 160,
  and a warning is raised when the epidemic is still going at the end of a run
  (#16).
- **Calibration** can fit weekly case counts (`"incidence"`) instead of
  comparing them with the number of people infectious (#16).
- **`reproductive_number(method="cori")`** is now the Cori et al. (2013)
  estimator (it was a moving average of I_t / I_t-1) (#23).
- p-values use the survival function, so very small p-values are no longer
  rounded to 0 (#23).

### Fixed: data, alerts, reports and plots

- The CSV loader keeps case counts numeric (they became categorical or
  unsigned 8-bit integers) and keeps missing values for `clean()` (#17).
- The endemic channel uses weekly totals instead of individual rows, and
  `completeness()` no longer drops the last period (#18).
- HTML reports embed plotly.js and work offline; risk and odds ratio reports
  show their summary and figure (#19).
- The forest plot accepts Mantel-Haenszel and regression results and draws
  estimates and intervals on the same scale; the Plotly contingency plot and
  the animated ROC curve no longer crash; `set_theme()` applies to Episia's
  figures; Matplotlib settings are restored after each plot (#21).
- `import episia` no longer forces the Plotly browser renderer on headless
  machines; `python -m episia` writes plain text when redirected; `n_jobs` is
  honoured with `verbose=True`; `from episia import *` works (#23).

### Documentation and validation

- New validation notebook (`examples/validation.ipynb`) comparing Episia with
  statsmodels, SciPy, R and analytic results; the same comparisons run as tests
  (`tests/unit/test_reference_values.py`). The README and paper describe what is
  actually checked (#12).
- The `epi` API has real signatures and docstrings; the 2x2 layout
  (a = exposed cases, b = unexposed cases, c = exposed non-cases,
  d = unexposed non-cases) is stated next to the examples (#22).
- Every documentation example runs, and CI checks them on every change, as well
  as the docstring examples (#22).
- Paper: corrected vaccine-efficacy example (86.2%), references and DOIs (#22).
- Messages and plot labels in English; DHIS2 example identifiers labelled as
  coming from the DHIS2 demo database (#23).

### Packaging and project

- Metadata in `pyproject.toml`; Python 3.10 to 3.14; scikit-learn and
  statsmodels are core dependencies; dependency floors match the code (#20).
- CI tests Python 3.10 to 3.14 and the oldest supported dependencies; black and
  flake8 are enforced; mypy runs as an informative check (#20, #23).
- The source distribution includes the tests, docs and examples; the empty
  `simulation` and `compatibility` placeholders are no longer shipped; built
  documentation removed from the repository (#23).
- Valid `CITATION.cff`, Zenodo concept DOI, dynamic badges, completed
  `CONTRIBUTING.md` (#23).

## 0.1.3 (2026-06-09)

See the [GitHub release](https://github.com/Xcept-Health/episia/releases/tag/v0.1.3).
