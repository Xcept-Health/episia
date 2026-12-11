"""
Reference tests: Episia results checked against independent implementations
(statsmodels, scipy) or closed-form values, not against Episia's own output.

Added in response to the pyOpenSci review (Xcept-Health/episia#14, #15).
"""

import pytest
from statsmodels.stats.proportion import proportion_confint

from episia.stats.descriptive import proportion_ci

# Episia method name -> statsmodels method name
PROPORTION_METHODS = {
    "wilson": "wilson",
    "clopper_pearson": "beta",
    "agresti_coull": "agresti_coull",
    "jeffreys": "jeffreys",
    "wald": "normal",
}

# Includes the edge cases 0 and n successes, where Clopper-Pearson was wrong.
PROPORTION_CASES = [(0, 10), (10, 10), (1, 10), (45, 200), (3, 7),
                    (199, 200), (0, 1), (1, 1)]


@pytest.mark.parametrize("confidence", [0.90, 0.95, 0.99])
@pytest.mark.parametrize("k,n", PROPORTION_CASES)
@pytest.mark.parametrize("method,sm_method", PROPORTION_METHODS.items())
def test_proportion_ci_matches_statsmodels(method, sm_method, k, n, confidence):
    result = proportion_ci(k, n, method=method, confidence=confidence)
    lo, hi = proportion_confint(k, n, alpha=1 - confidence, method=sm_method)
    if sm_method == "normal":  # Episia clips the Wald interval to [0, 1]
        lo, hi = max(lo, 0.0), min(hi, 1.0)
    assert result.ci_lower == pytest.approx(lo, abs=1e-6)
    assert result.ci_upper == pytest.approx(hi, abs=1e-6)


@pytest.mark.parametrize("name", ["exact", "Clopper-Pearson", "CLOPPER_PEARSON"])
def test_proportion_ci_exact_aliases(name):
    expected = proportion_ci(5, 10, method="clopper_pearson")
    result = proportion_ci(5, 10, method=name)
    assert (result.ci_lower, result.ci_upper) == (expected.ci_lower,
                                                  expected.ci_upper)


def test_proportion_ci_unknown_method_raises():
    with pytest.raises(ValueError, match="Unknown method"):
        proportion_ci(5, 10, method="not-a-method")

# --------------------------------------------------------------------------- #
#  Risk ratio and odds ratio (Xcept-Health/episia#14, #15)
# --------------------------------------------------------------------------- #

import math  # noqa: E402

from statsmodels.stats.contingency_tables import Table2x2 as SMTable2x2  # noqa: E402

from episia.stats.contingency import Table2x2  # noqa: E402

# Episia layout (a, b, c, d) = exposed cases, unexposed cases,
# exposed non-cases, unexposed non-cases. statsmodels puts exposure in rows.
TABLES_2X2 = [(40, 10, 20, 30), (10, 20, 30, 40), (12, 5, 88, 95),
              (3, 9, 47, 41), (150, 90, 850, 910)]


def _sm(a, b, c, d):
    return SMTable2x2([[a, c], [b, d]])


@pytest.mark.parametrize("confidence", [0.90, 0.95, 0.99])
@pytest.mark.parametrize("cells", TABLES_2X2)
def test_risk_ratio_wald_matches_statsmodels(cells, confidence):
    result = Table2x2(*cells).risk_ratio(confidence=confidence)
    ref = _sm(*cells)
    lo, hi = ref.riskratio_confint(alpha=1 - confidence)
    assert result.estimate == pytest.approx(ref.riskratio, rel=1e-10)
    assert result.ci_lower == pytest.approx(lo, rel=1e-8)
    assert result.ci_upper == pytest.approx(hi, rel=1e-8)
    assert result.p_value == pytest.approx(ref.log_riskratio_pvalue(), rel=1e-8)


@pytest.mark.parametrize("confidence", [0.90, 0.95, 0.99])
@pytest.mark.parametrize("cells", TABLES_2X2)
def test_odds_ratio_wald_matches_statsmodels(cells, confidence):
    result = Table2x2(*cells).odds_ratio(confidence=confidence)
    ref = _sm(*cells)
    lo, hi = ref.oddsratio_confint(alpha=1 - confidence)
    assert result.estimate == pytest.approx(ref.oddsratio, rel=1e-10)
    assert result.ci_lower == pytest.approx(lo, rel=1e-8)
    assert result.ci_upper == pytest.approx(hi, rel=1e-8)
    assert result.p_value == pytest.approx(ref.log_oddsratio_pvalue(), rel=1e-8)


