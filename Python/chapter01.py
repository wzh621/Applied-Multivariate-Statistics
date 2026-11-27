from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats


DATA = Path("data")


def describe(x):
    """复算描述统计、均值的 95% t 区间和 Shapiro–Wilk 检验。"""
    x = np.asarray(x)
    n = len(x)
    mean, sd = x.mean(), x.std(ddof=1)
    q1, q3 = np.quantile(x, [0.25, 0.75], method="averaged_inverted_cdf")
    lower, upper = stats.t.interval(0.95, n - 1, loc=mean, scale=sd / np.sqrt(n))
    w, p = stats.shapiro(x)
    return {
        "n": n, "mean": mean, "median": np.median(x), "sd": sd,
        "cv": 100 * sd / mean, "min": x.min(), "q1": q1, "q3": q3,
        "max": x.max(), "lcl": lower, "ucl": upper, "shapiro_w": w, "shapiro_p": p,
    }


def standardize(x):
    return (x - x.mean()) / x.std(ddof=1)


if __name__ == "__main__":
    students = pd.read_csv(DATA / "students.csv")
    regions = pd.read_csv(DATA / "regions.csv")
    summaries = {name: describe(students[name]) for name in ["height", "weight"]}
    summaries["computers"] = describe(regions["computers"])
    print(pd.DataFrame(summaries).T.round(4))
    z = standardize(regions["computers"])
    print(regions.assign(z=z).loc[z.abs() > 2.5].round(4).to_string(index=False))
