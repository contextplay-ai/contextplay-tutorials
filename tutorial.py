"""Compare an isolated prompt and a full offline workflow using the same edit."""

from __future__ import annotations

import argparse
import json
import logging
from copy import deepcopy
from pathlib import Path
from typing import Any, Callable

import yaml
from pydantic import BaseModel, ConfigDict, Field

from contextplay import Edit, Experiment, digest

LOG = logging.getLogger(__name__)
Invoke = Callable[[str, str], str]


class LessonConfig(BaseModel):
    """Synthetic catalog fields and the two prompt recipes."""

    model_config = ConfigDict(extra="forbid", strict=True)
    exhibit: str = Field(min_length=1)
    room: str = Field(min_length=1)
    opening: str = Field(pattern=r"^(?:[01][0-9]|2[0-3]):[0-5][0-9]$")
    release_prefix: str = Field(min_length=1)
    draft_prefix: str = Field(min_length=1)


def render(step: str, recipe: dict[str, str], inputs: str) -> dict[str, str]:
    """Bind the selected recipe and explicit input to an offline request."""
    return {"step": step, "prefix": recipe["prefix"], "inputs": inputs}


def run(config: LessonConfig, *, workflow_first: bool) -> dict[str, Any]:
    """Exercise both scopes and verify the baseline's saved writer input."""
    fact = f"{config.exhibit} opens at {config.opening} in {config.room}."
    release = {"research": {"prefix": ""}, "answer": {"prefix": config.release_prefix}}
    dispatches: list[str] = []

    def infer(step: str, request: dict[str, str]) -> str:
        dispatches.append(step)
        if step == "research":
            if request["inputs"] != config.exhibit:
                raise ValueError("unknown exhibit")
            return fact
        return request["prefix"] + request["inputs"]

    def workflow(exhibit: str, invoke: Invoke) -> str:
        answer_input = invoke("research", exhibit)
        return invoke("answer", answer_input)

    lab = Experiment(release, render, infer, workflow)
    edit = Edit("answer", "prefix", config.draft_prefix)
    explicit = {"step": "answer", "inputs": fact}
    if workflow_first:
        full = lab.run("workflow", edit, entry=config.exhibit, compare=True)
        prompt = lab.run("prompt", edit, snapshot=explicit, compare=True)
    else:
        prompt = lab.run("prompt", edit, snapshot=explicit, compare=True)
        full = lab.run("workflow", edit, entry=config.exhibit, compare=True)

    saved = full["baseline"]["calls"][-1]
    saved_replay = lab.run("prompt", edit, snapshot=saved)["candidate"]
    changed = deepcopy(saved)
    changed["inputs"] += " Changed after capture."
    before = dispatches.copy()
    try:
        lab.run("prompt", edit, snapshot=changed)
    except ValueError as error:
        if "cannot be reconstructed" not in str(error):
            raise
    else:
        raise AssertionError("changed saved input was accepted")
    assert dispatches == before
    assert lab.release == release
    reports = {}
    for arm in ("baseline", "candidate"):
        assert [call["step"] for call in prompt[arm]["calls"]] == ["answer"]
        assert [call["step"] for call in full[arm]["calls"]] == ["research", "answer"]
        assert prompt[arm]["calls"][0]["request"] == full[arm]["calls"][1]["request"]
        reports[arm] = {
            "answer": full[arm]["result"],
            "request_sha256": digest(full[arm]["calls"][1]["request"]),
        }
    assert full["baseline"]["calls"][0]["request"] == full["candidate"]["calls"][0]["request"]
    assert saved_replay["calls"][0]["request"] == full["candidate"]["calls"][1]["request"]
    return {"arms": reports, "release": digest(release), "prompt_steps": ["answer"],
            "workflow_steps": ["research", "answer"], "tampered_input": "rejected before inference"}


def main() -> None:
    """Load the lesson YAML and report the checked routes."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=Path(__file__).with_name("config.yaml"))
    parser.add_argument("--workflow-first", action="store_true")
    options = parser.parse_args()
    config = LessonConfig.model_validate(yaml.safe_load(options.config.read_text(encoding="utf-8")))
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    LOG.info("%s", json.dumps(run(config, workflow_first=options.workflow_first), indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
