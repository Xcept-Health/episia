"""
api/unified.py - Unified Episia interface (main entry point).

Usage::

    from episia import epi

    # Stats (2x2 layout: a, b = cases; c, d = non-cases; see EpisiaAPI)
    result = epi.risk_ratio(a=40, b=10, c=20, d=30)
    result = epi.proportion_ci(k=45, n=200)
    result = epi.diagnostic(tp=80, fp=10, fn=20, tn=90)

    # Models
    model  = epi.seir(N=1_000_000, I0=10, E0=50, beta=0.35,
                      sigma=1/5.2, gamma=1/14)
    result = model.run()
    result.plot().show()

    # Surveillance data
    ds = epi.surveillance_from_csv("cases.csv", date_col="date",
                                   cases_col="cases")
    print(ds.summary())

    # Reporting
    report = epi.report(result, title="SEIR  Burkina Faso 2024")
    report.save_html("report.html")

    # Theme
    epi.set_theme("dark")

Heavy modules (scipy, scikit-learn, plotly, matplotlib) are imported inside
each method, on first use, so ``from episia import epi`` stays fast.
"""

from __future__ import annotations

from pathlib import Path
from typing import TYPE_CHECKING, Any, Dict, Optional, Sequence, Union

if TYPE_CHECKING:  # imported for type checkers only, never at runtime
    from ..data.dataset import Dataset
    from ..data.surveillance import SurveillanceDataset
    from ..models.seir import SEIRModel
    from ..models.seird import SEIRDModel
    from ..models.sir import SIRModel
    from ..stats.contingency import OddsRatioResult, RiskRatioResult
    from ..stats.descriptive import (
        IncidenceRateResult,
        MeanResult,
        ProportionResult,
    )
    from ..stats.diagnostic import DiagnosticResult
    from ..stats.samplesize import SampleSizeResult


