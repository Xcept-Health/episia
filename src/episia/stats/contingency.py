"""
Contingency Core 2x2 contingency table calculations for epidemiology.

This module provides the Table2x2 class for performing epidemiological
calculations on 2x2 contingency tables, including risk ratios, odds ratios,
risk differences, and various confidence intervals.
"""

import numpy as np
from typing import Tuple, Dict, Optional, Union
from dataclasses import dataclass
from enum import Enum

class ConfidenceMethod(Enum):
    """
    Methods for calculating confidence intervals.

    Risk ratio: WALD (Katz log interval, the default), DELTA (same interval,
    the delta method on log RR), SCORE (Miettinen-Nurminen score interval).
    Odds ratio: WALD (Woolf log interval, the default), EXACT (conditional
    maximum likelihood exact interval, as in Fisher's exact test).
    """

    WALD = "wald"
    DELTA = "delta"
    SCORE = "score"
    EXACT = "exact"


def _as_method(method: Union[str, "ConfidenceMethod"]) -> "ConfidenceMethod":
    """Accept a ConfidenceMethod or its name ("wald", "score", ...)."""
    if isinstance(method, ConfidenceMethod):
        return method
    try:
        return ConfidenceMethod(str(method).strip().lower())
    except ValueError:
        valid = ", ".join(repr(m.value) for m in ConfidenceMethod)
        raise ValueError(f"Unknown method {method!r}. Use one of {valid}.") from None


def _ci_excludes(ci_lower: float, ci_upper: float, null_value: float) -> bool:
    """True if a finite, well-defined interval excludes the null value."""
    if np.isnan(ci_lower) or np.isnan(ci_upper):
        return False
    return not (ci_lower <= null_value <= ci_upper)
    
@dataclass
class RiskRatioResult:
    """Result object for Risk Ratio calculations."""
    estimate: float
    ci_lower: float
    ci_upper: float
    method: str
    table: "Table2x2"
    null_value: float = 1.0
    p_value: Optional[float] = None
    confidence: float = 0.95

    def __repr__(self) -> str:
        sig = " *" if self.significant else ""
        return f"Risk Ratio: {self.estimate:.3f} ({self.ci_lower:.3f}-{self.ci_upper:.3f}){sig}"

    @property
    def significant(self) -> bool:
        """True if the confidence interval excludes the null value (1.0)."""
        return _ci_excludes(self.ci_lower, self.ci_upper, self.null_value)

    def to_dict(self) -> Dict:
        """Return a JSON-serializable dictionary."""
        return {
            "measure":   "risk_ratio",
            "estimate":  self.estimate,
            "ci_lower":  self.ci_lower,
            "ci_upper":  self.ci_upper,
            "method":    self.method,
            "significant": self.significant,
            "p_value":   self.p_value,
            "null_value": self.null_value,
            "table":     self.table.to_dict(),
        }

    def plot(self, backend: str = "plotly", **kwargs):
        """Forest-style plot for this risk ratio."""
        from ..api.results import make_association
        result = make_association(
            measure="risk_ratio",
            estimate=self.estimate,
            ci_lower=self.ci_lower,
            ci_upper=self.ci_upper,
            confidence=self.confidence,
            method=self.method,
            p_value=self.p_value,
            null_value=self.null_value,
        )
        return result.plot(backend=backend, **kwargs)
        