@pytest.mark.parametrize("measure", ["risk_ratio", "odds_ratio"])
def test_p_value_does_not_depend_on_confidence_level(measure):
    table = Table2x2(40, 10, 20, 30)
    p90 = getattr(table, measure)(confidence=0.90).p_value
    p99 = getattr(table, measure)(confidence=0.99).p_value
    assert p90 == pytest.approx(p99, rel=1e-12)


def test_odds_ratio_exact_matches_r_fisher_test():
    # R: fisher.test(matrix(c(3, 1, 1, 3), 2))  (Fisher's tea-tasting data)
    # p = 0.4857, 95% CI 0.2117329 to 621.9337505
    result = Table2x2(3, 1, 1, 3).odds_ratio(method="exact")
    assert result.p_value == pytest.approx(0.4857143, rel=1e-6)
    assert result.ci_lower == pytest.approx(0.2117329, rel=1e-4)
    assert result.ci_upper == pytest.approx(621.9337505, rel=1e-2)


def test_odds_ratio_exact_differs_from_woolf():
    table = Table2x2(3, 1, 1, 3)
    exact = table.odds_ratio(method="exact")
    woolf = table.odds_ratio(method="wald")
    assert (exact.ci_lower, exact.ci_upper) != pytest.approx((woolf.ci_lower, woolf.ci_upper))


def test_risk_ratio_score_uses_confidence_level():
    table = Table2x2(40, 10, 20, 30)
    narrow = table.risk_ratio(method="score", confidence=0.90)
    wide = table.risk_ratio(method="score", confidence=0.99)
    assert wide.ci_lower < narrow.ci_lower < narrow.estimate < narrow.ci_upper < wide.ci_upper


def test_risk_ratio_rejects_exact():
    with pytest.raises(ValueError):
        Table2x2(40, 10, 20, 30).risk_ratio(method="exact")


def test_zero_cell_gives_finite_ci_not_inf_inf():
    # b = 0: RR is infinite, but the corrected CI must be finite
    result = Table2x2(10, 0, 5, 5).risk_ratio()
    assert math.isinf(result.estimate)
    assert math.isfinite(result.ci_lower) and math.isfinite(result.ci_upper)


def test_no_cases_gives_undefined_ratio_and_not_significant():
    result = Table2x2(0, 0, 5, 5).risk_ratio()
    assert math.isnan(result.estimate)
    assert result.significant is False
    assert result.p_value is None


# --------------------------------------------------------------------------- #
#  Mantel-Haenszel (Xcept-Health/episia#13)
# --------------------------------------------------------------------------- #

from statsmodels.stats.contingency_tables import StratifiedTable as SMStratified  # noqa: E402

from episia.stats.stratified import mantel_haenszel_or  # noqa: E402
from episia.stats.stratified import test_effect_modification as effect_modification  # noqa: E402

STRATA_SETS = [
    [(18, 8, 26, 22), (12, 4, 5, 10)],          # validation notebook strata
    [(10, 20, 30, 40), (15, 25, 35, 45)],
    [(30, 12, 70, 88), (8, 10, 92, 90), (22, 9, 78, 91)],
]


def _sm_strata(strata):
    # statsmodels: exposure in rows, cases in the first column
    return SMStratified([[[a, c], [b, d]] for a, b, c, d in strata])


@pytest.mark.parametrize("confidence", [0.90, 0.95])
@pytest.mark.parametrize("strata", STRATA_SETS)
def test_mantel_haenszel_matches_statsmodels(strata, confidence):
    result = mantel_haenszel_or([Table2x2(*s) for s in strata], confidence=confidence)
    ref = _sm_strata(strata)
    lo, hi = ref.oddsratio_pooled_confint(alpha=1 - confidence)
    assert result.common_or == pytest.approx(ref.oddsratio_pooled, rel=1e-10)
    assert result.or_ci[0] == pytest.approx(lo, rel=1e-8)      # Robins-Greenland-Breslow
    assert result.or_ci[1] == pytest.approx(hi, rel=1e-8)
    assert result.common_rr == pytest.approx(ref.riskratio_pooled, rel=1e-10)
    assert result.chi2_mh == pytest.approx(ref.test_null_odds(correction=False).statistic, rel=1e-8)
    bd = ref.test_equal_odds(adjust=False)
    assert result.breslow_day == pytest.approx(bd.statistic, rel=1e-6)
    assert result.breslow_day_p_value == pytest.approx(bd.pvalue, rel=1e-6)


