# Read the report

**Beginner** · 10 minutes · Python 3.11+ · offline

`tutorial.py` printed a block of JSON. Which lines tell you what the edit changed, what ran, and whether you can trust the comparison?

Everything on this page runs on your machine with synthetic data. No server, account or model key.

## 1. Print the report

Run this from the root of the tutorials checkout, with the environment from [First replay](first-replay.md).

```sh
.venv-start/bin/python tutorial.py
```

```text
"arms": {
  "baseline": {
    "answer": "Visitor information: Orbit opens at 10:30 in Hall B.",
    "request_sha256": "<64 hex characters>"
  },
  "candidate": {
    "answer": "Today: Orbit opens at 10:30 in Hall B.",
    "request_sha256": "<64 hex characters>"
  }
},
"prompt_steps": ["answer"],
"release": "<64 hex characters>",
"tampered_input": "rejected before inference",
"workflow_steps": ["research", "answer"]
```

The output is trimmed and the lists are folded onto one line.

## The four fields

Read them in this order. Each one answers one question.

| Field | Question it answers | In `tutorial.py` |
| --- | --- | --- |
| Steps | Which steps ran in each arm? | `prompt_steps`, `workflow_steps` |
| Answer | What did each arm return? | `arms.baseline.answer`, `arms.candidate.answer` |
| Request digest | What request reached the edited step? | `arms.<arm>.request_sha256` |
| Release | Did the approved context stay fixed? | `release` |

How to read them:

- The two answers differ only by the prefix. That difference is the effect of the [edit](../reference/glossary.md#edit).
- The steps also tell you the [scope](../reference/glossary.md#scope), which this report has no field for. Prompt scope ran `answer`. Workflow scope ran `research`, then `answer`.
- A [digest](../reference/glossary.md#digest) is the SHA-256 of a request. Equal digests mean the same request. The baseline and candidate digests differ because the candidate request carries the draft prefix.
- Run `tutorial.py --workflow-first` and compare. The two `request_sha256` values for each arm and the `release` value match the first run.

**Limit.** Equal digests show the answer step received the same request. They say nothing about model quality.

## Field names by tool

You need this section later, not now. Two tools you meet after this page print the same ideas under different names. The museum lab is the comparison runner used by the [framework labs](../README.md#2-follow-a-framework-lab). The replay launcher is the script the quickstarts and the playbook use to replay one call. Come back to this table when you reach either one.

| Field | `tutorial.py` | Museum lab | Replay launcher |
| --- | --- | --- | --- |
| Scope | Named by `prompt_steps` and `workflow_steps` | `scope` | `scope` |
| Steps | `prompt_steps`, `workflow_steps` | `arms.<arm>.steps` | `arms.<arm>.trace` |
| Answer | `arms.<arm>.answer` | `arms.<arm>.answer` | `arms.<arm>.result` |
| Request digest | `arms.<arm>.request_sha256` | `arms.<arm>.answer_request` | `arms.<arm>.writer_request_sha256` |
| Release | `release` | `release` | `release` |

The museum lab report is built in [lab/experiment.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/lab/experiment.py) in the examples repository. The replay launcher is [scripts/replay.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/replay.py) in the same repository. Its `trace` lists the steps of a standalone chain: `root` is the entry function, not a model call, and `extract` and `writer` are the two model calls. See [trace](../reference/glossary.md#trace) and [root](../reference/glossary.md#root).

The wording you edit also has three spellings.

| Setting | Tutorial `config.yaml` | Lab track `config.yaml` | Launcher `replay.yaml` |
| --- | --- | --- | --- |
| Released wording | `release_prefix` | `prefix` | `base` |
| Draft wording | `draft_prefix` | `draft` | `draft` |

Each tool adds a few fields of its own. The lab adds `catalog_reads`, `messages_staged` and `provider_evidence`, which is `complete` or `incomplete`. The launcher adds `inferences`, the model calls each arm made, `budget` and `target`, which is `visited` or `skipped`. See [evidence](../reference/glossary.md#evidence) and [budget](../reference/glossary.md#budget).

## Next

- [Make your own edit](make-your-own-edit.md)
- [Pick your framework](../quickstarts/README.md)
- [Start here](README.md)
