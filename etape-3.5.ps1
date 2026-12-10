# Episia - etape 3.5 : Modeles : final_size, duree 365 jours, alerte, calibration sur l'incidence (#16)
# A lancer depuis la racine du depot :  powershell -ExecutionPolicy Bypass -File etape-3.5.ps1
if (-not (Test-Path 'pyproject.toml')) { 'Lance ce script depuis la racine du depot Episia.'; exit 1 }
if ([IO.File]::ReadAllText((Resolve-Path 'tests/unit/test_reference_values.py').Path).Contains('test_sir_final_size_matches_analytic')) { 'Etape deja appliquee : rien a faire.'; exit 0 }
$utf8 = New-Object System.Text.UTF8Encoding $false
$ok = 0; $bad = 0
$p = (Resolve-Path 'src/episia/models/base.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from abc import ABC, abstractmethod
from typing import TYPE_CHECKING, Any, Dict, List, Optional, Tuple
'@
$b = @'
import warnings
from abc import ABC, abstractmethod
from typing import TYPE_CHECKING, Any, Dict, List, Optional, Tuple
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/base.py" }
$p = (Resolve-Path 'src/episia/models/base.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        metrics = self._compute_metrics(t, sol)
        self._result = self._build_result(t, sol, metrics)
        return self._result

    # result builder
'@
$b = @'
        metrics = self._compute_metrics(t, sol)
        self._warn_if_ongoing(t, sol)
        self._result = self._build_result(t, sol, metrics)
        return self._result

    # helpers shared by the models

    def _ever_infected_fraction(self, S: np.ndarray) -> float:
        """
        Fraction of the population infected at any time up to the end of
        the run: the initial E0 and I0 plus everyone who left S, including
        people still exposed or infectious and people who died.
        """
        p = self.parameters
        N = float(p.N)
        return float((N - p.R0_init - p.D0 - S[-1]) / N)

    def _warn_if_ongoing(self, t: np.ndarray, sol: np.ndarray) -> None:
        """Warn when people are still exposed or infectious at the end of the run."""
        names = list(self.compartment_names)
        active = sum(float(sol[names.index(c)][-1]) for c in ("E", "I") if c in names)
        if active >= 1.0:
            warnings.warn(
                f"The epidemic is still ongoing at the end of the run "
                f"(t={t[-1]:g}): people are still exposed or infectious. "
                f"final_size only counts infections up to then; lengthen "
                f"t_span to follow the whole epidemic.",
                RuntimeWarning, stacklevel=3,
            )

    # result builder
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/base.py" }
$p = (Resolve-Path 'src/episia/models/sir.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        S, I, R = solution
        N = float(self.parameters.N)
        p = self.parameters
'@
$b = @'
        S, I, R = solution
        p = self.parameters
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/sir.py" }
$p = (Resolve-Path 'src/episia/models/sir.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        # Final size (fraction of population ever infected)
        final_size = float(R[-1]) / N
'@
$b = @'
        # Final size: fraction of the population infected at any time up to
        # the end of the run (people still infectious included)
        final_size = self._ever_infected_fraction(S)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/sir.py" }
$p = (Resolve-Path 'src/episia/models/seir.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        S, E, I, R = solution
        N = float(self.parameters.N)
        p = self.parameters
'@
$b = @'
        S, E, I, R = solution
        p = self.parameters
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/seir.py" }
$p = (Resolve-Path 'src/episia/models/seir.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        final_size    = float(R[-1]) / N
'@
$b = @'
        final_size    = self._ever_infected_fraction(S)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/seir.py" }
$p = (Resolve-Path 'src/episia/models/seird.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        S, E, I, R, D = solution
        N = float(self.parameters.N)
        p = self.parameters
'@
$b = @'
        S, E, I, R, D = solution
        p = self.parameters
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/seird.py" }
$p = (Resolve-Path 'src/episia/models/seird.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        final_size    = float(R[-1]) / N
        total_deaths  = float(D[-1])
        attack_rate   = (float(R[-1]) + total_deaths) / N
'@
$b = @'
        final_size    = self._ever_infected_fraction(S)   # deaths included
        total_deaths  = float(D[-1])
        attack_rate   = final_size
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/seird.py" }
$p = (Resolve-Path 'src/episia/models/parameters.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        t_span:  (t_start, t_end) in days.
'@
$b = @'
        t_span:  (t_start, t_end) in days (default 0 to 365).
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/parameters.py" }
$p = (Resolve-Path 'src/episia/models/parameters.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    t_span:  Tuple[float, float] = (0.0, 160.0)
'@
$b = @'
    t_span:  Tuple[float, float] = (0.0, 365.0)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/parameters.py" }
$p = (Resolve-Path 'src/episia/api/unified.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    def sir(N: int, I0: float, beta: float, gamma: float,
            t_end: float = 160, **kwargs: Any) -> "SIRModel":
'@
$b = @'
    def sir(N: int, I0: float, beta: float, gamma: float,
            t_end: float = 365, **kwargs: Any) -> "SIRModel":
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/api/unified.py" }
$p = (Resolve-Path 'src/episia/api/unified.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            t_end: Simulation length in days (default 160).
'@
$b = @'
            t_end: Simulation length in days (default 365).
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/api/unified.py" }
$p = (Resolve-Path 'src/episia/models/calibration.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        calibrator = ModelCalibrator(
            model_class=SIRModel,
            param_class=SIRParameters,
            fixed_params=dict(N=1_000_000, I0=1, t_span=(0, 60)),
            fit_params={
                "beta":  (0.05, 1.0),   # (lower_bound, upper_bound)
                "gamma": (0.01, 0.5),
            },
        )

        result = calibrator.fit(
            t_observed=days,
            observed={"I": infected_counts},
        )
        print(result)
'@
$b = @'
        # Weekly case counts: new infections in each week ending on `days`
        calibrator = ModelCalibrator(
            model_class=SIRModel,
            param_class=SIRParameters,
            fixed_params=dict(N=50_000, I0=5, t_span=(0, 140)),
            fit_params={
                "beta":  (0.05, 1.0),   # (lower_bound, upper_bound)
                "gamma": (0.05, 0.5),
            },
            loss="poisson",
        )

        result = calibrator.fit(
            t_observed=days,
            observed={"incidence": weekly_cases},
        )
        print(result)

    Observed series are matched either to a compartment ("S", "E", "I",
    "R", "D": the number of people in it at each time, i.e. prevalence) or
    to "incidence": the number of new infections in each interval ending at
    an observation time. Case counts reported per week are incidence, not
    the size of the I compartment.
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/calibration.py" }
$p = (Resolve-Path 'src/episia/models/calibration.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$s = @'
            observed:    Dict mapping compartment name
'@
$e = @'
            method:      scipy.optimize.minimize method
'@
$b = @'
            observed:    Dict mapping a compartment name or "incidence" to an
                         array of observations, e.g. {'incidence': weekly_cases}
                         or {'I': prevalence, 'D': cumulative_deaths}.
                         "incidence" is the number of new infections in each
                         interval (t[k-1], t[k]]; the first interval has the
                         same length as the second and ends at t[0].
'@
$b = $b.Replace("`r`n", "`n") + "`n"
$i = $t.IndexOf($s); $j = if ($i -ge 0) { $t.IndexOf($e, $i) } else { -1 }
if ($i -ge 0 -and $j -ge 0) { [IO.File]::WriteAllText($p, $t.Substring(0, $i) + $b + $t.Substring($j), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/calibration.py" }
$p = (Resolve-Path 'src/episia/models/calibration.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        for comp, obs in observed.items():
            predicted_full = result.compartments.get(comp)
            if predicted_full is None:
                total_loss += 1e12
                residuals_all.append(np.zeros(len(obs)))
                continue

            # Interpolate to observation times
            predicted = np.interp(t_obs, result.t, predicted_full)
'@
$b = @'
        for comp, obs in observed.items():
            if comp == "incidence":
                predicted = self._incidence(result, t_obs)
            else:
                predicted_full = result.compartments.get(comp)
                if predicted_full is None:
                    total_loss += 1e12
                    residuals_all.append(np.zeros(len(obs)))
                    continue
                # Interpolate to observation times
                predicted = np.interp(t_obs, result.t, predicted_full)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/calibration.py" }
$p = (Resolve-Path 'src/episia/models/calibration.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    def _compute_loss(
        self,
'@
$b = @'
    @staticmethod
    def _incidence(result: Any, t_obs: np.ndarray) -> np.ndarray:
        """New infections (drop in S) in each interval ending at t_obs."""
        S = result.compartments["S"]
        step = t_obs[1] - t_obs[0] if len(t_obs) > 1 else t_obs[0] - result.t[0]
        t_prev = np.maximum(np.r_[t_obs[0] - step, t_obs[:-1]], result.t[0])
        return np.interp(t_prev, result.t, S) - np.interp(t_obs, result.t, S)

    def _compute_loss(
        self,
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/calibration.py" }
$p = (Resolve-Path 'docs/source/models/calibration.rst').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$s = @'
Fitting an SIR model to incidence data::
'@
$e = @'
Fitting multiple compartments (SEIRD)::
'@
$b = @'
Fitting an SIR model to weekly case counts::

    import numpy as np
    from episia.models import SIRModel
    from episia.models.parameters import SIRParameters
    from episia.models.calibration import ModelCalibrator

    # New cases reported in each week ending on these days (a town of 50,000).
    # These are incidence counts, so they are fitted to "incidence", not to
    # the number of people currently infectious ("I").
    days = np.arange(7, 141, 7)
    weekly_cases = np.array([34, 132, 575, 2047, 6141, 10635, 9070, 4572, 1926, 819,
                             321, 131, 53, 23, 7, 5, 0, 1, 0, 0])

    calibrator = ModelCalibrator(
        model_class=SIRModel,
        param_class=SIRParameters,
        fixed_params={'N': 50_000, 'I0': 5, 't_span': (0, 140)},
        fit_params={
            'beta': (0.05, 1.0),   # search bounds
            'gamma': (0.05, 0.5),
        },
        loss='poisson',            # counts: Poisson likelihood
    )

    result = calibrator.fit(t_observed=days, observed={'incidence': weekly_cases})
    print(result)
    # CalibrationResult(converged, ..., params=[beta=0.4522, gamma=0.2521])
    print(f"R0 = {result.parameters['beta'] / result.parameters['gamma']:.2f}")
    # R0 = 1.79

    # These counts were simulated with beta = 0.45 and gamma = 0.25 (R0 = 1.8)
    # plus Poisson noise, so the fit recovers the true values.
    cal_result, model_result = calibrator.fit_and_apply(days, {'incidence': weekly_cases})
    model_result.plot().show()
'@
$b = $b.Replace("`r`n", "`n") + "`n`n"
$i = $t.IndexOf($s); $j = if ($i -ge 0) { $t.IndexOf($e, $i) } else { -1 }
if ($i -ge 0 -and $j -ge 0) { [IO.File]::WriteAllText($p, $t.Substring(0, $i) + $b + $t.Substring($j), $utf8); $ok++ } else { $bad++; "NON TROUVE : docs/source/models/calibration.rst" }
"$ok remplacement(s) OK, $bad non trouve(s)"

$tp = (Resolve-Path 'tests/unit/test_reference_values.py').Path
if ([IO.File]::ReadAllText($tp).Contains('test_sir_final_size_matches_analytic')) { 'Tests deja ajoutes.' } else {
$tests = @'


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
'@
[IO.File]::AppendAllText($tp, $tests.Replace("`r`n", "`n") + "`n", $utf8)
'Tests de reference ajoutes.'
}