def test_mantel_haenszel_rr_on_notebook_strata():
    # Reviewer's check: statsmodels and OpenEpi give 1.83 (Episia 0.1.3 gave 1.49)
    result = mantel_haenszel_or([Table2x2(18, 8, 26, 22), Table2x2(12, 4, 5, 10)])
    assert result.common_rr == pytest.approx(1.8297, abs=1e-4)


@pytest.mark.parametrize("cells", TABLES_2X2)
def test_mantel_haenszel_single_stratum_reduces_to_crude(cells):
    # With one stratum, the Greenland-Robins variances reduce to the Katz (RR)
    # and Wald (RD) variances of the crude table.
    table = Table2x2(*cells)
    result = mantel_haenszel_or([table])
    rr = table.risk_ratio()
    rd = table.risk_difference()
    assert result.rr_ci == pytest.approx((rr.ci_lower, rr.ci_upper), rel=1e-10)
    assert result.common_rd == pytest.approx(rd["estimate"], rel=1e-10)
    assert result.rd_ci == pytest.approx((rd["ci_lower"], rd["ci_upper"]), rel=1e-10)


def test_mantel_haenszel_zero_cells_do_not_crash():
    result = mantel_haenszel_or([Table2x2(0, 3, 10, 7), Table2x2(5, 0, 5, 10)])
    assert math.isfinite(result.common_or)
    assert result.or_ci[0] < result.common_or < result.or_ci[1]


def test_breslow_day_is_not_woolf():
    strata = [Table2x2(*s) for s in STRATA_SETS[2]]
    bd = effect_modification(strata, method="breslow_day")
    woolf = effect_modification(strata, method="woolf")
    assert bd["statistic"] != pytest.approx(woolf["statistic"])


# --------------------------------------------------------------------------- #
#  Other formulas from Xcept-Health/episia#14
# --------------------------------------------------------------------------- #

import warnings  # noqa: E402

import numpy as np  # noqa: E402
import statsmodels.api as sm  # noqa: E402
from scipy.stats import chi2_contingency  # noqa: E402
from statsmodels.stats.proportion import confint_proportions_2indep  # noqa: E402

from episia.stats.diagnostic import diagnostic_test_2x2, likelihood_ratio_ci  # noqa: E402
from episia.stats.regression import logistic_regression  # noqa: E402
from episia.stats.samplesize import fleiss_correction  # noqa: E402

DIAGNOSTIC_TABLES = [(80, 10, 20, 90), (30, 40, 70, 60), (45, 5, 5, 45), (12, 30, 8, 50)]


@pytest.mark.parametrize("tp,fp,fn,tn", DIAGNOSTIC_TABLES)
def test_likelihood_ratio_ci_matches_statsmodels(tp, fp, fn, tn):
    # Covers LR+ below 1 and LR- above 1, where 0.1.3 used the wrong variance
    res = diagnostic_test_2x2(tp, fp, fn, tn)
    for lr, x1, x0, kind in [(res.lr_positive, tp, fp, "positive"),
                             (res.lr_negative, fn, tn, "negative")]:
        lo, hi = likelihood_ratio_ci(lr, tp, fp, fn, tn)
        ref = confint_proportions_2indep(x1, tp + fn, x0, fp + tn,
                                         compare="ratio", method="log")
        assert (lo, hi) == pytest.approx(ref, rel=1e-10), kind


@pytest.mark.parametrize("cells", TABLES_2X2 + [(5, 0, 1, 4), (3, 3, 4, 4)])
def test_yates_chi_square_matches_scipy(cells):
    a, b, c, d = cells
    ref = chi2_contingency([[a, b], [c, d]], correction=True)
    result = Table2x2(*cells).chi_square(correction=True)
    assert result["chi2"] == pytest.approx(ref[0], rel=1e-10, abs=1e-12)
    assert result["p_value"] == pytest.approx(ref[1], rel=1e-10)


