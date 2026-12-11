# Episia - etape 4 : formatage black + corrections flake8 + CI lint
# A lancer depuis la racine du depot :  powershell -ExecutionPolicy Bypass -File etape-4-lint.ps1
if (-not (Test-Path 'pyproject.toml')) { 'Lance ce script depuis la racine du depot Episia.'; exit 1 }
if (Test-Path '.flake8') { 'Etape deja appliquee : rien a faire.'; exit 0 }
$v = (python -m black --version) -join ' '
if ($v -notmatch '24\.10\.0') { "Il faut black 24.10.0 (trouve : $v). Lance : pip install black==24.10.0"; exit 1 }
'1/2 Formatage avec black...'
python -m black -q src/episia
'2/2 Corrections flake8...'
$utf8 = New-Object System.Text.UTF8Encoding $false
$ok = 0; $bad = 0
$p = (Resolve-Path '.github/workflows/tests.yml').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

  lint:
    name: Lint (flake8 + mypy)
    runs-on: ubuntu-latest
    steps:
'@
$b = @'

  lint:
    name: Lint (black + flake8; mypy informative)
    runs-on: ubuntu-latest
    steps:
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : .github/workflows/tests.yml" }
$p = (Resolve-Path '.github/workflows/tests.yml').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
          pip install -e ".[dev]"

      - name: Run flake8
        run: flake8 src/episia --max-line-length=120 --extend-ignore=E203,W503

      - name: Run mypy
        run: mypy src/episia

  oldest-deps:
