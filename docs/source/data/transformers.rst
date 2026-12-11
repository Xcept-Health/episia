transformers Module
===================

Data transformation utilities for epidemiological analysis.

This module provides transformer classes and functions for cleaning,
normalizing, and preparing epidemiological data for analysis, with
scikit-learn compatible interfaces.

Classes
-------

.. autoclass:: episia.data.transformers.EpidemiologicalTransformer
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.transformers.DateTransformer
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.transformers.CategoricalTransformer
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.transformers.OutlierTransformer
   :members:
   :undoc-members:
   :show-inheritance:

.. autoclass:: episia.data.transformers.FeatureEngineer
   :members:
   :undoc-members:
   :show-inheritance:

Functions
---------

.. autofunction:: episia.data.transformers.create_pipeline
.. autofunction:: episia.data.transformers.normalize_data

Examples
--------

The examples below build their own data, so they run as they are, in order.

Sample data::

    import numpy as np
    import pandas as pd

    rng = np.random.default_rng(0)
    df = pd.DataFrame({
        "date": pd.date_range("2024-01-01", periods=50, freq="D"),
        "district": rng.choice(["A", "B", "C"], 50),
        "disease": rng.choice(["malaria", "measles"], 50),
        "age": rng.integers(1, 80, 50),
        "bmi": rng.normal(22, 3, 50),
        "cases": rng.poisson(10, 50),
    })

Date transformation::

    from episia.data.transformers import DateTransformer

    transformer = DateTransformer(date_columns=["date"], extract_features=True)
    df_transformed = transformer.fit_transform(df)
    # New columns: date_year, date_month, date_day, ...

Categorical encoding::

    from episia.data.transformers import CategoricalTransformer

    transformer = CategoricalTransformer(categorical_columns=["district", "disease"], encoding="onehot")
    df_encoded = transformer.fit_transform(df)

Outlier handling::

    from episia.data.transformers import OutlierTransformer

    transformer = OutlierTransformer(numeric_columns=["age", "bmi"], method="iqr", threshold=1.5, action="clip")
    df_cleaned = transformer.fit_transform(df)

Feature engineering::

    from episia.data.transformers import FeatureEngineer

    df_features = FeatureEngineer().fit_transform(df)

Pipeline creation::

    from episia.data.transformers import create_pipeline

    pipeline = create_pipeline([
        DateTransformer(date_columns=["date"]),
        CategoricalTransformer(categorical_columns=["district"]),
        OutlierTransformer(numeric_columns=["cases"]),
    ])
    df_processed = pipeline(df)

Normalization::

    from episia.data.transformers import normalize_data

    df_norm = normalize_data(df, columns=["age", "bmi"], method="standard")