def test_fleiss_correction_formula():
    # n' = n/4 (1 + sqrt(1 + 4 / (n |p1 - p2|)))^2 with equal groups
    n, p1, p2 = 141.0, 0.4615, 0.30
    expected = np.ceil(n / 4 * (1 + np.sqrt(1 + 4 / (n * abs(p1 - p2)))) ** 2)
    assert fleiss_correction(n, p1=p1, p2=p2) == expected


def test_fleiss_correction_needs_proportions():
    with pytest.raises(ValueError):
        fleiss_correction(100)


@pytest.fixture
def logistic_sample():
    rng = np.random.default_rng(42)
    X = rng.normal(size=(300, 2))
    y = (rng.random(300) < 1 / (1 + np.exp(-(0.5 + 1.2 * X[:, 0] - 0.8 * X[:, 1])))).astype(float)
    return X, y


@pytest.mark.parametrize("method", ["irls", "newton"])
def test_logistic_regression_matches_statsmodels(logistic_sample, method):
    X, y = logistic_sample
    result = logistic_regression(X, y, method=method)
    ref = sm.Logit(y, sm.add_constant(X)).fit(disp=0)
    assert result.convergence
    assert result.coefficients == pytest.approx(ref.params, rel=1e-6)
    assert result.log_likelihood == pytest.approx(ref.llf, rel=1e-8)


def test_logistic_regression_warns_when_not_converged():
    # Perfect separation: the MLE does not exist
    X = np.array([[0.0], [1.0], [2.0], [3.0], [4.0], [5.0]])
    y = np.array([0.0, 0.0, 0.0, 1.0, 1.0, 1.0])
    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        result = logistic_regression(X, y, method="newton", max_iter=25)
    assert not result.convergence
    assert any("did not converge" in str(w.message) for w in caught)


# --------------------------------------------------------------------------- #
#  Compartmental models (Xcept-Health/episia#16)
# --------------------------------------------------------------------------- #

from scipy.optimize import brentq  # noqa: E402

from episia.models import SEIRDModel, SIRModel  # noqa: E402
from episia.models.calibration import ModelCalibrator  # noqa: E402
from episia.models.parameters import SEIRDParameters, SIRParameters  # noqa: E402


@pytest.mark.parametrize("r0", [1.5, 2.0, 3.0])
def test_sir_final_size_matches_analytic(r0):
    # z = 1 - exp(-R0 z) for a fully susceptible population (I0 negligible)
    expected = brentq(lambda z: z - 1 + np.exp(-r0 * z), 1e-9, 1)
    params = SIRParameters(N=10_000_000, I0=1, beta=0.1 * r0, gamma=0.1, t_span=(0, 1500))
    result = SIRModel(params).run()
    assert result.final_size == pytest.approx(expected, rel=1e-4)


def test_seird_final_size_includes_deaths():
    params = SEIRDParameters(N=1_000_000, I0=10, E0=50, beta=0.35, sigma=1 / 5.2,
                             gamma=1 / 14, mu=0.01, t_span=(0, 365))
    result = SEIRDModel(params).run()
    S, R, D = (result.compartments[k] for k in ("S", "R", "D"))
    assert result.final_size == pytest.approx(1 - S[-1] / 1_000_000, rel=1e-9)
    assert result.final_size > R[-1] / 1_000_000 + 0.5 * D[-1] / 1_000_000
    assert result.final_size == pytest.approx(0.9855, abs=1e-3)   # reviewer's 98.6%


def test_default_run_length_is_one_year():
    assert SIRParameters(N=1000, I0=1).t_span == (0.0, 365.0)


def test_warns_when_epidemic_still_ongoing():
    slow = SIRParameters(N=1_000_000, I0=10, beta=0.15, gamma=0.1, t_span=(0, 160))
    with pytest.warns(RuntimeWarning, match="still ongoing"):
        SIRModel(slow).run()
    with warnings.catch_warnings():
        warnings.simplefilter("error")
        SIRModel(SIRParameters(N=1_000_000, I0=10, beta=0.15, gamma=0.1,
                               t_span=(0, 1000))).run()


