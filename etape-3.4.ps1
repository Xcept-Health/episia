# Episia - etape 3.4 : Newton, rapports de vraisemblance, Fleiss, Yates (#14)
# A lancer depuis la racine du depot :  powershell -ExecutionPolicy Bypass -File etape-3.4.ps1
if (-not (Test-Path 'pyproject.toml')) { 'Lance ce script depuis la racine du depot Episia.'; exit 1 }
$utf8 = New-Object System.Text.UTF8Encoding $false
$ok = 0; $bad = 0
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
import math
import numpy as np
from typing import Tuple, Optional, Dict, List
'@
$b = @'
import math
import warnings
import numpy as np
from scipy.special import expit
from typing import Tuple, Optional, Dict, List
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    else:
        raise ValueError(f"Unknown method: {method}")
'@
$b = @'
    else:
        raise ValueError(f"Unknown method: {method}")
    if not converged:
        warnings.warn(
            f"Logistic regression did not converge in {max_iter} iterations "
            "(possible separation); estimates may be unreliable.",
            RuntimeWarning, stacklevel=2,
        )
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
def _irls_logistic(
    X: np.ndarray,
    y: np.ndarray,
    beta_init: np.ndarray,
    max_iter: int,
    tol: float
) -> Tuple[np.ndarray, bool, int, float]:
    """
    Iteratively Reweighted Least Squares for logistic regression.
    """
    beta = beta_init.copy()
    n_obs = X.shape[0]
    
    for iteration in range(max_iter):
        # Current predictions
        linear_predictor = X @ beta
        p = 1 / (1 + np.exp(-linear_predictor))
        
        # Avoid extreme probabilities
        p = np.clip(p, 1e-10, 1 - 1e-10)
        
        # Weights and working response
        W = np.diag(p * (1 - p))
        z = linear_predictor + (y - p) / (p * (1 - p))
        
        # Update beta
        XTW = X.T @ W
        XTWX = XTW @ X
        XTWz = XTW @ z
        
        try:
            beta_new = np.linalg.solve(XTWX, XTWz)
        except np.linalg.LinAlgError:
            # Use pseudo-inverse if singular
            beta_new = np.linalg.pinv(XTWX) @ XTWz
        
        # Check convergence
        if np.max(np.abs(beta_new - beta)) < tol:
            beta = beta_new
            break
        
        beta = beta_new
    
    # Calculate log-likelihood
    linear_predictor = X @ beta
    p = 1 / (1 + np.exp(-linear_predictor))
    p = np.clip(p, 1e-10, 1 - 1e-10)
    log_likelihood = np.sum(y * np.log(p) + (1 - y) * np.log(1 - p))
    
    converged = iteration < max_iter - 1
    
    return beta, converged, iteration + 1, log_likelihood


def _newton_logistic(
    X: np.ndarray,
    y: np.ndarray,
    beta_init: np.ndarray,
    max_iter: int,
    tol: float
) -> Tuple[np.ndarray, bool, int, float]:
    """
    Newton-Raphson method for logistic regression.
    """
    beta = beta_init.copy()
    
    for iteration in range(max_iter):
        linear_predictor = X @ beta
        p = 1 / (1 + np.exp(-linear_predictor))
        p = np.clip(p, 1e-10, 1 - 1e-10)
        
        # Gradient
        gradient = X.T @ (y - p)
        
        # Hessian
        W = np.diag(p * (1 - p))
        hessian = -X.T @ W @ X
        
        try:
            # Newton update
            delta = np.linalg.solve(-hessian, gradient)
        except np.linalg.LinAlgError:
            # Use gradient descent if Hessian is singular
            delta = 0.01 * gradient
        
        beta_new = beta - delta
        
        # Check convergence
        if np.max(np.abs(beta_new - beta)) < tol:
            beta = beta_new
            break
        
        beta = beta_new
    
    # Log-likelihood
    linear_predictor = X @ beta
    p = 1 / (1 + np.exp(-linear_predictor))
    p = np.clip(p, 1e-10, 1 - 1e-10)
    log_likelihood = np.sum(y * np.log(p) + (1 - y) * np.log(1 - p))
    
    converged = iteration < max_iter - 1
    
    return beta, converged, iteration + 1, log_likelihood
'@
$b = @'
def _logistic_log_likelihood(X: np.ndarray, y: np.ndarray, beta: np.ndarray) -> float:
    """Binomial log-likelihood of a logistic model."""
    p = np.clip(expit(X @ beta), 1e-10, 1 - 1e-10)
    return float(np.sum(y * np.log(p) + (1 - y) * np.log(1 - p)))


