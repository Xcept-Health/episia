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