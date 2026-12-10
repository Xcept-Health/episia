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