def test_calibration_recovers_parameters_from_weekly_incidence():
    true = SIRModel(SIRParameters(N=50_000, I0=5, beta=0.45, gamma=0.25, t_span=(0, 140))).run()
    days = np.arange(7, 141, 7)
    S = np.interp(np.r_[0, days], true.t, true.compartments["S"])
    weekly_cases = -np.diff(S)               # new infections per week, no noise
    calibrator = ModelCalibrator(
        SIRModel, SIRParameters,
        fixed_params=dict(N=50_000, I0=5, t_span=(0, 140)),
        fit_params={"beta": (0.05, 1.0), "gamma": (0.05, 0.5)},
        loss="poisson",
    )
    fit = calibrator.fit(days, {"incidence": weekly_cases})
    assert fit.parameters["beta"] == pytest.approx(0.45, rel=0.02)
    assert fit.parameters["gamma"] == pytest.approx(0.25, rel=0.02)


# --------------------------------------------------------------------------- #
#  Data loading, alerts, reports and plots (episia#17, #18, #19, #21)
# --------------------------------------------------------------------------- #

import re  # noqa: E402

import matplotlib  # noqa: E402
import pandas as pd  # noqa: E402

from episia import viz  # noqa: E402
from episia.api.reporting import report_from_result  # noqa: E402
from episia.data.io import read_csv  # noqa: E402
from episia.data.surveillance import AlertEngine, SurveillanceDataset  # noqa: E402
from episia.stats.contingency import risk_ratio  # noqa: E402

matplotlib.use("Agg")


def test_loader_keeps_counts_numeric(tmp_path):
    path = tmp_path / "cases.csv"
    path.write_text("date,cases\n" + "".join(f"2024-01-{d:02d},{d % 5 + 1}\n" for d in range(1, 29)))
    df = read_csv(path).df
    assert pd.api.types.is_integer_dtype(df["cases"])
    assert df["cases"].sum() == sum(d % 5 + 1 for d in range(1, 29))
    assert df["cases"].iloc[0] - df["cases"].iloc[3] < 0      # no unsigned wrap-around


def test_loader_keeps_missing_values_for_clean(tmp_path):
    path = tmp_path / "cases.csv"
    path.write_text("date,cases\n2024-01-01,3\n2024-01-02,\n2024-01-03,5\n")
    dataset = read_csv(path)
    assert dataset.df["cases"].isna().sum() == 1
    assert len(dataset.clean().df) == 2


def _daily_poisson(years=(2020, 2023), mean=5, seed=0):
    rng = np.random.default_rng(seed)
    dates = pd.date_range(f"{years[0]}-01-01", f"{years[1]}-12-31", freq="D")
    return pd.DataFrame({"date": dates, "cases": rng.poisson(mean, len(dates))})


def test_endemic_channel_uses_weekly_totals():
    ds = SurveillanceDataset(_daily_poisson())
    channel = ds.endemic_channel()
    # Weekly totals of Poisson(5) per day are about 35, not about 5
    assert 25 < np.median(channel["p_mid"]) < 45


def test_endemic_alerts_do_not_flag_every_week_of_noise():
    ds = SurveillanceDataset(_daily_poisson())
    alerts = AlertEngine(ds).run(use_endemic_channel=True, zscore_threshold=99)
    n_weeks = len(ds.aggregate("W"))
    flagged = sum(a.kind == "endemic_channel" for a in alerts)
    assert flagged < 0.5 * n_weeks                     # about 25% above a P75


def test_completeness_keeps_last_period_when_dates_are_period_starts():
    df = pd.DataFrame({"date": pd.date_range("2024-01-01", "2024-12-01", freq="MS"), "cases": 1})
    result = SurveillanceDataset(df).completeness()
    assert result["expected_periods"] == 12
    assert result["completeness_rate"] == 1.0


def test_report_is_offline_and_shows_the_result():
    html = report_from_result(risk_ratio(40, 10, 20, 30), title="RR").to_html()
    assert not re.findall(r"<script[^>]+src=", html)    # no external script
    assert "Plotly.newPlot" in html                    # the figure is there
    assert "<pre><code></code></pre>" not in html      # summary line not empty
    assert "Risk Ratio: 2.667" in html