def _irls_logistic(
    X: np.ndarray,
    y: np.ndarray,
    beta_init: np.ndarray,
    max_iter: int,
    tol: float
) -> Tuple[np.ndarray, bool, int, float]:
    """
    Iteratively Reweighted Least Squares for logistic regression.
    """
    beta = beta_init.copy()
    converged = False
    for iteration in range(max_iter):
        linear_predictor = X @ beta
        p = np.clip(expit(linear_predictor), 1e-10, 1 - 1e-10)
        w = p * (1 - p)
        z = linear_predictor + (y - p) / w
        XTW = X.T * w
        try:
            beta_new = np.linalg.solve(XTW @ X, XTW @ z)
        except np.linalg.LinAlgError:
            beta_new = np.linalg.pinv(XTW @ X) @ (XTW @ z)
        step = np.max(np.abs(beta_new - beta))
        beta = beta_new
        if step < tol:
            converged = True
            break

    return beta, converged, iteration + 1, _logistic_log_likelihood(X, y, beta)


def _newton_logistic(
    X: np.ndarray,
    y: np.ndarray,
    beta_init: np.ndarray,
    max_iter: int,
    tol: float
) -> Tuple[np.ndarray, bool, int, float]:
    """
    Newton-Raphson method for logistic regression.

    Each step solves I(beta) delta = U(beta), with U the score (gradient of
    the log-likelihood) and I the observed information (minus the Hessian),
    then moves uphill: beta <- beta + delta.
    """
    beta = beta_init.copy()
    converged = False
    for iteration in range(max_iter):
        p = np.clip(expit(X @ beta), 1e-10, 1 - 1e-10)
        gradient = X.T @ (y - p)
        information = (X.T * (p * (1 - p))) @ X
        try:
            delta = np.linalg.solve(information, gradient)
        except np.linalg.LinAlgError:
            delta = np.linalg.pinv(information) @ gradient
        beta = beta + delta
        if np.max(np.abs(delta)) < tol:
            converged = True
            break

    return beta, converged, iteration + 1, _logistic_log_likelihood(X, y, beta)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        convergence=iteration < max_iter - 1,
        iterations=iteration + 1
'@
$b = @'
        convergence=bool(np.max(np.abs(delta)) < tol),
        iterations=iteration + 1
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/diagnostic.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
def likelihood_ratio_ci(
    lr: float,
    tp: int,
    fp: int,
    fn: int,
    tn: int,
    confidence: float = 0.95
) -> Tuple[float, float]:
    """
    Calculate confidence interval for likelihood ratio.
    
    Args:
        lr: Likelihood ratio (positive or negative)
        tp, fp, fn, tn: 2x2 table counts
        confidence: Confidence level
        
    Returns:
        Tuple of (lower, upper) CI bounds
    """
    if lr <= 0:
        return 0.0, 0.0
    
    # Log transformation for CI
    log_lr = np.log(lr)
    
    if lr == float('inf'):
        # Handle infinite LR
        return float('inf'), float('inf')
    
    # Standard error on log scale
    if lr > 1:  # Positive LR
        var_log_lr = (1/tp - 1/(tp + fn) + 1/fp - 1/(fp + tn))
    else:  # Negative LR
        var_log_lr = (1/fn - 1/(tp + fn) + 1/tn - 1/(fp + tn))
    
    se_log_lr = np.sqrt(max(var_log_lr, 0))
    z = stats.norm.ppf(1 - (1 - confidence) / 2)
    
    log_ci_lower = log_lr - z * se_log_lr
    log_ci_upper = log_lr + z * se_log_lr
    
    return np.exp(log_ci_lower), np.exp(log_ci_upper)
