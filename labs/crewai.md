# CrewAI lab

Read the research task result that CrewAI includes in the writer task's context. The catalog and model are synthetic.

## Set up

From the tutorials directory, install this framework in a separate Python 3.13 environment using the pinned example requirements.

```sh
(
  cd core
  uv venv --python 3.13 .venv-crewai
  uv pip install --python .venv-crewai/bin/python -e . -r examples/crewai/requirements.txt
)
```

## Run both scopes

```sh
cd core
.venv-crewai/bin/python -m examples.crewai.api team --scope prompt --compare
.venv-crewai/bin/python -m examples.crewai.api team --scope workflow --compare
```

Read `arms.candidate` in each report.

| Scope | Steps per arm | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| Prompt | answer | 0 | 0 |
| Workflow | research → answer | 1 | 1 |

Both candidates should answer **Today: Orbit opens at 10:30 in Hall B.** Check that their `answer_request` digests match. Compare the baseline and candidate digests to see the effect of the edit. The release digest stays fixed. No staged message is sent.

## Inspect the native path

Read `examples/crewai/team.py`. Trace the native lookup into the research task, then follow task `context` into the writer. Use the separate environment to keep its dependencies isolated.

Run `chain` and `team` in workflow scope. Inspect how the task context stays explicit as the second lesson adds the lookup.

Switch the team lesson to prompt scope again. Confirm that the native runner and lookup are absent while the writer still receives the same input. For the saved-input round trip, run the [first tutorial](../README.md#1-try-one-edit-in-both-scopes).

## Verify the lab

```sh
.venv-crewai/bin/python -m examples.matrix crewai --exercise
.venv-crewai/bin/python -m examples.check crewai
```

Run these commands from `core/`. If workflow startup refuses the environment, check its Python and package versions in the matrix report. Prompt scope can still run without importing the native runtime.