@pytest.mark.parametrize("backend", ["plotly", "matplotlib"])
def test_forest_plot_accepts_mantel_haenszel_and_regression(backend, logistic_sample):
    from episia.stats.regression import logistic_regression
    mh = mantel_haenszel_or([Table2x2(18, 8, 26, 22), Table2x2(12, 4, 5, 10)])
    X, y = logistic_sample
    viz.plot_forest(mh, backend=backend)
    viz.plot_forest(logistic_regression(X, y), backend=backend)


def test_plotly_forest_markers_and_bars_share_one_scale(logistic_sample):
    from episia.stats.regression import logistic_regression
    X, y = logistic_sample
    fig = viz.plot_forest(logistic_regression(X, y))
    lines = [t for t in fig.data if t.mode == "lines"]
    markers = [t for t in fig.data if t.mode == "markers"]
    for line, marker in zip(lines, markers):
        assert min(line.x) <= marker.x[0] <= max(line.x)


def test_contingency_and_animated_roc_plots_do_not_crash():
    from episia.stats.diagnostic import roc_analysis
    viz.plot_contingency(Table2x2(40, 10, 20, 30))
    rng = np.random.default_rng(0)
    y = rng.integers(0, 2, 200)
    viz.plot_roc(roc_analysis(y, y + rng.normal(0, 1, 200)), animate=True)


def test_matplotlib_plots_leave_rcparams_unchanged():
    import matplotlib.pyplot as plt
    before = dict(plt.rcParams)
    viz.plot_forest(risk_ratio(40, 10, 20, 30), backend="matplotlib")
    assert dict(plt.rcParams) == before


def test_set_theme_reaches_episia_figures():
    from episia import epi
    try:
        epi.set_theme("dark")
        dark = viz.plot_forest(risk_ratio(40, 10, 20, 30)).layout.paper_bgcolor
        epi.set_theme("scientific")
        light = viz.plot_forest(risk_ratio(40, 10, 20, 30)).layout.paper_bgcolor
    finally:
        epi.set_theme("scientific")
    assert dark != light


# --------------------------------------------------------------------------- #
#  Points from Xcept-Health/episia#23
# --------------------------------------------------------------------------- #

from scipy import stats as _scipy_stats  # noqa: E402

from episia.stats.time_series import reproductive_number  # noqa: E402


def test_star_import_works():
    namespace = {}
    exec("from episia import *", namespace)
    assert "SIRModel" in namespace and "plot_incidence" in namespace


def test_p_values_keep_precision_for_large_tables():
    # 1 - cdf rounds to 0.0; the survival function keeps the tiny p-value
    chi = Table2x2(900, 100, 100, 900).chi_square(correction=False)
    assert 0 < chi["p_value"] < 1e-100
    assert chi["p_value"] == pytest.approx(_scipy_stats.chi2.sf(chi["chi2"], 1), rel=1e-10)


@pytest.mark.parametrize("true_r", [0.8, 1.5, 2.0])
def test_cori_estimator_recovers_r_on_a_renewal_process(true_r):
    n, mean, sd = 120, 5.0, 2.5
    shape, scale = (mean / sd) ** 2, sd**2 / mean
    w = np.diff(_scipy_stats.gamma.cdf(np.arange(n + 1), a=shape, scale=scale))
    w /= w.sum()
    incidence = np.zeros(n)
    incidence[0] = 1000.0
    for t in range(1, n):
        incidence[t] = true_r * sum(incidence[t - s] * w[s - 1] for s in range(1, t + 1))
    rt = reproductive_number(incidence, serial_interval=mean, serial_interval_sd=sd)
    assert rt[60] == pytest.approx(true_r, rel=0.02)


# Population attributable fraction (#14): checked against its definition,
# (I - I0) / I, and against Miettinen's case-based formula.
@pytest.mark.parametrize("a,b,c,d", [(40, 10, 20, 30), (12, 87, 2988, 2913), (30, 10, 70, 90)])
def test_population_attributable_fraction_definition(a, b, c, d):
    table = Table2x2(a, b, c, d)
    n = a + b + c + d
    overall_risk, unexposed_risk = (a + b) / n, b / (b + d)
    expected = (overall_risk - unexposed_risk) / overall_risk
    rr = (a / (a + c)) / (b / (b + d))
    paf = table.attributable_fraction_population()
    assert paf == pytest.approx(expected, rel=1e-12)
    assert paf == pytest.approx(a / (a + b) * (rr - 1) / rr, rel=1e-12)
