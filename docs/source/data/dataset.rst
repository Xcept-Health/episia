dataset Module
==============

Core dataset class for epidemiological data management.

This module provides the :class:`Dataset` class, a pandas DataFrame wrapper
optimized for epidemiological analysis with additional functionality
for cleaning, transforming, and analyzing public health data.

Class
-----

.. autoclass:: episia.data.dataset.Dataset
   :members:
   :undoc-members:
   :show-inheritance:
   :special-members: __init__, __len__, __repr__, __getitem__, __setitem__

Examples
--------

The examples below build their own data, so they run as they are, in order.

Creating a Dataset::

    import pandas as pd
    from episia.data.dataset import Dataset

    # From a DataFrame
    df = pd.DataFrame({
        "date": pd.date_range("2024-01-01", periods=6, freq="D"),
        "district": ["A", "A", "B", "B", "A", "B"],
        "exposed": [1, 0, 1, 0, 1, 0],
        "case": [1, 0, 1, 1, 0, 0],
        "cases": [10, 15, 20, 12, 8, 30],
        "population": [5000, 5000, 8000, 8000, 5000, 8000],
    })
    ds = Dataset(df)

    # From a CSV file
    df.to_csv("surveillance_data.csv", index=False)
    ds = Dataset("surveillance_data.csv")

Data cleaning and filtering::

    ds.optimize_types()
    ds = ds.clean(drop_na=True, drop_duplicates=True)
    ds_filtered = ds.filter("cases > 10")
    print(len(ds_filtered.df))

Epidemiological analysis::

    # 2x2 table from 0/1 exposure and outcome columns
    table = ds.create_2x2_table(exposure_col="exposed", outcome_col="case")

    # Incidence per row: cases / population
    incidence = ds.calculate_incidence(cases_col="cases", population_col="population")

    summary = ds.describe_epidemiological()

History tracking::

    print(ds.get_history())

Export::

    ds.to_csv("output.csv")
    # ds.to_parquet("output.parquet")  # needs pyarrow (pip install pyarrow)