'@
$b = @'
def likelihood_ratio_ci(
    lr: float,
    tp: int,
    fp: int,
    fn: int,
    tn: int,
    confidence: float = 0.95,
    kind: Optional[str] = None,
) -> Tuple[float, float]:
    """
    Confidence interval for a likelihood ratio (Katz log method; Simel et al. 1991).

    LR+ = sens / (1 - spec) = [tp / (tp + fn)] / [fp / (fp + tn)]
    LR- = (1 - sens) / spec = [fn / (tp + fn)] / [tn / (fp + tn)]

    Args:
        lr: The likelihood ratio, used only to tell LR+ from LR- when
            ``kind`` is not given.
        tp, fp, fn, tn: 2x2 table counts.
        confidence: Confidence level.
        kind: ``"positive"`` or ``"negative"``. If omitted, inferred by
            matching ``lr`` to the LR+ and LR- of the table.

    Returns:
        Tuple of (lower, upper) CI bounds. If a count used is zero, 0.5 is
        added to both counts and both group sizes.

    Example:
        >>> lo, hi = likelihood_ratio_ci(8.0, tp=80, fp=10, fn=20, tn=90)
        >>> round(lo, 2), round(hi, 2)
        (4.41, 14.52)
    """
    n_dis, n_nodis = tp + fn, fp + tn
    if n_dis == 0 or n_nodis == 0:
        return float('nan'), float('nan')

    if kind is None:
        with np.errstate(divide="ignore", invalid="ignore"):
            lr_pos = (tp / n_dis) / (fp / n_nodis) if fp else float('inf')
            lr_neg = (fn / n_dis) / (tn / n_nodis) if tn else float('inf')
        if np.isclose(lr, lr_pos):
            kind = "positive"
        elif np.isclose(lr, lr_neg):
            kind = "negative"
        else:
            raise ValueError("lr matches neither LR+ nor LR- of the table; "
                             "pass kind='positive' or kind='negative'.")

    if kind == "positive":
        x1, n1, x0, n0 = tp, n_dis, fp, n_nodis
    elif kind == "negative":
        x1, n1, x0, n0 = fn, n_dis, tn, n_nodis
    else:
        raise ValueError("kind must be 'positive' or 'negative'")

    if x1 == 0 or x0 == 0:
        x1, x0, n1, n0 = x1 + 0.5, x0 + 0.5, n1 + 0.5, n0 + 0.5
    log_lr = np.log((x1 / n1) / (x0 / n0))
    se = np.sqrt(max(1 / x1 - 1 / n1 + 1 / x0 - 1 / n0, 0.0))
    z = stats.norm.ppf(1 - (1 - confidence) / 2)
    return float(np.exp(log_lr - z * se)), float(np.exp(log_lr + z * se))
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/diagnostic.py" }
$p = (Resolve-Path 'src/episia/stats/samplesize.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
def fleiss_correction(
    n_uncorrected: float,
    continuity_correction: bool = True
) -> float:
    """
    Apply Fleiss continuity correction to sample size.
    
    Args:
        n_uncorrected: Sample size without correction
        continuity_correction: Apply correction if True
        
    Returns:
        Corrected sample size
    """
    if not continuity_correction:
        return n_uncorrected
    
    # Fleiss' recommended correction
    correction = 2 / abs(n_uncorrected)
    n_corrected = n_uncorrected * (1 + np.sqrt(1 + correction))**2 / 4
    
    return np.ceil(n_corrected)
'@
$b = @'
def fleiss_correction(
    n_uncorrected: float,
    p1: Optional[float] = None,
    p2: Optional[float] = None,
    continuity_correction: bool = True,
    r: float = 1.0,
) -> float:
    """
    Fleiss continuity correction for a two-group sample size.

    n' = n / 4 * (1 + sqrt(1 + 2 (r + 1) / (n r |p1 - p2|)))^2

    (Fleiss, Levin & Paik 2003, eq. 4.19; with r = 1 the term is
    4 / (n |p1 - p2|)).

    Args:
        n_uncorrected: Uncorrected sample size of the first group.
        p1, p2: The two proportions being compared.
        continuity_correction: Apply the correction if True.
        r: Ratio of the second group size to the first (default 1).

    Returns:
        Corrected sample size of the first group, rounded up.

    Example:
        >>> fleiss_correction(141, p1=0.4615, p2=0.30)
        154.0
    """
    if not continuity_correction:
        return n_uncorrected
    if p1 is None or p2 is None:
        raise ValueError("fleiss_correction needs p1 and p2 (the two proportions)")
    delta = abs(p1 - p2)
    if delta == 0:
        raise ValueError("p1 and p2 must differ")
    term = 2 * (r + 1) / (n_uncorrected * r * delta)
    return float(np.ceil(n_uncorrected / 4 * (1 + np.sqrt(1 + term)) ** 2))
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/samplesize.py" }
$p = (Resolve-Path 'src/episia/stats/contingency.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            # Yates' corrected chi-square
            chi2 = (
                (abs(self.a - e_a) - 0.5)**2 / e_a +
                (abs(self.b - e_b) - 0.5)**2 / e_b +
                (abs(self.c - e_c) - 0.5)**2 / e_c +
                (abs(self.d - e_d) - 0.5)**2 / e_d
            )
'@
$b = @'
            # Yates' corrected chi-square. As in R and scipy, |O - E| is never
            # reduced below 0 (OpenEpi does not cap it, so it can differ when
            # |O - E| < 0.5).
            chi2 = (
                max(abs(self.a - e_a) - 0.5, 0)**2 / e_a +
                max(abs(self.b - e_b) - 0.5, 0)**2 / e_b +
                max(abs(self.c - e_c) - 0.5, 0)**2 / e_c +
                max(abs(self.d - e_d) - 0.5, 0)**2 / e_d
            )
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/contingency.py" }
$p = (Resolve-Path 'tests/unit/test_samplesize_stratified.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        n = fleiss_correction(100, continuity_correction=True)
'@
$b = @'
        n = fleiss_correction(100, p1=0.2, p2=0.4, continuity_correction=True)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : tests/unit/test_samplesize_stratified.py" }
"$ok remplacement(s) OK, $bad non trouve(s)"

$tp = (Resolve-Path 'tests/unit/test_reference_values.py').Path
if ([IO.File]::ReadAllText($tp).Contains('DIAGNOSTIC_TABLES')) { 'Tests deja ajoutes.' } else {
$tests = @'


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
'@
[IO.File]::AppendAllText($tp, $tests.Replace("`r`n", "`n") + "`n", $utf8)
'Tests de reference ajoutes.'
}