"""Print the full report for one edit. Synthetic data, offline, no model key.

Usage: first_report.py [unchanged | prompt | workflow] [WORDING] [FIELD]
"""

from __future__ import annotations

import json
import sys

from contextplay import Edit, Experiment

# The same app as the first replay: this file adds no steps and no wording.
from first_replay import CATALOG, RELEASE, infer, render, workflow

experiment = Experiment(RELEASE, render, infer, workflow)
mode = sys.argv[1] if len(sys.argv) > 1 else "unchanged"
wording = sys.argv[2] if len(sys.argv) > 2 else "Today: "
field = sys.argv[3] if len(sys.argv) > 3 else "prefix"

if mode == "unchanged":
    # No edit: the whole workflow runs with the release as it is.
    report = experiment.run("workflow", entry="Orbit")
    print(report["candidate"]["result"])
elif mode in ("prompt", "workflow"):
    edit = Edit("answer", field, wording)
    if mode == "prompt":
        report = experiment.run(
            "prompt", edit, snapshot={"step": "answer", "inputs": CATALOG["Orbit"]}, compare=True,
        )
    else:
        report = experiment.run("workflow", edit, entry="Orbit", compare=True)
    print(json.dumps(report, indent=2))
else:
    raise SystemExit("usage: first_report.py [unchanged | prompt | workflow] [WORDING] [FIELD]")
