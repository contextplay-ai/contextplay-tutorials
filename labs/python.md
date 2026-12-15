# Plain Python lab

Follow the call to the catalog in the researcher and the exact value passed to `invoke("answer", ...)`. The catalog and model are synthetic.

## Set up

Use the locked environment from the [setup guide](../README.md#set-up-the-pinned-core).

## Run both scopes

```sh
cd core
.venv/bin/python -m examples.python.api team --scope prompt --compare
.venv/bin/python -m examples.python.api team --scope workflow --compare
```

Read `arms.candidate` in each report.

| Scope | Steps per arm | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| Prompt | answer | 0 | 0 |
| Workflow | research → answer | 1 | 1 |

Both candidates should answer **Today: Orbit opens at 10:30 in Hall B.** Check that their `answer_request` digests match. Compare the baseline and candidate digests to see the effect of the edit. The release digest stays fixed. No staged message is sent.

## Inspect the native path

Read `examples/python/team.py`. Trace the tool result into the research invocation and then find where the writer stages the message.

Run `chain` in workflow scope and compare it with `team`. Both pass a result to the writer. Only `team` reads the catalog and stages a preview.

Switch the team lesson to prompt scope again. Confirm that the native runner and lookup are absent while the writer still receives the same input. For the saved-input round trip, run the [first tutorial](../README.md#1-try-one-edit-in-both-scopes).

## Verify the lab

```sh
.venv/bin/python -m examples.matrix python --exercise
.venv/bin/python -m examples.check python
```

Run these commands from `core/`. If workflow startup refuses the environment, check its Python and package versions in the matrix report. Prompt scope can still run without importing the native runtime.