@dataclass
class OddsRatioResult:
    """Result object for Odds Ratio calculations."""
    estimate: float
    ci_lower: float
    ci_upper: float
    method: str
    table: "Table2x2"
    null_value: float = 1.0
    p_value: Optional[float] = None
    confidence: float = 0.95

    def __repr__(self) -> str:
        sig = " *" if self.significant else ""
        return f"Odds Ratio: {self.estimate:.3f} ({self.ci_lower:.3f}-{self.ci_upper:.3f}){sig}"

    @property
    def significant(self) -> bool:
        """True if the confidence interval excludes the null value (1.0)."""
        return _ci_excludes(self.ci_lower, self.ci_upper, self.null_value)

    def to_dict(self) -> Dict:
        """Return a JSON-serializable dictionary."""
        return {
            "measure":    "odds_ratio",
            "estimate":   self.estimate,
            "ci_lower":   self.ci_lower,
            "ci_upper":   self.ci_upper,
            "method":     self.method,
            "significant": self.significant,
            "p_value":    self.p_value,
            "null_value": self.null_value,
            "table":      self.table.to_dict(),
        }

    def plot(self, backend: str = "plotly", **kwargs):
        """Forest-style plot for this odds ratio."""
        from ..api.results import make_association
        result = make_association(
            measure="odds_ratio",
            estimate=self.estimate,
            ci_lower=self.ci_lower,
            ci_upper=self.ci_upper,
            confidence=self.confidence,
            method=self.method,
            p_value=self.p_value,
            null_value=self.null_value,
        )
        return result.plot(backend=backend, **kwargs)
        

