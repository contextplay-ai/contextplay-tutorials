# Google ADK lab

Read the session state written by the researcher and consumed by the writer. The catalog and model are synthetic.

## Set up

From the tutorials directory, install this framework in a separate Python 3.13 environment using the pinned example requirements.

```sh
(
  cd core
  uv venv --python 3.13 .venv-adk
  uv pip install --python .venv-adk/bin/python -e . -r examples/adk/requirements.txt
)
```

## Run both scopes

```sh
cd core
.venv-adk/bin/python -m examples.adk.api team --scope prompt --compare
.venv-adk/bin/python -m examples.adk.api team --scope workflow --compare
```

Read `arms.candidate` in each report.

| Scope | Steps per arm | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| Prompt | answer | 0 | 0 |
| Workflow | research → answer | 1 | 1 |

Both candidates should answer **Today: Orbit opens at 10:30 in Hall B.** Check that their `answer_request` digests match. Compare the baseline and candidate digests to see the effect of the edit. The release digest stays fixed. No staged message is sent.

## Inspect the native path

Read `examples/adk/team.py`. Find the `output_key` handoff and the deterministic agent that stages the final message. A tool-selection turn may appear in native event evidence without adding an experiment binding.

Run `tools` in workflow scope and compare its native model and tool activity with the experiment's `steps`.

Switch the team lesson to prompt scope again. Confirm that the native runner and lookup are absent while the writer still receives the same input. For the saved-input round trip, run the [first tutorial](../README.md#1-try-one-edit-in-both-scopes).

## Verify the lab

```sh
.venv-adk/bin/python -m examples.matrix adk --exercise
.venv-adk/bin/python -m examples.check adk
```

Run these commands from `core/`. If workflow startup refuses the environment, check its Python and package versions in the matrix report. Prompt scope can still run without importing the native runtime.
