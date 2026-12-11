calibration Module
==================

Parameter calibration for compartmental models.

This module provides tools to fit model parameters to observed incidence
or mortality data using scipy.optimize.minimize.

Classes
-------

.. autoclass:: episia.models.calibration.ModelCalibrator
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.models.calibration.CalibrationResult
   :members:
   :undoc-members:
   :show-inheritance:
   :special-members: __repr__

Examples
--------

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

Fitting multiple compartments (SEIRD)::

    # Fit to the number infectious and the cumulative deaths at once
    from episia.models import SEIRDModel
    from episia.models.parameters import SEIRDParameters

    # Daily observations, simulated here with beta = 0.4 and mu = 0.01
    true = SEIRDModel(SEIRDParameters(N=1e6, I0=10, E0=50, beta=0.4, sigma=1/5.2,
                                      gamma=0.1, mu=0.01, t_span=(0, 200))).run()
    days = np.arange(0, 200, 7)
    observed_infectious = np.interp(days, true.t, true.compartments["I"])
    observed_deaths = np.interp(days, true.t, true.compartments["D"])

    calibrator = ModelCalibrator(
        model_class=SEIRDModel,
        param_class=SEIRDParameters,
        fixed_params={'N': 1e6, 'I0': 10, 'E0': 50, 'sigma': 1/5.2, 'gamma': 0.1, 't_span': (0, 200)},
        fit_params={
            'beta': (0.1, 1.0),
            'mu': (0.001, 0.1)    # Mortality rate
        }
    )

    result = calibrator.fit(
        t_observed=days,
        observed={
            'I': observed_infectious,
            'D': observed_deaths
        }
    )