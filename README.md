<div align="center">


![episiabanner](https://raw.githubusercontent.com/Xcept-Health/episia/main/banner.jpg)


**Field epidemiology in Python: from surveillance data to measures, models and reports**

[![Python](https://img.shields.io/badge/Python-3.10%2B-blue?style=flat-square&logo=python)](https://python.org)
[![PyPI version](https://img.shields.io/pypi/v/episia?style=flat-square&logo=pypi&logoColor=white)](https://pypi.org/project/episia/)
[![PyPI Downloads](https://static.pepy.tech/badge/episia?style=flat-square)](https://pepy.tech/projects/episia)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE.txt)
[![Tests](https://github.com/Xcept-Health/episia/actions/workflows/tests.yml/badge.svg)](https://github.com/Xcept-Health/episia/actions/workflows/tests.yml)
[![Reference tests](https://img.shields.io/badge/Checked%20against-statsmodels%20%C2%B7%20SciPy%20%C2%B7%20R-brightgreen?style=flat-square)](https://github.com/Xcept-Health/episia/blob/main/examples/validation.ipynb)
[![Documentation](https://img.shields.io/badge/Docs-ReadTheDocs-blue?style=flat-square&logo=readthedocs)](https://episia.readthedocs.io/en/latest/)
[![Website](https://img.shields.io/badge/Website-xcept--health.github.io%2Fepisia-2997ff?style=flat-square)](https://xcept-health.github.io/episia)
[![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.19429373-blue?style=flat-square)](https://doi.org/10.5281/zenodo.19429373)
[![Preprint](https://img.shields.io/badge/Preprint-medRxiv-B31B1B?style=flat-square)](https://doi.org/10.64898/2026.04.17.26350337)
[![Status](https://img.shields.io/badge/Status-Alpha-yellow?style=flat-square)](https://github.com/Xcept-Health/episia/releases)


*epi- (Greek: upon, over, the root of epidemiology) · -sia (African geographic context)*

[Installation](#installation) · [Quick Start](#quick-start) · [Modules](#modules) · [Citation](#citation) · [Roadmap](#roadmap)

</div>


---

## Overview

Episia is a Python library for field epidemiology. It covers the everyday work of an outbreak investigation or a surveillance unit, from raw surveillance data to measures of association, epidemic models and reports, and it works without a connection. It was born in Ouagadougou, Burkina Faso, where analyses often run on one laptop with an unreliable connection, and is built for that reality wherever it happens.

It uses the same classical methods as [OpenEpi](https://openepi.com) for measures of association, and adds compartmental epidemic models (SIR/SEIR/SEIRD), Monte Carlo sensitivity analysis, surveillance alerts and DHIS2 import, behind one Python API. You can [try it in your browser](https://xcept-health.github.io/episia#try) without installing anything.

**Designed for:**

- Surveillance and outbreak teams: epidemiologists in ministries of health, district teams, NGOs and field missions
- Teachers and trainees in field epidemiology training programmes and public health schools
- Public health data teams who already work in Python and want epidemiological measures and DHIS2 data in their pipelines

**Key properties:**

- Offline: no network access needed at runtime (except to fetch data with the optional DHIS2 client); HTML reports embed plotly.js
- Dual visualization backend: Plotly (interactive) and Matplotlib (publication-quality)
- Unified result objects: every function returns a rich, serializable result
- Self-contained HTML reports with dark/light mode toggle
- Terminal loader animation for long-running operations (`EpiLoader`)
- Results checked against independent implementations (statsmodels, SciPy, R) by reference tests that run on every commit
- Jupyter notebook support

---

## Validation

Episia's statistical results are checked against **independent implementations**, never against
Episia's own output:

- 2x2 measures, their confidence intervals and p-values, proportion intervals (five methods),
  likelihood-ratio intervals, Mantel-Haenszel estimates and tests, and logistic regression are
  compared with [statsmodels](https://www.statsmodels.org) and [SciPy](https://scipy.org);
- the exact odds-ratio interval is compared with R's `fisher.test`;
- the SIR final size is compared with the analytic solution, and SEIR trajectories with SciPy's ODE solver.

These checks run on every commit as automated tests
([`tests/unit/test_reference_values.py`](tests/unit/test_reference_values.py)), and the
[validation notebook](examples/validation.ipynb) shows them side by side.

Episia uses the same methods as OpenEpi for the classical measures (Katz, Woolf, Wilson,
Clopper-Pearson, Mantel-Haenszel...). Where conventions differ, the docstrings say so (for
example, Episia caps the Yates correction as R and SciPy do; OpenEpi does not).

### Related software

[statsmodels](https://www.statsmodels.org) provides 2x2 and stratified table analysis, and
[zEpid](https://github.com/pzivich/zEpid) covers many epidemiological measures in Python;
in R, [epiR](https://CRAN.R-project.org/package=epiR) is the reference package. Episia brings
these measures together with compartmental models, surveillance alerts, DHIS2 import and
offline reports in one API aimed at field epidemiology in resource-limited settings.

---

## Installation

```bash
# Standard install
pip install episia

# Development install (editable)
git clone https://github.com/Xcept-Health/episia.git
cd episia
pip install -e .

# With all optional dependencies
pip install episia[full]
```

**Optional extras:**

| Extra                           | What it adds                                         |
| ------------------------------- | ---------------------------------------------------- |
| `pip install episia[full]`    | ipywidgets, kaleido, scikit-learn, seaborn, openpyxl |
| `pip install episia[jupyter]` | Jupyter + interactive widgets                        |
| `pip install episia[export]`  | PNG/SVG/PDF export via kaleido                       |
| `pip install episia[dev]`     | pytest, black, mypy, pre-commit                      |

**Python 3.10+ required.** Core dependencies: `numpy`, `scipy`, `pandas`, `plotly`, `matplotlib`, `scikit-learn`, `statsmodels`. The DHIS2 client needs `pip install episia[dhis2]`.

---

## Quick Start

```python
from episia import epi

# Epidemic model
model  = epi.seir(N=1_000_000, I0=10, E0=50,
                  beta=0.35, sigma=1/5.2, gamma=1/14)
result = model.run()
print(result)
# SEIR Model
#   R0            : 4.900
#   Peak infected : 331,751  at t=84.5
#   Final size    : 99.2%
#   Duration      : 0-365

result.plot().show()  # Opens interactive Plotly figure in browser

# Biostatistics
# 2x2 layout: a = exposed cases, b = unexposed cases,
#             c = exposed non-cases, d = unexposed non-cases
rr = epi.risk_ratio(a=40, b=10, c=20, d=30)
print(rr)
# Risk Ratio: 2.667 (1.514-4.696) *

# Automated report
import webbrowser, os
report = epi.report(result, title="SEIR Burkina Faso 2024")
path   = report.save_html("report.html")
webbrowser.open(f"file:///{os.path.abspath(path)}")
```

**Terminal loader for long operations:**

```python
from episia.core.utilities import EpiLoader

with EpiLoader("Running SEIR model"):
    result = model.run()
```

**Quick reference from the terminal:**

```bash
python -m episia
```

---

## Modules

Episia is organized into six modules. Full documentation with code examples for each lives on [ReadTheDocs](https://episia.readthedocs.io/en/latest/); the tables below are a quick-reference summary.

### `episia.models` – Compartmental epidemic models

| Class / Function        | Description                                      |
| ----------------------- | ------------------------------------------------ |
| `SIRModel`            | Classic SIR  dS/dt, dI/dt, dR/dt                 |
| `SEIRModel`           | SEIR with latent (exposed) compartment           |
| `SEIRDModel`          | SEIRD with disease-induced mortality             |
| `ModelCalibrator`     | Fit model parameters to observed data (L-BFGS-B) |
| `SensitivityAnalysis` | Monte Carlo parameter uncertainty analysis       |
| `ScenarioRunner`      | Multi-scenario comparison with envelope plots    |

→ [Models documentation](https://episia.readthedocs.io/en/latest/models/index.html) · [Interactive SEIR example](examples/seir_interactive_with_matplotlib.py)

### `episia.stats` – Biostatistics & epidemiological measures

| Function                                            | Returns                 | Description                                                             |
| --------------------------------------------------- | ----------------------- | ----------------------------------------------------------------------- |
| `risk_ratio(a, b, c, d)`                          | `AssociationResult`   | Risk ratio with CI                                                      |
| `odds_ratio(a, b, c, d)`                          | `AssociationResult`   | Odds ratio with CI                                                      |
| `proportion_ci(k, n)`                             | `ProportionResult`    | Proportion CI — Wilson, Wald, Jeffreys, Clopper-Pearson, Agresti-Coull |
| `prevalence(cases, population)`                   | `ProportionResult`    | Point prevalence with CI                                                |
| `cumulative_incidence(cases, population_at_risk)` | `ProportionResult`    | Cumulative incidence (attack rate / risk) with CI                       |
| `incidence_rate(cases, person_time)`              | `IncidenceRateResult` | Person-time incidence rate — Byar + exact Poisson CI                   |
| `mean_ci(data)`                                   | `MeanResult`          | Mean with t / normal CI                                                 |
| `diagnostic_test_2x2(tp, fp, fn, tn)`             | `DiagnosticResult`    | Sensitivity, specificity, PPV, NPV, LR+/-                               |
| `roc_analysis(y_true, y_score)`                   | `ROCResult`           | Full ROC curve, AUC, optimal threshold (Youden)                         |
| `sample_size_risk_ratio(...)`                     | `SampleSizeResult`    | Sample size for cohort study                                            |
| `sample_size_single_proportion(...)`              | `SampleSizeResult`    | Sample size for prevalence survey                                       |
| `mantel_haenszel_or(strata)`                      | `StratifiedResult`    | Pooled OR/RR with Cochran Q, I²                                        |
| `logistic_regression(X, y)`                       | `RegressionResult`    | Logistic regression, IRLS                                               |
| `poisson_regression(X, y)`                        | `RegressionResult`    | Poisson regression with offset support                                  |

All measures are checked against statsmodels, SciPy and R, see [Validation](#validation).

→ [Stats documentation](https://episia.readthedocs.io/en/latest/stats/index.html)

### `episia.viz` – Visualization

Epidemic curves, endemic channels, ROC curves, forest plots, and model trajectories, with dual Plotly (interactive) and Matplotlib (publication-quality, static export) backends, plus configurable themes.

→ [Viz documentation](https://episia.readthedocs.io/en/latest/viz/index.html)

### `episia.data` – Surveillance data

`SurveillanceDataset` wraps raw CSV/DataFrame surveillance data with epidemiology-aware helpers: attack rate per 100,000, weekly/monthly/yearly aggregation, endemic channel (historical percentile envelope), and threshold/z-score/endemic-channel alert detection.

→ [Data documentation](https://episia.readthedocs.io/en/latest/data/index.html)

### `episia.dhis2` – DHIS2 Integration

Native client for the DHIS2 API: connect, build period strings, fetch analytics data directly as a `SurveillanceDataset`, and check reporting completeness — useful for detecting silent reporting gaps, common in DHIS2 deployments across sub-Saharan Africa.

→ [DHIS2 documentation](https://episia.readthedocs.io/en/latest/dhis2/index.html) · [DHIS2 quickstart walkthrough](https://episia.readthedocs.io/en/latest/quickstart.html#dhis2-integration)

### `episia.api.reporting` – Report generation

Turns any model or stats result into a self-contained HTML/Markdown/JSON report — glassmorphism design, automatic dark/light mode, no external dependencies to view. Supports custom bulletins combining multiple figures, tables, and text sections.

→ [Reporting documentation](https://episia.readthedocs.io/en/latest/modules/api/reporting.html) · [Quick report example](examples/Quick_report.py)

---

## API Stability

**Episia is in alpha.** The core API is settled, but breaking changes remain possible until v1.0.0 and are documented in the [changelog](CHANGELOG.md).

| Module                         | Status       | Notes                                         |
| ------------------------------ | ------------ | --------------------------------------------- |
| **episia.models**        | Stable       | SIR, SEIR, SEIRD, scenarios, calibration      |
| **episia.stats**         | Stable       | Reference tests vs statsmodels, SciPy, R      |
| **episia.api**           | Stable       | Result objects, reporting API                 |
| **episia.data**          | Stable       | Dataset, SurveillanceDataset                  |
| **episia.viz**           | Experimental | Plotly working; Matplotlib coverage improving |
| **episia.dhis2**         | Experimental | Core endpoints tested; some features pending  |
| **episia.simulation**    | Placeholder  | Not shipped yet; stochastic models in v0.2    |
| **episia.compatibility** | Placeholder  | Not shipped yet; R/OpenEpi interop in v0.2    |

Subscribe to [releases](https://github.com/Xcept-Health/episia/releases) for migration guides.

---

## Roadmap

| Version         | Focus                                   | Target     | Status   |
| --------------- | --------------------------------------- | ---------- | -------- |
| **0.1.0** | Core models, stats, viz, DHIS2 adapter  | March 2026 | Complete |
| **0.1.1** | Bug fixes, docs                         | April 2026 | Complete |
| **0.1.4** | Fixes from the pyOpenSci review         | Dec 2026   | Complete |
| **0.2.0** | Stochastic models, expanded DHIS2       | 2027       | Planned  |
| **0.3.0** | Spatial epidemiology, Bayesian methods  | 2027       | Planned  |
| **0.4.0** | Real-time forecasting, ensemble methods | 2027       | Planned  |
| **1.0.0** | Stable API                              | 2027       | Roadmap  |

**Known Limitations (v0.1.4):**

- Stochastic, network and spatial models are not available yet
- mypy type checking runs in CI as an informative check; full typing is planned for 0.1.5
- DHIS2 client covers POST/GET cases and basic metadata
- Browser plotter (36% coverage) is experimental; use Plotly or Matplotlib


---

## Citation

A preprint describing Episia is available on medRxiv:

> Ouedraogo FAS. *Episia: An Open-Source Python Library for Epidemiological Surveillance, Modeling, and Biostatistics in Resource-Limited Settings.* medRxiv 2026. https://doi.org/10.64898/2026.04.17.26350337

If you use Episia in your research, please cite it as:

**BibTeX:**

```bibtex
@article{ouedraogo2026episia_preprint,
  author  = {Ouedraogo, Fildouind{\'e} Ariel Shadrac},
  title   = {Episia: An Open-Source Python Library for Epidemiological
             Surveillance, Modeling, and Biostatistics in Resource-Limited Settings},
  journal = {medRxiv},
  year    = {2026},
  doi     = {10.64898/2026.04.17.26350337},
  url     = {https://doi.org/10.64898/2026.04.17.26350337},
  note    = {Preprint}
}
```

```bibtex
@software{ouedraogo2026episia,
  author = {Ouedraogo, Fildouindé Ariel Shadrac},
  title = {Episia: Open-source epidemiology and biostatistics for {P}ython},
  year = {2026},
  doi = {10.5281/zenodo.19429373},
  url = {https://doi.org/10.5281/zenodo.19429373},
  note = {Source code: https://github.com/Xcept-Health/episia},
  version = {0.1.4},
  organization = {Xcept-Health},
  address = {Ouagadougou, Burkina Faso}
}
```

**Vancouver:**

```
Ouedraogo FAS. Episia: Open-source epidemiology and biostatistics for Python [Computer software]. Version 0.1.4. Ouagadougou: Xcept-Health; 2026. Available from: https://doi.org/10.5281/zenodo.19429373
```

**APA:**

```
Ouedraogo, F. A. S. (2026). Episia: Open-source epidemiology and biostatistics for Python (Version 0.1.4) [Computer software]. Xcept-Health. https://doi.org/10.5281/zenodo.19429373
```

**MLA:**

```
Ouedraogo, Fildouindé Ariel Shadrac. "Episia: Open-source epidemiology and biostatistics for Python." Version 0.1.4, Xcept-Health, 2026, https://doi.org/10.5281/zenodo.19429373.
```

---

## About

**Author:** Fildouindé Ariel Shadrac Ouedraogo
**ORCID:** [0009-0003-3419-5985](https://orcid.org/0009-0003-3419-5985)
**Organization:** [Xcept-Health](https://xcept-health.com), Ouagadougou, Burkina Faso
**Affiliation:** Independent Researcher, Burkina Faso; Xcept-Health, Ouagadougou, Burkina Faso
**GitHub:** [@arielshadrac](https://github.com/arielshadrac)

**Validation:** Reference tests against statsmodels, SciPy and R ([notebook](examples/validation.ipynb))
**Funding:** Independent research, supported by Xcept-Health initiative
**Language:** English (code, documentation, tests)

Episia is an open-source health informatics project developed independently in Ouagadougou,
Burkina Faso, and supported by Xcept-Health. It is built for analyses that run on one laptop
with an unreliable connection, wherever that happens.

---

## Contributing

Contributions are welcome. Please open an issue before submitting a pull request.

```bash
git clone https://github.com/Xcept-Health/episia.git
cd episia
pip install -e ".[dev]"
pytest tests/ -v
```

**Code style:** `black` + `isort`. Type hints required for all public functions. Tests required for all new features (target: 85% coverage).

**Report bugs:** [GitHub Issues](https://github.com/Xcept-Health/episia/issues)
**Discuss ideas:** [GitHub Discussions](https://github.com/Xcept-Health/episia/discussions)

---

## Support

- **Documentation:** [episia.readthedocs.io](https://episia.readthedocs.io)
- **Examples:** [Examples directory](examples/)
- **Validation:** [Validation notebook](examples/validation.ipynb)
- **Issues:** [GitHub Issues](https://github.com/Xcept-Health/episia/issues)
- **Discussions:** [GitHub Discussions](https://github.com/Xcept-Health/episia/discussions)

---

## Scientific References

- Kermack, W.O. & McKendrick, A.G. (1927). *A Contribution to the Mathematical Theory of Epidemics.* Proc. Royal Society A, 115, 700-721.
- Anderson, R.M. & May, R.M. (1991). *Infectious Diseases of Humans.* Oxford University Press.
- OpenEpi. (2013). *Open Source Epidemiologic Statistics for Public Health.* [openepi.com](https://openepi.com)
- Dean, A.G. et al. (2013). *Epi Info.* CDC Atlanta.
- Wilson, E.B. (1927). *Probable Inference, the Law of Succession, and Statistical Inference.* JASA, 22(158), 209-212.
- Wong, B. (2011). *Points of view: Color blindness.* Nature Methods, 8, 441.
- Cori, A. et al. (2013). *A new framework and software to estimate time-varying reproduction numbers.* AJE, 178(9), 1505-1512.
- World Health Organization. (2014). *Control of epidemic meningococcal disease: WHO practical guidelines.*

---

## License

MIT Licensesee [LICENSE](LICENSE.txt) for details.

Copyright © 2026 Xcept-Health

---

## FAQ

**Q: How are the results validated?**
A: Each statistical result is compared with an independent implementation (statsmodels, SciPy, R or an analytic solution), never with Episia's own output. These comparisons run as tests on every commit; see [Validation](#validation) and the [validation notebook](examples/validation.ipynb). Episia uses the same classical methods as OpenEpi, and the docstrings say where conventions differ.

**Q: Can I use this in production?**
A: Episia is in alpha. The statistical functions are checked against reference implementations, but the API may still change before 1.0. See the [API Stability](#api-stability) section and pin the version you validated.

**Q: How do I contribute?**
A: Fork, create a feature branch, add tests, and submit a PR. See [Contributing](#contributing) section.

**Q: Is there a GUI?**
A: Not yet. Episia is a Python library; Jupyter notebooks work well. To try it without installing anything, use the [in-browser playground](https://xcept-health.github.io/episia#try).

**Q: Does it work offline?**
A: Yes. Nothing is downloaded at runtime and HTML reports embed plotly.js. Only the DHIS2 client needs a connection, to fetch data.

**Q: What Python versions are supported?**
A: Python 3.10 to 3.14, tested in CI. See [pyproject.toml](pyproject.toml).

---

<div align="center">
