"""
Rows of a forest plot, shared by the Plotly and Matplotlib plotters.

Every row is a dict with label, est, lo, hi, p and pooled, where est, lo and
hi are on the same scale (ratios for ratio measures).
"""

from typing import Any, Dict, List

import numpy as np


def forest_rows(result: Any) -> List[Dict[str, Any]]:
    """Turn any result a forest plot can show into a list of rows."""
    rows: List[Dict[str, Any]] = []

    # StratifiedResult: one row per stratum plus the pooled MH estimate
    if getattr(result, "stratum_results", None):
        for s in result.stratum_results:
            rows.append(
                dict(
                    label=s.metadata.get("label", s.measure),
                    est=s.estimate,
                    lo=s.ci.lower,
                    hi=s.ci.upper,
                    p=s.p_value,
                    pooled=False,
                )
            )
        rows.append(
            dict(
                label="Pooled (MH)",
                est=result.mh_estimate,
                lo=result.ci.lower,
                hi=result.ci.upper,
                p=result.p_value,
                pooled=True,
            )
        )
        return rows

    # mantel_haenszel_or() result
    if hasattr(result, "common_or") and hasattr(result, "or_ci"):
        rows.append(
            dict(
                label="MH odds ratio",
                est=result.common_or,
                lo=result.or_ci[0],
                hi=result.or_ci[1],
                p=result.p_value,
                pooled=True,
            )
        )
        rows.append(
            dict(
                label="MH risk ratio",
                est=result.common_rr,
                lo=result.rr_ci[0],
                hi=result.rr_ci[1],
                p=None,
                pooled=True,
            )
        )
        return rows

    # RegressionResult: odds or rate ratios, on the same scale as their CIs
    if hasattr(result, "variable_names") and hasattr(result, "ci_lower"):
        ratios = getattr(result, "odds_ratios", None)
        est = np.asarray(
            ratios if ratios is not None else np.exp(result.coefficients), dtype=float
        )
        pvals = getattr(result, "p_values", None)
        for i, name in enumerate(result.variable_names):
            rows.append(
                dict(
                    label=str(name),
                    est=float(est[i]),
                    lo=float(result.ci_lower[i]),
                    hi=float(result.ci_upper[i]),
                    p=float(pvals[i]) if pvals is not None else None,
                    pooled=False,
                )
            )
        return rows

    # A single measure: AssociationResult (.ci) or RiskRatioResult /
    # OddsRatioResult (.ci_lower / .ci_upper)
    ci = getattr(result, "ci", None)
    if ci is not None:
        lo, hi = ci.lower, ci.upper
    else:
        lo, hi = result.ci_lower, result.ci_upper
    label = getattr(result, "measure", None) or type(result).__name__.replace(
        "Result", ""
    )
    rows.append(
        dict(
            label=str(label).replace("_", " "),
            est=result.estimate,
            lo=lo,
            hi=hi,
            p=getattr(result, "p_value", None),
            pooled=False,
        )
    )
    return rows
