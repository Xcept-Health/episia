"""
Constants for DHIS2 integration.

This module provides endpoint definitions, field mappings, and preset
example data element UIDs (from the DHIS2 demo database, see the note
on WHO_AFRO_ELEMENTS: replace them with your own instance's UIDs).

API Endpoints
-------------

.. autodata:: ENDPOINTS
   :annotation:

Standard field mappings
-----------------------

.. autodata:: ANALYTICS_FIELDS
   :annotation:

Period type mappings
--------------------

.. autodata:: PERIOD_TYPES
   :annotation:

WHO/AFRO data elements
----------------------

.. autodata:: WHO_AFRO_ELEMENTS
   :annotation:
"""

ENDPOINTS = {
    "analytics":     "/api/analytics",
    "data_values":   "/api/dataValueSets",
    "org_units":     "/api/organisationUnits",
    "data_elements": "/api/dataElements",
    "datasets":      "/api/dataSets",
    "periods":       "/api/periods",
    "me":            "/api/me",
}

ANALYTICS_FIELDS = {
    "period":   "pe",
    "org_unit": "ou",
    "data":     "dx",
    "value":    "value",
}

PERIOD_TYPES = {
    "weekly":    "W",
    "monthly":   "M",
    "quarterly": "Q",
    "yearly":    "Y",
}

# NOTE: these UIDs come from the DHIS2 demo database (play.dhis2.org), where
# they are NOT the diseases named here; the keys only show how to map readable
# names to data element UIDs. DHIS2 UIDs are specific to each instance: look up
# yours in the Maintenance app or at /api/dataElements before using them.
WHO_AFRO_ELEMENTS = {
    "malaria_confirmed": "fbfJHSPpUQD",
    "malaria_deaths":    "cYeuwXTCPkU",
    "meningitis_cases":  "hfdmMSPBgLG",
    "cholera_cases":     "bqK6eSIwo3h",
    "measles_cases":     "Jtf34kNZhzP",
}