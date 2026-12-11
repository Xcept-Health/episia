surveillance Module
===================

Epidemiological surveillance data utilities.

This module provides tools for ingesting, cleaning, aggregating, and alerting on
routine surveillance data, designed for public health contexts.

Classes
-------

.. autoclass:: episia.data.surveillance.SurveillanceDataset
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.surveillance.AlertEngine
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.surveillance.Alert
   :members:
   :undoc-members:
   :show-inheritance:

Functions
---------

.. autofunction:: episia.data.surveillance.from_dhis2_csv
.. autofunction:: episia.data.surveillance.compute_attack_rate
.. autofunction:: episia.data.surveillance.endemic_channel
.. autofunction:: episia.data.surveillance.aggregate_by

Examples
--------

The examples below build their own data, so they run as they are, in order.

Creating a surveillance dataset::

    import numpy as np
    import pandas as pd
    from episia.data.surveillance import AlertEngine, SurveillanceDataset

    # Four years of weekly case counts in two districts
    rng = np.random.default_rng(0)
    weeks = pd.date_range("2020-01-06", "2023-12-25", freq="W-MON")
    df = pd.DataFrame({
        "week": np.tile(weeks, 2),
        "cases": rng.poisson(20, 2 * len(weeks)),
        "district": np.repeat(["Centre", "Nord"], len(weeks)),
        "disease": "meningitis",
    })
    df.to_csv("meningitis.csv", index=False)

    ds = SurveillanceDataset.from_csv(
        "meningitis.csv",
        date_col="week",
        cases_col="cases",
        district_col="district",
        disease_col="disease",
    )

    print(f"Total cases: {ds.total_cases}")
    print(f"Date range: {ds.date_range}")
    print(f"Districts: {ds.districts}")

Data aggregation::

    weekly = ds.aggregate(freq="W")
    by_district = ds.aggregate(freq="W", group_by=["district"])

Epidemiological metrics::

    ar = ds.attack_rate(population=1_000_000, per=100_000)
    weekly_ar = ds.weekly_attack_rates(population=1_000_000)

    # Endemic channel: percentiles of the weekly totals of past years
    channel = ds.endemic_channel(historical_years=[2020, 2021, 2022])
    print(channel["p_high"][:5])

Alert detection::

    engine = AlertEngine(ds)
    alerts = engine.run(threshold=50, zscore_threshold=2.0, use_endemic_channel=True)

    for alert in alerts[:5]:
        print(f"{alert.period}: {alert.severity} - {alert.message}")

    summary = engine.alert_summary(alerts)
    print(summary)

DHIS2 exports::

    from episia.data.surveillance import from_dhis2_csv

    # A CSV exported from DHIS2 (Data Visualizer > Download > CSV)
    # ds = from_dhis2_csv("dhis2_export.csv")