class EpisiaAPI:
    """
    Unified Episia API, a single entry point for all functionality.

    Instantiated once as the module-level ``epi`` object.

    **2x2 table layout used by every 2x2 function in Episia**
    (exposure in columns, outcome in rows)::

                     Exposed   Unexposed
        Cases           a          b
        Non-cases       c          d

    So ``b`` is the number of *unexposed cases*. Many textbooks put exposure
    in rows instead (``b`` = exposed non-cases). The odds ratio is the same
    under both layouts, but the risk ratio and risk difference are not: with
    a=40, b=10, c=20, d=30, Episia gives RR = (40/60) / (10/40) = 2.667.
    """

    # ------------------------------------------------------------------ #
    #  Stats
    # ------------------------------------------------------------------ #

    @staticmethod
    def risk_ratio(a: int, b: int, c: int, d: int,
                   **kwargs: Any) -> "RiskRatioResult":
        """
        Risk ratio (relative risk) from a 2x2 table, with confidence interval.

        RR = [a / (a + c)] / [b / (b + d)]

        Args:
            a: Exposed cases.
            b: Unexposed cases.
            c: Exposed non-cases.
            d: Unexposed non-cases.
            **kwargs: Passed to ``Table2x2.risk_ratio`` (``method``,
                ``confidence``).

        Returns:
            RiskRatioResult with ``estimate``, ``ci_lower``, ``ci_upper``.

        Example:
            >>> from episia import epi
            >>> round(epi.risk_ratio(a=40, b=10, c=20, d=30).estimate, 3)
            2.667
        """
        from ..stats.contingency import risk_ratio
        return risk_ratio(a, b, c, d, **kwargs)

    @staticmethod
    def odds_ratio(a: int, b: int, c: int, d: int,
                   **kwargs: Any) -> "OddsRatioResult":
        """
        Odds ratio from a 2x2 table, with confidence interval.

        OR = (a * d) / (b * c)

        Args:
            a: Exposed cases.
            b: Unexposed cases.
            c: Exposed non-cases.
            d: Unexposed non-cases.
            **kwargs: Passed to ``Table2x2.odds_ratio`` (``method``,
                ``confidence``).

        Returns:
            OddsRatioResult with ``estimate``, ``ci_lower``, ``ci_upper``.

        Example:
            >>> from episia import epi
            >>> epi.odds_ratio(a=40, b=10, c=20, d=30).estimate
            6.0
        """
        from ..stats.contingency import odds_ratio
        return odds_ratio(a, b, c, d, **kwargs)

    @staticmethod
    def proportion_ci(numerator: Optional[int] = None,
                      denominator: Optional[int] = None,
                      method: Any = "wilson",
                      confidence: float = 0.95,
                      *,
                      k: Optional[int] = None,
                      n: Optional[int] = None,
                      **kwargs: Any) -> "ProportionResult":
        """
        Proportion k / n with confidence interval.

        Accepts ``proportion_ci(45, 200)`` or ``proportion_ci(k=45, n=200)``.

        Args:
            numerator: Number of events (same as ``k``).
            denominator: Number of trials (same as ``n``).
            method: Interval method, e.g. ``"wilson"`` (default), ``"wald"``,
                ``"exact"`` (Clopper-Pearson).
            confidence: Confidence level (default 0.95).
            k: Keyword alias for ``numerator``.
            n: Keyword alias for ``denominator``.

        Returns:
            ProportionResult with ``proportion``, ``ci_lower``, ``ci_upper``.

        Example:
            >>> from episia import epi
            >>> epi.proportion_ci(k=45, n=200).proportion
            0.225
        """
        from ..stats.descriptive import proportion_ci
        return proportion_ci(numerator, denominator, method, confidence,
                             k=k, n=n, **kwargs)

    @staticmethod
    def prevalence(cases: int, population: int, confidence: float = 0.95,
                   method: Any = "wilson") -> "ProportionResult":
        """
        Point prevalence (cases / population) with confidence interval.

        Args:
            cases: Number of existing cases.
            population: Population size.
            confidence: Confidence level (default 0.95).
            method: Interval method (default ``"wilson"``).

        Returns:
            ProportionResult.

        Example:
            >>> from episia import epi
            >>> epi.prevalence(cases=50, population=1000).proportion
            0.05
        """
        from ..stats.descriptive import prevalence
        return prevalence(cases, population, confidence, method)

    @staticmethod
    def cumulative_incidence(cases: int, population_at_risk: int,
                             confidence: float = 0.95,
                             method: Any = "wilson") -> "ProportionResult":
        """
        Cumulative incidence (attack rate, risk) with confidence interval.

        Args:
            cases: New cases during the period.
            population_at_risk: Population at risk at the start.
            confidence: Confidence level (default 0.95).
            method: Interval method (default ``"wilson"``).

        Returns:
            ProportionResult.

        Example:
            >>> from episia import epi
            >>> epi.cumulative_incidence(cases=30, population_at_risk=600).proportion
            0.05
        """
        from ..stats.descriptive import cumulative_incidence
        return cumulative_incidence(cases, population_at_risk, confidence,
                                    method)

    @staticmethod
    def incidence_rate(cases: int, person_time: float,
                       confidence: float = 0.95,
                       multiplier: int = 1) -> "IncidenceRateResult":
        """
        Person-time incidence rate with confidence interval.

        Args:
            cases: Number of new cases.
            person_time: Total person-time at risk.
            confidence: Confidence level (default 0.95).
            multiplier: Scale of the rate, e.g. 1000 for "per 1,000
                person-years" (default 1).

        Returns:
            IncidenceRateResult.
        """
        from ..stats.descriptive import incidence_rate
        return incidence_rate(cases, person_time, confidence, multiplier)

    @staticmethod
    def mean_ci(data: Sequence[float], confidence: float = 0.95,
                method: str = "t_distribution",
                population_std: Optional[float] = None) -> "MeanResult":
        """
        Mean with confidence interval.

        Args:
            data: Sample values.
            confidence: Confidence level (default 0.95).
            method: ``"t_distribution"`` (default) or ``"normal"``.
            population_std: Known population standard deviation, if any.

        Returns:
            MeanResult with ``mean``, ``ci_lower``, ``ci_upper``.

        Example:
            >>> from episia import epi
            >>> round(float(epi.mean_ci([1.2, 1.5, 1.8, 2.1, 1.9]).mean), 2)
            1.7
        """
        import numpy as np
        from ..stats.descriptive import mean_ci
        return mean_ci(np.asarray(data, dtype=float), confidence, method,
                       population_std)

    @staticmethod
    def sample_size(design: str, parameters: Dict[str, Any],
                    **kwargs: Any) -> "SampleSizeResult":
        """
        Sample size for a given study design.

        Args:
            design: ``"cohort"``, ``"case_control"``, ``"single_proportion"``,
                ``"diagnostic"``, ...
            parameters: Design-specific parameters, e.g. for a cohort
                ``{"risk_unexposed": 0.1, "risk_ratio": 2.0}``.
            **kwargs: Passed to the design-specific function.

        Returns:
            SampleSizeResult.

        Example:
            >>> from episia import epi
            >>> r = epi.sample_size("cohort", {"risk_unexposed": 0.1,
            ...                                "risk_ratio": 2.0})
            >>> int(r.n_per_group)
            199
        """
        from ..stats.samplesize import calculate_sample_size
        return calculate_sample_size(design, parameters, **kwargs)

    @staticmethod
    def diagnostic(tp: int, fp: int, fn: int, tn: int,
                   prevalence: Optional[float] = None) -> "DiagnosticResult":
        """
        Diagnostic test accuracy from a 2x2 table.

        Args:
            tp: True positives (diseased, test positive).
            fp: False positives (not diseased, test positive).
            fn: False negatives (diseased, test negative).
            tn: True negatives (not diseased, test negative).
            prevalence: Prevalence to use for PPV / NPV if it differs from
                the sample.

        Returns:
            DiagnosticResult with sensitivity, specificity, PPV, NPV,
            likelihood ratios and their intervals.

        Example:
            >>> from episia import epi
            >>> epi.diagnostic(tp=80, fp=10, fn=20, tn=90).sensitivity
            0.8
        """
        from ..stats.diagnostic import diagnostic_test_2x2
        return diagnostic_test_2x2(tp, fp, fn, tn, prevalence)

    #: Alias of :meth:`diagnostic`, same name as ``episia.diagnostic_test_2x2``.
    diagnostic_test_2x2 = diagnostic

    # ------------------------------------------------------------------ #
    #  Models
    # ------------------------------------------------------------------ #

    @staticmethod
    def sir(N: int, I0: float, beta: float, gamma: float,
            t_end: float = 365, **kwargs: Any) -> "SIRModel":
        """
        Build an SIR model.

        Args:
            N: Population size.
            I0: Initial infectious.
            beta: Transmission rate (per day).
            gamma: Recovery rate (per day, 1 / infectious period).
            t_end: Simulation length in days (default 365).
            **kwargs: Passed to ``SIRParameters``.

        Returns:
            SIRModel; call ``.run()`` to simulate.
        """
        from ..models.parameters import SIRParameters
        from ..models.sir import SIRModel
        p = SIRParameters(N=N, I0=I0, beta=beta, gamma=gamma,
                          t_span=(0, t_end), **kwargs)
        return SIRModel(p)

    @staticmethod
    def seir(N: int, I0: float, E0: float, beta: float,
             sigma: float, gamma: float, t_end: float = 365,
             **kwargs: Any) -> "SEIRModel":
        """
        Build an SEIR model.

        Args:
            N: Population size.
            I0: Initial infectious.
            E0: Initial exposed.
            beta: Transmission rate (per day).
            sigma: Rate of becoming infectious (1 / incubation period).
            gamma: Recovery rate (1 / infectious period).
            t_end: Simulation length in days (default 365).
            **kwargs: Passed to ``SEIRParameters``.

        Returns:
            SEIRModel; call ``.run()`` to simulate.
        """
        from ..models.parameters import SEIRParameters
        from ..models.seir import SEIRModel
        p = SEIRParameters(N=N, I0=I0, E0=E0, beta=beta,
                           sigma=sigma, gamma=gamma,
                           t_span=(0, t_end), **kwargs)
        return SEIRModel(p)

    @staticmethod
    def seird(N: int, I0: float, E0: float, beta: float, sigma: float,
              gamma: float, mu: float, t_end: float = 365,
              **kwargs: Any) -> "SEIRDModel":
        """
        Build an SEIRD model (SEIR with disease deaths).

        Args:
            N: Population size.
            I0: Initial infectious.
            E0: Initial exposed.
            beta: Transmission rate (per day).
            sigma: Rate of becoming infectious (1 / incubation period).
            gamma: Recovery rate (1 / infectious period).
            mu: Disease death rate of infectious individuals (per day).
            t_end: Simulation length in days (default 365).
            **kwargs: Passed to ``SEIRDParameters``.

        Returns:
            SEIRDModel; call ``.run()`` to simulate.
        """
        from ..models.parameters import SEIRDParameters
        from ..models.seird import SEIRDModel
        p = SEIRDParameters(N=N, I0=I0, E0=E0, beta=beta, sigma=sigma,
                            gamma=gamma, mu=mu,
                            t_span=(0, t_end), **kwargs)
        return SEIRDModel(p)

    # ------------------------------------------------------------------ #
    #  Data
    # ------------------------------------------------------------------ #

    @staticmethod
    def read_csv(path: Union[str, Path], **kwargs: Any) -> "Dataset":
        """
        Read a CSV file into a generic ``Dataset``.

        For surveillance data with date and case columns, use
        :meth:`surveillance_from_csv` instead.

        Args:
            path: Path to the CSV file.
            **kwargs: Passed to ``episia.data.io.read_csv`` and then to
                ``pandas.read_csv``.

        Returns:
            Dataset.
        """
        from ..data.io import read_csv
        return read_csv(path, **kwargs)

    @staticmethod
    def surveillance_from_csv(path: Union[str, Path], date_col: str = "date",
                              cases_col: str = "cases",
                              deaths_col: Optional[str] = None,
                              district_col: Optional[str] = None,
                              disease_col: Optional[str] = None,
                              population_col: Optional[str] = None,
                              **read_kwargs: Any) -> "SurveillanceDataset":
        """
        Load surveillance data (line list or aggregated counts) from a CSV.

        Args:
            path: Path to the CSV file.
            date_col: Name of the date column (default ``"date"``).
            cases_col: Name of the case-count column (default ``"cases"``).
            deaths_col: Name of the death-count column, if any.
            district_col: Name of the district column, if any.
            disease_col: Name of the disease column, if any.
            population_col: Name of the population column, if any.
            **read_kwargs: Passed to ``pandas.read_csv``.

        Returns:
            SurveillanceDataset.
        """
        from ..data.surveillance import SurveillanceDataset
        return SurveillanceDataset.from_csv(
            path, date_col=date_col, cases_col=cases_col,
            deaths_col=deaths_col, district_col=district_col,
            disease_col=disease_col, population_col=population_col,
            **read_kwargs,
        )

    # ------------------------------------------------------------------ #
    #  Reporting
    # ------------------------------------------------------------------ #

    @staticmethod
    def report(result: Any, title: Optional[str] = None, **kwargs: Any):
        """
        Build an HTML report from any EpiResult or ModelResult.

        Args:
            result: A result returned by an Episia function or ``model.run()``.
            title: Report title.
            **kwargs: Passed to ``report_from_result`` / ``report_from_model``.

        Returns:
            EpiReport; call ``.save_html(path)`` to write it.
        """
        from .reporting import report_from_model, report_from_result
        from .results import ModelResult
        if isinstance(result, ModelResult):
            return report_from_model(result, title=title, **kwargs)
        return report_from_result(result, title=title, **kwargs)

    # ------------------------------------------------------------------ #
    #  Viz
    # ------------------------------------------------------------------ #

    @staticmethod
    def set_theme(theme: str) -> None:
        """Set the default plot theme (see :meth:`get_available_themes`)."""
        from ..viz.themes.registry import set_theme
        set_theme(theme)

    @staticmethod
    def get_available_themes():
        """List the names of the available plot themes."""
        from ..viz.themes.registry import get_available_themes
        return get_available_themes()

    @staticmethod
    def plot_epicurve(result: Any = None, **kwargs: Any):
        """
        Epidemic curve (cases over time) as a bar chart.

        Args:
            result: A time-series result, or ``None`` if ``times=`` and
                ``values=`` are given as keywords.
            **kwargs: ``times``, ``values``, ``title``, ``xlabel``,
                ``ylabel``, ``backend`` (``"plotly"`` or ``"matplotlib"``),
                ``theme``, ``animate``, ``config``.

        Returns:
            A Plotly or Matplotlib figure, depending on ``backend``.
        """
        from ..viz.curves import plot_epicurve
        return plot_epicurve(result, **kwargs)

    @staticmethod
    def plot_roc(result: Any, **kwargs: Any):
        """
        ROC curve with AUC and optimal threshold.

        Args:
            result: An ROC result from ``roc_analysis``.
            **kwargs: ``title``, ``animate``, ``backend``, ``theme``,
                ``config``.

        Returns:
            A Plotly or Matplotlib figure, depending on ``backend``.
        """
        from ..viz.roc import plot_roc
        return plot_roc(result, **kwargs)

    @staticmethod
    def plot_forest(result: Any, **kwargs: Any):
        """
        Forest plot for stratified or regression results.

        Args:
            result: A stratified or regression result.
            **kwargs: ``title``, ``xlabel``, ``animate``, ``backend``,
                ``theme``, ``config``.

        Returns:
            A Plotly or Matplotlib figure, depending on ``backend``.
        """
        from ..viz.forest import plot_forest
        return plot_forest(result, **kwargs)

    def __repr__(self) -> str:
        from .. import __version__
        return (
            f"Episia API  v{__version__}\n"
            "  epi.sir() / epi.seir() / epi.seird()\n"
            "  epi.risk_ratio() / epi.odds_ratio() / epi.proportion_ci()\n"
            "  epi.prevalence() / epi.cumulative_incidence() / epi.incidence_rate()\n"
            "  epi.surveillance_from_csv() / epi.report() / epi.set_theme()"
        )


# Exported singleton
epi = EpisiaAPI()

__all__ = ["EpisiaAPI", "epi"]