class Table2x2:
    """
    2x2 contingency table for epidemiological calculations.
    
    Represents a standard 2x2 table layout:
    +----------------+-----------+-----------+
    |                | Exposed   | Unexposed |
    +================+===========+===========+
    | Cases          |     a     |     b     |
    +----------------+-----------+-----------+
    | Non-cases      |     c     |     d     |
    +----------------+-----------+-----------+
    
    Attributes:
        a (int): Exposed cases
        b (int): Unexposed cases  
        c (int): Exposed non-cases
        d (int): Unexposed non-cases
    """
    
    __slots__ = ('a', 'b', 'c', 'd', '_cache')
    
    def __init__(self, a: int, b: int, c: int, d: int):
        """
        Initialize a 2x2 contingency table.
        
        Args:
            a: Exposed cases (cell a)
            b: Unexposed cases (cell b)
            c: Exposed non-cases (cell c)
            d: Unexposed non-cases (cell d)
            
        Raises:
            ValueError: If any cell value is negative
        """
        # Validate inputs
        if any(x < 0 for x in (a, b, c, d)):
            raise ValueError("All cell values must be non-negative")
        
        self.a = a
        self.b = b
        self.c = c
        self.d = d
        
        # Cache for optimized repeated calculations
        self._cache: Dict[str, float] = {}    
        

    #  PROPERTIES & CACHED CALCULATIONS 

    @property
    def total_exposed(self) -> int:
        """Total number of exposed individuals (a + c)."""
        return self.a + self.c
    
    @property
    def total_unexposed(self) -> int:
        """Total number of unexposed individuals (b + d)."""
        return self.b + self.d
    
    @property
    def total_cases(self) -> int:
        """Total number of cases (a + b)."""
        return self.a + self.b
    
    @property
    def total_non_cases(self) -> int:
        """Total number of non-cases (c + d)."""
        return self.c + self.d
    
    @property
    def total(self) -> int:
        """Total number of individuals (a + b + c + d)."""
        return self.a + self.b + self.c + self.d
    
    @property
    def risk_exposed(self) -> float:
        """Risk (incidence proportion) in exposed group: a / (a + c)."""
        key = "risk_exposed"
        if key not in self._cache:
            if self.total_exposed == 0:
                self._cache[key] = 0.0
            else:
                self._cache[key] = self.a / self.total_exposed
        return self._cache[key]
    
    @property
    def risk_unexposed(self) -> float:
        """Risk (incidence proportion) in unexposed group: b / (b + d)."""
        key = "risk_unexposed"
        if key not in self._cache:
            if self.total_unexposed == 0:
                self._cache[key] = 0.0
            else:
                self._cache[key] = self.b / self.total_unexposed
        return self._cache[key]
    
    @property
    def odds_exposed(self) -> float:
        """Odds in exposed group: a / c."""
        key = "odds_exposed"
        if key not in self._cache:
            if self.c == 0:
                # Handle division by zero
                self._cache[key] = float('inf') if self.a > 0 else 0.0
            else:
                self._cache[key] = self.a / self.c
        return self._cache[key]
    
    @property
    def odds_unexposed(self) -> float:
        """Odds in unexposed group: b / d."""
        key = "odds_unexposed"
        if key not in self._cache:
            if self.d == 0:
                # Handle division by zero
                self._cache[key] = float('inf') if self.b > 0 else 0.0
            else:
                self._cache[key] = self.b / self.d
        return self._cache[key]
    
    #  CORE EPIDEMIOLOGICAL MEASURES 
    
    def risk_ratio(self,
                   method: Union[str, ConfidenceMethod] = ConfidenceMethod.WALD,
                   confidence: float = 0.95) -> RiskRatioResult:
        """
        Calculate risk ratio (relative risk) with confidence interval.
        
        Risk Ratio = (a/(a+c)) / (b/(b+d))
        
        Args:
            method: Method for confidence interval calculation
            confidence: Confidence level (default: 0.95 for 95% CI)
            
        Returns:
            RiskRatioResult object containing estimate and confidence interval
            
        Example:
            >>> table = Table2x2(10, 20, 30, 40)
            >>> result = table.risk_ratio()
            >>> print(round(result.estimate, 4))
            0.75
        """
        
        method = _as_method(method)

        # Point estimate (undefined when there are no cases at all)
        if self.risk_unexposed == 0:
            rr = float('inf') if self.risk_exposed > 0 else float('nan')
        else:
            rr = self.risk_exposed / self.risk_unexposed

        # WALD and DELTA are the same interval (delta method on log RR, Katz)
        if method in (ConfidenceMethod.WALD, ConfidenceMethod.DELTA):
            ci_lower, ci_upper = self._wald_ci_rr(confidence)
        elif method == ConfidenceMethod.SCORE:
            ci_lower, ci_upper = self._score_ci_rr(confidence)
        else:
            raise ValueError(
                "Risk ratio intervals: use 'wald' (default), 'delta' or 'score'."
            )

        return RiskRatioResult(
            estimate=rr,
            ci_lower=ci_lower,
            ci_upper=ci_upper,
            method=method.value,
            table=self,
            p_value=self._wald_p_value(*self._log_se_rr()),
            confidence=confidence,
        )
        
    def odds_ratio(self,
                   method: Union[str, ConfidenceMethod] = ConfidenceMethod.WALD,
                   confidence: float = 0.95) -> OddsRatioResult:
        """
        Calculate odds ratio with confidence interval.
        
        Odds Ratio = (a/c) / (b/d) = (a*d) / (b*c)
        
        Args:
            method: Method for confidence interval calculation
            confidence: Confidence level (default: 0.95 for 95% CI)
            
        Returns:
            OddsRatioResult object containing estimate and confidence interval
            
        Example:
            >>> table = Table2x2(10, 20, 30, 40)
            >>> result = table.odds_ratio()
            >>> print(round(result.estimate, 4))
            0.6667
        """
        
        method = _as_method(method)

        # Point estimate (undefined when a*d and b*c are both zero)
        if self.b * self.c == 0:
            or_est = float('inf') if self.a * self.d > 0 else float('nan')
        else:
            or_est = (self.a * self.d) / (self.b * self.c)

        if method == ConfidenceMethod.EXACT:
            ci_lower, ci_upper = self._exact_ci_or(confidence)
            p_value = self.fisher_exact()["p_value"]
        elif method in (ConfidenceMethod.WALD, ConfidenceMethod.DELTA):
            ci_lower, ci_upper = self._wald_ci_or(confidence)
            p_value = self._wald_p_value(*self._log_se_or())
        else:
            raise ValueError(
                "Odds ratio intervals: use 'wald' (Woolf, default) or 'exact'."
            )

        return OddsRatioResult(
            estimate=or_est,
            ci_lower=ci_lower,
            ci_upper=ci_upper,
            method=method.value,
            table=self,
            p_value=p_value,
            confidence=confidence,
        )
        
    def risk_difference(self, confidence: float = 0.95) -> Dict[str, float]:
        """
        Calculate risk difference (attributable risk) with confidence interval.
        
        Risk Difference = Risk_exposed - Risk_unexposed
        
        Args:
            confidence: Confidence level (default: 0.95)
            
        Returns:
            Dictionary with 'estimate', 'ci_lower', and 'ci_upper'
        """
        
        rd = self.risk_exposed - self.risk_unexposed
        
        # Wald-type CI for risk difference
        se = np.sqrt(
            (self.risk_exposed * (1 - self.risk_exposed) / self.total_exposed) +
            (self.risk_unexposed * (1 - self.risk_unexposed) / self.total_unexposed)
        )
        
        z = self._z_score(confidence)
        ci_lower = rd - z * se
        ci_upper = rd + z * se
        
        return {
            "measure": "risk_difference",
            "estimate": rd,
            "ci_lower": ci_lower,
            "ci_upper": ci_upper,
            "confidence": confidence
        }
        
    #  ATTRIBUTABLE FRACTION MEASURES 
    
    def attributable_fraction_exposed(self) -> float:
        """
        Calculate attributable fraction among the exposed.
        
        AF_exposed = (RR - 1) / RR
        Represents proportion of cases among exposed attributable to exposure.
        
        Returns:
            Attributable fraction (range: -∞ to 1)
        """
        rr = self.risk_ratio().estimate
        if rr <= 0:
            return 0.0
        return (rr - 1) / rr  

    #  STATISTICAL TESTS 
    
    def chi_square(self, correction: bool = True) -> Dict[str, float]:
        """
        Calculate chi-square test for association.
        
        Args:
            correction: Apply Yates' continuity correction if True
            
        Returns:
            Dictionary with 'chi2', 'p_value', and 'df' (degrees of freedom)
        """
        # Expected frequencies
        total = self.total
        e_a = (self.total_cases * self.total_exposed) / total
        e_b = (self.total_cases * self.total_unexposed) / total
        e_c = (self.total_non_cases * self.total_exposed) / total
        e_d = (self.total_non_cases * self.total_unexposed) / total
        
        if correction:
            # Yates' corrected chi-square. As in R and scipy, |O - E| is never
            # reduced below 0 (OpenEpi does not cap it, so it can differ when
            # |O - E| < 0.5).
            chi2 = (
                max(abs(self.a - e_a) - 0.5, 0)**2 / e_a +
                max(abs(self.b - e_b) - 0.5, 0)**2 / e_b +
                max(abs(self.c - e_c) - 0.5, 0)**2 / e_c +
                max(abs(self.d - e_d) - 0.5, 0)**2 / e_d
            )
        else:
            # Pearson chi-square
            chi2 = (
                (self.a - e_a)**2 / e_a +
                (self.b - e_b)**2 / e_b +
                (self.c - e_c)**2 / e_c +
                (self.d - e_d)**2 / e_d
            )
        
        # p-value from chi-square distribution with 1 degree of freedom
        from scipy import stats
        p_value = 1 - stats.chi2.cdf(chi2, df=1)
        
        return {
            "chi2": chi2,
            "p_value": p_value,
            "df": 1,
            "correction": "yates" if correction else "pearson"
        }
        
    def fisher_exact(self) -> Dict[str, float]:
        """
        Perform Fisher's exact test (especially for small samples).
        
        Returns:
            Dictionary with 'odds_ratio', 'p_value' (two-sided)
        """
        from scipy import stats
        
        oddsratio, p_value = stats.fisher_exact([
            [self.a, self.b],
            [self.c, self.d]
        ])
        
        return {
            "odds_ratio": oddsratio,
            "p_value": p_value,
            "test": "fisher_exact"
        }
        
        #  CONFIDENCE INTERVAL METHODS 
        
    def _log_se_rr(self) -> Tuple[float, float]:
        """
        log(RR) and its standard error (Katz), on the counts used for the CI.

        A zero in cell a or b makes log(RR) undefined, so 0.5 is added to a,
        b and both group totals (Haldane-Anscombe correction). Returns
        (nan, nan) when the table has no cases or an empty exposure group.
        """
        if self.total_cases == 0 or self.total_exposed == 0 or self.total_unexposed == 0:
            return float('nan'), float('nan')
        a, b = self.a, self.b
        n1, n0 = self.total_exposed, self.total_unexposed
        if a == 0 or b == 0:
            a, b, n1, n0 = a + 0.5, b + 0.5, n1 + 0.5, n0 + 0.5
        log_rr = np.log((a / n1) / (b / n0))
        se = np.sqrt(max(1 / a - 1 / n1 + 1 / b - 1 / n0, 0.0))
        return float(log_rr), float(se)

    def _log_se_or(self) -> Tuple[float, float]:
        """
        log(OR) and its standard error (Woolf), with 0.5 added to every cell
        when any cell is zero. Returns (nan, nan) when the OR is undefined.
        """
        if self.a * self.d == 0 and self.b * self.c == 0:
            return float('nan'), float('nan')
        a, b, c, d = self.a, self.b, self.c, self.d
        if 0 in (a, b, c, d):
            a, b, c, d = a + 0.5, b + 0.5, c + 0.5, d + 0.5
        log_or = np.log((a * d) / (b * c))
        se = np.sqrt(1 / a + 1 / b + 1 / c + 1 / d)
        return float(log_or), float(se)

    @staticmethod
    def _wald_p_value(log_est: float, se: float) -> Optional[float]:
        """Two-sided Wald p-value for H0: log ratio = 0 (independent of the CI level)."""
        if np.isnan(log_est) or np.isnan(se) or se == 0:
            return None
        from scipy import stats
        return float(2 * stats.norm.sf(abs(log_est) / se))

    def _wald_ci_rr(self, confidence: float) -> Tuple[float, float]:
        """Katz log interval for the risk ratio (zero cells: see _log_se_rr)."""
        log_rr, se = self._log_se_rr()
        if np.isnan(log_rr):
            return float('nan'), float('nan')
        z = self._z_score(confidence)
        return float(np.exp(log_rr - z * se)), float(np.exp(log_rr + z * se))

    def _score_ci_rr(self, confidence: float) -> Tuple[float, float]:
        """Miettinen-Nurminen score interval for the risk ratio (statsmodels)."""
        if self.total_exposed == 0 or self.total_unexposed == 0 or self.total_cases == 0:
            return float('nan'), float('nan')
        from statsmodels.stats.proportion import confint_proportions_2indep
        lo, hi = confint_proportions_2indep(
            self.a, self.total_exposed, self.b, self.total_unexposed,
            method="score", compare="ratio", alpha=1 - confidence,
        )
        return float(lo), float(hi)

    def _wald_ci_or(self, confidence: float) -> Tuple[float, float]:
        """Woolf log interval for the odds ratio (zero cells: see _log_se_or)."""
        log_or, se = self._log_se_or()
        if np.isnan(log_or):
            return float('nan'), float('nan')
        z = self._z_score(confidence)
        return float(np.exp(log_or - z * se)), float(np.exp(log_or + z * se))

    def _exact_ci_or(self, confidence: float) -> Tuple[float, float]:
        """
        Exact conditional interval for the odds ratio (inverts the
        noncentral hypergeometric distribution, as Fisher's exact test does).
        """
        from scipy.stats.contingency import odds_ratio as _scipy_odds_ratio
        res = _scipy_odds_ratio([[self.a, self.b], [self.c, self.d]], kind="conditional")
        ci = res.confidence_interval(confidence_level=confidence)
        return float(ci.low), float(ci.high)
    
    def _z_score(self, confidence: float) -> float:
        """Get z-score for given confidence level."""
        from scipy import stats
        alpha = 1 - confidence
        return stats.norm.ppf(1 - alpha/2)
    
    #  UTILITY METHODS 

    def to_dict(self) -> Dict[str, int]:
        """Convert table to dictionary representation."""
        return {
            "a": self.a,
            "b": self.b,
            "c": self.c,
            "d": self.d,
            "total": self.total
        }
    
    def __repr__(self) -> str:
        return (f"Table2x2(a={self.a}, b={self.b}, c={self.c}, d={self.d})")
    
    def attributable_fraction_population(self) -> float:
        """
        Attributable fraction in the population (PAF).

        PAF = Pe * (RR - 1) / (Pe * (RR - 1) + 1)

        where Pe = proportion of cases that are exposed = a / (a + b).

        Returns:
            Population attributable fraction (range: -∞ to 1)
        """
        total_cases = self.total_cases
        if total_cases == 0:
            return 0.0
        pe = self.a / total_cases   # proportion exposed among cases
        rr = self.risk_ratio().estimate
        if rr <= 0 or np.isinf(rr):
            return 0.0
        return pe * (rr - 1) / (pe * (rr - 1) + 1)

    def summary(self) -> Dict[str, Union[float, int, Dict]]:
        """
        Generate comprehensive summary of all calculations.
        
        Returns:
            Dictionary with all epidemiological measures
        """
        rr_result = self.risk_ratio()
        or_result = self.odds_ratio()
        rd_result = self.risk_difference()
        chi2_result = self.chi_square()
        
        return {
            "table": self.to_dict(),
            "risks": {
                "exposed": self.risk_exposed,
                "unexposed": self.risk_unexposed
            },
            "odds": {
                "exposed": self.odds_exposed,
                "unexposed": self.odds_unexposed
            },
            "risk_ratio": rr_result.to_dict(),
            "odds_ratio": or_result.to_dict(),
            "risk_difference": rd_result,
            "attributable_fractions": {
                "exposed": self.attributable_fraction_exposed(),
                "population": self.attributable_fraction_population(),
            },
            "chi_square": chi2_result,
            "fisher_exact": self.fisher_exact()
        }