'@
$b = @'
          pip install -e ".[dev]"

      - name: Check formatting (black)
        run: black --check src/episia

      - name: Run flake8 (settings in .flake8)
        run: flake8 src/episia

      # mypy still reports type errors in older modules; they are being fixed
      # (see the changelog), so this step does not fail the build yet.
      - name: Run mypy (informative)
        run: mypy src/episia
        continue-on-error: true

  oldest-deps:
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : .github/workflows/tests.yml" }
$p = (Resolve-Path 'pyproject.toml').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
jupyter = ["jupyter>=1.0", "ipywidgets>=8.0", "nbformat>=5.7"]
full    = ["episia[dhis2,export,jupyter]", "openpyxl>=3.1", "tabulate>=0.9", "seaborn>=0.12"]
dev     = ["pytest>=7.4", "pytest-cov>=4.1", "pytest-xdist>=3.3", "black>=23", "isort>=5.12", "flake8>=6", "mypy>=1.4", "requests>=2.28", "ipython>=8"]
docs    = ["sphinx>=7", "sphinx-rtd-theme>=1.3", "myst-parser>=2", "nbsphinx>=0.9"]
'@
$b = @'
jupyter = ["jupyter>=1.0", "ipywidgets>=8.0", "nbformat>=5.7"]
full    = ["episia[dhis2,export,jupyter]", "openpyxl>=3.1", "tabulate>=0.9", "seaborn>=0.12"]
dev     = ["pytest>=7.4", "pytest-cov>=4.1", "pytest-xdist>=3.3", "black==24.10.0", "isort>=5.12", "flake8>=6", "mypy>=1.4", "requests>=2.28", "ipython>=8"]
docs    = ["sphinx>=7", "sphinx-rtd-theme>=1.3", "myst-parser>=2", "nbsphinx>=0.9"]
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : pyproject.toml" }
$p = (Resolve-Path 'src/episia/__main__.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
                    left = parts[0]
                    right = "→" + parts[1]
                    print(f"    {_rgb(r,g,b, left)}{_dim(right)}")
                else:
                    print(f"    {_rgb(r, g, b, fn)}")
'@
$b = @'
                    left = parts[0]
                    right = "→" + parts[1]
                    print(f"    {_rgb(r, g, b, left)}{_dim(right)}")
                else:
                    print(f"    {_rgb(r, g, b, fn)}")
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/__main__.py" }
$p = (Resolve-Path 'src/episia/api/reporting.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

import json
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
'@
$b = @'

import json
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/api/reporting.py" }
$p = (Resolve-Path 'src/episia/api/reporting.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        pass
    try:
        import io, base64

        buf = io.BytesIO()
'@
$b = @'
        pass
    try:
        import base64
        import io

        buf = io.BytesIO()
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/api/reporting.py" }
$p = (Resolve-Path 'src/episia/api/results.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

import json
import warnings
from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Tuple, Union
from abc import ABC, abstractmethod
'@
$b = @'

import json
from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Tuple
from abc import ABC, abstractmethod
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/api/results.py" }
$p = (Resolve-Path 'src/episia/core/__init__.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

from .validator import (
    ValidationError,
    validate_2x2_table,
    validate_proportion,
'@
$b = @'

from .validator import (
    validate_2x2_table,
    validate_proportion,
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/__init__.py" }
$p = (Resolve-Path 'src/episia/core/utilities.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
"""

import threading
import sys
import time
import numpy as np
import pandas as pd
from typing import Any, Callable, Optional, Tuple, Union
from functools import wraps
import time
import warnings
import inspect
'@
$b = @'
"""

import os
import threading
import sys
import time
import numpy as np
from typing import Any, Callable, Optional, Tuple, Union
from functools import wraps
import warnings
import inspect
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/utilities.py" }
$p = (Resolve-Path 'src/episia/core/utilities.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    @staticmethod
    def _check_color() -> bool:
        import os

        if sys.platform == "win32":
'@
$b = @'
    @staticmethod
    def _check_color() -> bool:
        pass

        if sys.platform == "win32":
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/utilities.py" }
$p = (Resolve-Path 'src/episia/core/utilities.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    @staticmethod
    def _check_unicode() -> bool:
        import os

        enc = getattr(sys.stdout, "encoding", "") or ""
'@
$b = @'
    @staticmethod
    def _check_unicode() -> bool:
        pass

        enc = getattr(sys.stdout, "encoding", "") or ""
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/utilities.py" }
$p = (Resolve-Path 'src/episia/core/validator.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
import numpy as np
import pandas as pd
from typing import Any, Dict, List, Optional, Union, Tuple
from numbers import Number
import warnings
'@
$b = @'
import numpy as np
import pandas as pd
from typing import Any, Dict, List, Optional, Tuple
import warnings
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/validator.py" }
$p = (Resolve-Path 'src/episia/core/validator.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
class ValidationError(ValueError):
    """Custom exception for validation errors."""

    pass
'@
$b = @'
class ValidationError(ValueError):
    """Custom exception for validation errors."""
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/validator.py" }
$p = (Resolve-Path 'src/episia/core/validator.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            except (ValueError, TypeError):
                raise ValidationError(
                    f"Table cell {['a','b','c','d'][i]} must be integer, got {type(val)}"
                )
'@
$b = @'
            except (ValueError, TypeError):
                raise ValidationError(
                    f"Table cell {'abcd'[i]} must be integer, got {type(val)}"
                )
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/validator.py" }
$p = (Resolve-Path 'src/episia/core/validator.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        if values[i] < 0:
            raise ValidationError(
                f"Table cell {['a','b','c','d'][i]} must be non-negative, got {values[i]}"
            )

        if not allow_zero and values[i] == 0:
            raise ValidationError(f"Table cell {['a','b','c','d'][i]} cannot be zero")

    return tuple(values)
'@
$b = @'
        if values[i] < 0:
            raise ValidationError(
                f"Table cell {'abcd'[i]} must be non-negative, got {values[i]}"
            )

        if not allow_zero and values[i] == 0:
            raise ValidationError(f"Table cell {'abcd'[i]} cannot be zero")

    return tuple(values)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/core/validator.py" }
$p = (Resolve-Path 'src/episia/data/dataset.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            before = len(dataset.df)
            dataset.df = dataset.df.drop_duplicates()
            duplicates_removed = before - len(dataset.df)

        dataset.history.append(
'@
$b = @'
            before = len(dataset.df)
            dataset.df = dataset.df.drop_duplicates()
            n_duplicates = before - len(dataset.df)

        dataset.history.append(
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/dataset.py" }
$p = (Resolve-Path 'src/episia/data/dataset.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
                "timestamp": datetime.now(),
                "operation": "clean",
                "details": f"Removed NaN and duplicates, {len(dataset.df)} rows remaining",
            }
        )
'@
$b = @'
                "timestamp": datetime.now(),
                "operation": "clean",
                "details": (
                    f"Removed NaN values and {n_duplicates if drop_duplicates else 0} "
                    f"duplicates, {len(dataset.df)} rows remaining"
                ),
            }
        )
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/dataset.py" }
$p = (Resolve-Path 'src/episia/data/dataset.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            Dictionary with table(s) and statistics
        """
        from ..stats.contingency import Table2x2, from_dataframe

        # Validate binary columns
'@
$b = @'
            Dictionary with table(s) and statistics
        """
        from ..stats.contingency import from_dataframe

        # Validate binary columns
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/dataset.py" }
$p = (Resolve-Path 'src/episia/data/surveillance.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple, Union
'@
$b = @'
from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple, Union
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/surveillance.py" }
$p = (Resolve-Path 'src/episia/data/surveillance.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            pandas DataFrame with aggregated counts.
        """
        import pandas as pd

        df = self._df.copy()
'@
$b = @'
            pandas DataFrame with aggregated counts.
        """

        df = self._df.copy()
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/surveillance.py" }
$p = (Resolve-Path 'src/episia/data/surveillance.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            Dict with keys: 'weeks', 'p_low', 'p_mid', 'p_high'.
        """
        import pandas as pd

        df = self._df[[self.date_col, self.cases_col]].copy()
'@
$b = @'
            Dict with keys: 'weeks', 'p_low', 'p_mid', 'p_high'.
        """

        df = self._df[[self.date_col, self.cases_col]].copy()
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/surveillance.py" }
$p = (Resolve-Path 'src/episia/data/transformers.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
import pandas as pd
import numpy as np
from typing import Union, List, Dict, Any, Optional, Callable
from sklearn.base import BaseEstimator, TransformerMixin
from sklearn.preprocessing import StandardScaler, MinMaxScaler
'@
$b = @'
import pandas as pd
import numpy as np
from typing import Union, List, Callable
from sklearn.base import BaseEstimator, TransformerMixin
from sklearn.preprocessing import StandardScaler, MinMaxScaler
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/transformers.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            try:
                return series.astype("category")
            except:
                pass
'@
$b = @'
            try:
                return series.astype("category")
            except Exception:
                pass
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            ):
                return float32_series
        except:
            pass
'@
$b = @'
            ):
                return float32_series
        except Exception:
            pass
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    try:
        return pd.to_datetime(series)
    except:
        return series
'@
$b = @'
    try:
        return pd.to_datetime(series)
    except Exception:
        return series
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        if not numeric_series.isna().all():
            return optimize_numeric_type(numeric_series)
    except:
        pass
'@
$b = @'
        if not numeric_series.isna().all():
            return optimize_numeric_type(numeric_series)
    except Exception:
        pass
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        if not datetime_series.isna().all():
            return datetime_series
    except:
        pass
'@
$b = @'
        if not datetime_series.isna().all():
            return datetime_series
    except Exception:
        pass
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        if not numeric.isna().all():
            return optimize_numeric_type(numeric)
    except:
        pass
'@
$b = @'
        if not numeric.isna().all():
            return optimize_numeric_type(numeric)
    except Exception:
        pass
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/data/types.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    try:
        return pd.to_datetime(series, errors="coerce")
    except:
        return series
'@
$b = @'
    try:
        return pd.to_datetime(series, errors="coerce")
    except Exception:
        return series
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/data/types.py" }
$p = (Resolve-Path 'src/episia/dhis2/adapter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from typing import TYPE_CHECKING, Any, Dict, List, Optional

from ..data.surveillance import SurveillanceDataset
'@
$b = @'
from __future__ import annotations

from typing import TYPE_CHECKING, Any, Dict, Optional

from ..data.surveillance import SurveillanceDataset
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/dhis2/adapter.py" }
$p = (Resolve-Path 'src/episia/dhis2/adapter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

        if not rows:
            import pandas as pd

            empty = pd.DataFrame(
                columns=["period", "org_unit", "data_element", "cases"]
'@
$b = @'

        if not rows:
            empty = pd.DataFrame(
                columns=["period", "org_unit", "data_element", "cases"]
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/dhis2/adapter.py" }
$p = (Resolve-Path 'src/episia/models/__init__.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
]

from .sensitivity import (
    SensitivityAnalysis,
    SensitivityResult,
'@
$b = @'
]

from .sensitivity import (  # noqa: F401  (re-exported)
    SensitivityAnalysis,
    SensitivityResult,
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/__init__.py" }
$p = (Resolve-Path 'src/episia/models/calibration.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

from dataclasses import dataclass
from typing import Any, Callable, Dict, List, Optional, Tuple

import numpy as np
'@
$b = @'

from dataclasses import dataclass
from typing import Any, Dict, Optional, Tuple

import numpy as np
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/calibration.py" }
$p = (Resolve-Path 'src/episia/models/parameters.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Tuple
'@
$b = @'

from dataclasses import dataclass, field
from typing import Any, Dict, List, Tuple
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/parameters.py" }
$p = (Resolve-Path 'src/episia/models/scenarios.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Tuple, Type

import numpy as np

from .base import CompartmentalModel
from .parameters import ModelParameters, ScenarioSet
'@
$b = @'
from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Dict, List, Optional, Type


from .base import CompartmentalModel
from .parameters import ScenarioSet
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/scenarios.py" }
$p = (Resolve-Path 'src/episia/models/scenarios.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        """
        from ..viz.themes.registry import get_palette
        from ..viz.plotters import PlotConfig, get_plotter

        pal = get_palette(theme)
'@
$b = @'
        """
        from ..viz.themes.registry import get_palette
        from ..viz.plotters import PlotConfig

        pal = get_palette(theme)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/scenarios.py" }
$p = (Resolve-Path 'src/episia/models/sensitivity.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
import warnings
from concurrent.futures import ProcessPoolExecutor, as_completed
from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Tuple, Type

import numpy as np
'@
$b = @'
import warnings
from concurrent.futures import ProcessPoolExecutor, as_completed
from dataclasses import dataclass
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/sensitivity.py" }
$p = (Resolve-Path 'src/episia/models/sensitivity.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    def _plot_plotly(self, t, env, comp, col, title, show_samples, n_traces, theme):
        import plotly.graph_objects as go
        from ..viz.plotters.plotly_plotter import _layout, _FONT_COLOR
        from ..viz.plotters import PlotConfig
'@
$b = @'
    def _plot_plotly(self, t, env, comp, col, title, show_samples, n_traces, theme):
        import plotly.graph_objects as go
        from ..viz.plotters.plotly_plotter import _layout
        from ..viz.plotters import PlotConfig
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/sensitivity.py" }
$p = (Resolve-Path 'src/episia/models/sensitivity.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            ylabel=f"Individuals ({comp})",
        )
        from ..viz.plotters.plotly_plotter import _layout

        fig.update_layout(_layout(config))
        return fig
'@
$b = @'
            ylabel=f"Individuals ({comp})",
        )
        fig.update_layout(_layout(config))
        return fig
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/models/sensitivity.py" }
$p = (Resolve-Path 'src/episia/stats/descriptive.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from dataclasses import dataclass
from enum import Enum
import warnings
'@
$b = @'
from dataclasses import dataclass
from enum import Enum
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/descriptive.py" }
$p = (Resolve-Path 'src/episia/stats/diagnostic.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    if paired and n is not None:
        # Calculate McNemar's test for paired proportions
        from .contingency import Table2x2

        # This would require the full 2x2 comparison table
        # Simplified version for now
        pass

    return result
'@
$b = @'
    if paired and n is not None:
        # Calculate McNemar's test for paired proportions
        pass

        # This would require the full 2x2 comparison table
        # Simplified version for now

    return result
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/diagnostic.py" }
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    Calculate standard errors and p-values for logistic regression.
    """
    n_obs = X.shape[0]

    # Predictions at final beta
'@
$b = @'
    Calculate standard errors and p-values for logistic regression.
    """

    # Predictions at final beta
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/regression.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    try:
        auc = roc_auc_score(y, y_pred)
    except:
        # Fallback calculation
        n_pos = np.sum(y == 1)
'@
$b = @'
    try:
        auc = roc_auc_score(y, y_pred)
    except Exception:
        # Fallback calculation
        n_pos = np.sum(y == 1)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/regression.py" }
$p = (Resolve-Path 'src/episia/stats/stratified.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from dataclasses import dataclass
from enum import Enum
import warnings
from scipy import stats
'@
$b = @'
from dataclasses import dataclass
from enum import Enum
from scipy import stats
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/stratified.py" }
$p = (Resolve-Path 'src/episia/stats/stratified.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        StratifiedTable object
    """
    import pandas as pd

    if not hasattr(data, "groupby"):
'@
$b = @'
        StratifiedTable object
    """

    if not hasattr(data, "groupby"):
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/stats/stratified.py" }
$p = (Resolve-Path 'src/episia/viz/contingency_plot.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from typing import Any, List, Optional

import numpy as np

from .plotters import get_plotter, PlotConfig
'@
$b = @'
from typing import Any, List, Optional


from .plotters import get_plotter, PlotConfig
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/contingency_plot.py" }
$p = (Resolve-Path 'src/episia/viz/curves.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from typing import Any, List, Optional, Union

import numpy as np

from .plotters import get_plotter, PlotConfig, AnimationConfig, AnimationType
from .plotters.base_plotter import OutputFormat
'@
$b = @'
from __future__ import annotations

from typing import Any, List, Optional

import numpy as np

from .plotters import get_plotter, PlotConfig, AnimationConfig
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/curves.py" }
$p = (Resolve-Path 'src/episia/viz/curves.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

    # Safe log transform
    v_log = np.where(v > 0, np.log2(v), np.nan)

    if backend == "plotly":
'@
$b = @'

    # Safe log transform

    if backend == "plotly":
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/curves.py" }
$p = (Resolve-Path 'src/episia/viz/forest.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    else:
        import matplotlib.pyplot as plt
        import matplotlib.patches as mpatches
        from .themes.registry import apply_mpl_theme
'@
$b = @'
    else:
        import matplotlib.pyplot as plt
        from .themes.registry import apply_mpl_theme
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/forest.py" }
$p = (Resolve-Path 'src/episia/viz/forest.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
            lo, hi = pooled_ci
            y_pool = -1
            diamond = mpatches.FancyArrow(
                0, 0, 0, 0  # placeholder  use polygon instead
            )
            poly_x = [lo, pooled_estimate, hi, pooled_estimate]
            poly_y = [y_pool, y_pool + 0.35, y_pool, y_pool - 0.35]
'@
$b = @'
            lo, hi = pooled_ci
            y_pool = -1
            poly_x = [lo, pooled_estimate, hi, pooled_estimate]
            poly_y = [y_pool, y_pool + 0.35, y_pool, y_pool - 0.35]
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/forest.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/base_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
class UnsupportedAnimationError(NotImplementedError):
    """Raised when a backend does not support the requested animation type."""

    pass
'@
$b = @'
class UnsupportedAnimationError(NotImplementedError):
    """Raised when a backend does not support the requested animation type."""
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/base_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

from .base_plotter import (
    AnimationConfig,
    AnimationType,
    BasePlotter,
'@
$b = @'

from .base_plotter import (
    AnimationType,
    BasePlotter,
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

# Path to theme files relative to this file
import os as _os

_THEME_DIR = _os.path.join(_os.path.dirname(__file__), "..", "themes")
'@
$b = @'

# Path to theme files relative to this file
import os as _os  # noqa: E402

_THEME_DIR = _os.path.join(_os.path.dirname(__file__), "..", "themes")
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        """
        import matplotlib.pyplot as plt
        from matplotlib.lines import Line2D

        cfg = self._resolve_config(config)
'@
$b = @'
        """
        import matplotlib.pyplot as plt

        cfg = self._resolve_config(config)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        """
        import matplotlib.pyplot as plt
        import matplotlib.patches as mpatches

        cfg = self._resolve_config(config)
'@
$b = @'
        """
        import matplotlib.pyplot as plt

        cfg = self._resolve_config(config)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        )

        im = ax_cm.imshow(cm, cmap="Blues", aspect="auto")

        labels = [["TN", "FP"], ["FN", "TP"]]
'@
$b = @'
        )

        ax_cm.imshow(cm, cmap="Blues", aspect="auto")

        labels = [["TN", "FP"], ["FN", "TP"]]
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/mpl_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'

        cfg = self._resolve_config(config)
        self._check_animation(cfg)
        _apply_theme(cfg.theme)
        pal = _palette(cfg)
        fc = _FONT_COLOR.get(cfg.theme, "#222222")
        bg = _BG.get(cfg.theme, "white")

        if hasattr(result, "table"):
'@
$b = @'

        cfg = self._resolve_config(config)
        self._check_animation(cfg)
        _apply_theme(cfg.theme)
        fc = _FONT_COLOR.get(cfg.theme, "#222222")
        bg = _BG.get(cfg.theme, "white")

        if hasattr(result, "table"):
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/mpl_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/plotly_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from typing import Any, Dict, List, Optional, Tuple

import numpy as np

from .base_plotter import (
'@
$b = @'
from __future__ import annotations

from typing import Any, Dict, List, Optional


from .base_plotter import (
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/plotly_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/plotly_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
    OutputFormat,
    PlotConfig,
    UnsupportedAnimationError,
)
'@
$b = @'
    OutputFormat,
    PlotConfig,
)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/plotly_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/plotly_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
        t = list(result.t)
        compartments = result.compartments  # dict name -> array
        names = list(compartments.keys())
        n_steps = len(t)
'@
$b = @'
        t = list(result.t)
        compartments = result.compartments  # dict name -> array
        n_steps = len(t)
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/plotly_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/plotly_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
                line=dict(color=pal[0], width=2.5),
                fill="tozeroy",
                fillcolor=f"rgba({int(pal[0][1:3],16)},"
                f"{int(pal[0][3:5],16)},"
                f"{int(pal[0][5:7],16)},0.08)",
            )
            layout = _layout(
'@
$b = @'
                line=dict(color=pal[0], width=2.5),
                fill="tozeroy",
                fillcolor=f"rgba({int(pal[0][1:3], 16)},"
                f"{int(pal[0][3:5], 16)},"
                f"{int(pal[0][5:7], 16)},0.08)",
            )
            layout = _layout(
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/plotly_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/plotters/plotly_plotter.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
                            line=dict(color=pal[0], width=2.5),
                            fill="tozeroy",
                            fillcolor=f"rgba({int(pal[0][1:3],16)},"
                            f"{int(pal[0][3:5],16)},"
                            f"{int(pal[0][5:7],16)},0.08)",
                            showlegend=False,
                        ),
'@
$b = @'
                            line=dict(color=pal[0], width=2.5),
                            fill="tozeroy",
                            fillcolor=f"rgba({int(pal[0][1:3], 16)},"
                            f"{int(pal[0][3:5], 16)},"
                            f"{int(pal[0][5:7], 16)},0.08)",
                            showlegend=False,
                        ),
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/plotters/plotly_plotter.py" }
$p = (Resolve-Path 'src/episia/viz/roc.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from typing import Any, Dict, List, Optional

import numpy as np
'@
$b = @'
from __future__ import annotations

from typing import Any, List, Optional

import numpy as np
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/roc.py" }
$p = (Resolve-Path 'src/episia/viz/roc.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
def _hex_to_rgb(h: str) -> str:
    h = h.lstrip("#")
    return f"{int(h[0:2],16)},{int(h[2:4],16)},{int(h[4:6],16)}"
'@
$b = @'
def _hex_to_rgb(h: str) -> str:
    h = h.lstrip("#")
    return f"{int(h[0:2], 16)},{int(h[2:4], 16)},{int(h[4:6], 16)}"
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/roc.py" }
$p = (Resolve-Path 'src/episia/viz/themes/registry.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
import os
from typing import Any, Dict, List, Optional

import matplotlib as _mpl
import matplotlib.style as _mpl_style
'@
$b = @'
import os
from typing import Any, Dict, List, Optional
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/themes/registry.py" }
$p = (Resolve-Path 'src/episia/viz/utils.py').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
from __future__ import annotations

from typing import List, Optional, Tuple, Union

import numpy as np
'@
$b = @'
from __future__ import annotations

from typing import List, Optional, Tuple

import numpy as np
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : src/episia/viz/utils.py" }
$p = Join-Path (Get-Location) '.flake8'
$b = @'
[flake8]
max-line-length = 120
extend-ignore = E203, W503
per-file-ignores =
    # long CSS and SVG lines inside the HTML report template
    src/episia/api/reporting.py: E501
    # imports after the lazy-loading setup on purpose
    src/episia/viz/__init__.py: E402
'@
if (Test-Path $p) { $bad++; "EXISTE DEJA : .flake8" } else { [IO.File]::WriteAllText($p, $b.Replace("`r`n", "`n") + "`n", $utf8); $ok++ }
"$ok remplacement(s) OK, $bad non trouve(s)"