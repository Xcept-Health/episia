io Module
=========

Input/output functions for epidemiological data.

This module provides functions for reading and writing epidemiological
data in various formats with automatic format detection and validation.

Functions
---------

.. autofunction:: episia.data.io.read_csv
.. autofunction:: episia.data.io.read_excel
.. autofunction:: episia.data.io.read_parquet
.. autofunction:: episia.data.io.from_pandas
.. autofunction:: episia.data.io.from_dict
.. autofunction:: episia.data.io.from_records
.. autofunction:: episia.data.io.read_surveillance_format
.. autofunction:: episia.data.io.detect_format
.. autofunction:: episia.data.io.export_dataset

Examples
--------

The examples below build their own data, so they run as they are, in order.

Reading data::

    import pandas as pd
    from episia.data.io import from_dict, from_pandas, read_csv, read_excel

    df = pd.DataFrame({"date": ["2024-01-01", "2024-01-08"], "cases": [10, 15]})
    df.to_csv("surveillance_data.csv", index=False)

    # Read CSV
    ds = read_csv("surveillance_data.csv")

    # Read Excel (needs openpyxl: pip install openpyxl)
    df.to_excel("surveillance_data.xlsx", sheet_name="Weekly", index=False)
    ds = read_excel("surveillance_data.xlsx", sheet_name="Weekly")

    # From a pandas DataFrame or a dictionary
    ds = from_pandas(df)
    ds = from_dict({"date": ["2024-01-01", "2024-01-02"], "cases": [10, 15]})

Exporting data::

    from episia.data.io import export_dataset

    export_dataset(ds, "output.csv")
    export_dataset(ds, "output.xlsx", sheet_name="Results", index=False)

Format detection::

    from episia.data.io import detect_format

    detect_format("data.csv")   # 'csv'
    detect_format("data.xlsx")  # 'excel'