#  CONVENIENCE FUNCTIONS 

def risk_ratio(a: int, b: int, c: int, d: int, **kwargs) -> RiskRatioResult:
    """
    Convenience function to calculate risk ratio from raw counts.
    
    Args:
        a, b, c, d: 2x2 table cell counts
        **kwargs: Passed to Table2x2.risk_ratio()
        
    Returns:
        RiskRatioResult object
        
    Example:
        >>> result = risk_ratio(10, 20, 30, 40)
        >>> print(round(result.estimate, 4))
        0.75
    """
    table = Table2x2(a, b, c, d)
    return table.risk_ratio(**kwargs)

def odds_ratio(a: int, b: int, c: int, d: int, **kwargs) -> OddsRatioResult:
    """
    Convenience function to calculate odds ratio from raw counts.
    
    Args:
        a, b, c, d: 2x2 table cell counts
        **kwargs: Passed to Table2x2.odds_ratio()
        
    Returns:
        OddsRatioResult object
    """
    table = Table2x2(a, b, c, d)
    return table.odds_ratio(**kwargs)


def from_dataframe(df, exposed_col: str, outcome_col: str) -> Table2x2:
    """
    Create Table2x2 from pandas DataFrame.
    
    Args:
        df: pandas DataFrame
        exposed_col: Column name for exposure status (True/False or 1/0)
        outcome_col: Column name for outcome status (True/False or 1/0)
        
    Returns:
        Table2x2 object
    """
    # Ensure boolean-like columns
    df = df.copy()
    for col in [exposed_col, outcome_col]:
        if df[col].dtype != bool:
            df[col] = df[col].astype(bool)
    
    # Calculate 2x2 counts
    a = df[df[exposed_col] & df[outcome_col]].shape[0]  # Exposed cases
    b = df[~df[exposed_col] & df[outcome_col]].shape[0]  # Unexposed cases
    c = df[df[exposed_col] & ~df[outcome_col]].shape[0]  # Exposed non-cases
    d = df[~df[exposed_col] & ~df[outcome_col]].shape[0] # Unexposed non-cases
    
    return Table2x2(a, b, c, d)


#  MODULE EXPORTS 

__all__ = [
    'Table2x2',
    'RiskRatioResult',
    'OddsRatioResult',
    'ConfidenceMethod',
    'risk_ratio',
    'odds_ratio',
    'from_dataframe'
]