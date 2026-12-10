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
