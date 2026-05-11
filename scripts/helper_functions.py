from __future__ import annotations

from pathlib import Path
import pandas as pd


EXCEL_DATE_ORIGIN = "1899-12-30"


def to_datetime_safe(series: pd.Series) -> pd.Series:
    """Convert Excel serial or datetime-like values to pandas datetime."""
    if pd.api.types.is_numeric_dtype(series):
        return pd.to_datetime(series, unit="D", origin=EXCEL_DATE_ORIGIN, errors="coerce")
    return pd.to_datetime(series, errors="coerce")


def ensure_dir(path: Path) -> None:
    path.mkdir(parents=True, exist_ok=True)


def gbp_convert(value: pd.Series, rate: pd.Series) -> pd.Series:
    return value.astype(float) * rate.astype(float)


def activity_decay_projection(
    observed: pd.DataFrame,
    projection_horizon: int = 12,
    monthly_decay: float = 0.08,
) -> pd.DataFrame:
    """Project expected per-card monthly profit using decay beyond observed tenure."""
    result = observed[["tenure_month", "expected_profit_per_card"]].dropna().copy()
    result = result.sort_values("tenure_month")

    if result.empty:
        return pd.DataFrame(columns=["tenure_month", "expected_profit_per_card", "method"])

    last_month = int(result["tenure_month"].max())
    last_value = float(result.loc[result["tenure_month"] == last_month, "expected_profit_per_card"].iloc[0])

    rows = result.to_dict("records")
    for m in range(last_month + 1, projection_horizon):
        periods_after = m - last_month
        projected = last_value * ((1 - monthly_decay) ** periods_after)
        rows.append({"tenure_month": m, "expected_profit_per_card": projected})

    out = pd.DataFrame(rows)
    out["method"] = "decay"
    return out


def carry_forward_projection(observed: pd.DataFrame, projection_horizon: int = 12) -> pd.DataFrame:
    """Project expected per-card monthly profit by carrying forward stable recent average."""
    result = observed[["tenure_month", "expected_profit_per_card"]].dropna().copy().sort_values("tenure_month")
    if result.empty:
        return pd.DataFrame(columns=["tenure_month", "expected_profit_per_card", "method"])

    last_month = int(result["tenure_month"].max())
    stable_window = result.tail(min(3, len(result)))
    stable_mean = float(stable_window["expected_profit_per_card"].mean())

    rows = result.to_dict("records")
    for m in range(last_month + 1, projection_horizon):
        rows.append({"tenure_month": m, "expected_profit_per_card": stable_mean})

    out = pd.DataFrame(rows)
    out["method"] = "carry_forward"
    return out
