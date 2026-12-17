# Go quickstart

**Advanced** · 15 minutes · Go 1.22+ · offline

A visitor asks when Orbit opens. A researcher reads the catalog and a guide answers **Today: Orbit opens at 10:30 in Hall B.** Which Go callbacks ran, and what did ContextPlay record?

Everything on this page runs on your machine with synthetic data and a deterministic stand-in for the model. No server, account or model key. Only the clone uses the network.

Observe: yes. Edit and replay locally: no. The Go module is an observation recorder and a remote client for a ContextPlay service. It cannot run a prompt-scope or workflow-scope edit on your machine. Step 4 says where editing happens.

## What you will see

| Check | Expected result |
| --- | --- |
| Answer, every lesson | Today: Orbit opens at 10:30 in Hall B. |
| `prompt` lesson | `catalog_reads` 0, `messages_staged` 0, 2 events |
| `team` lesson | `catalog_reads` 1, `messages_staged` 1, 7 events |

## Before you begin

Use Go 1.22 or later and Git, as listed in the [version table](../start/before-you-begin.md#versions). Core mounts the examples repository at `examples/`, so clone it with submodules. Run these from the directory that should hold the clone.

```sh
git clone --recurse-submodules https://github.com/contextplay-ai/contextplay.git
cd contextplay/sdk/go-client
```

Run every command below from `contextplay/sdk/go-client`. The example imports this local module, which needs only the Go standard library. `GOPROXY=off` stops Go from downloading anything, so the run stays offline. `GOWORK=off` ignores any `go.work` file in a parent directory, so Go uses this module only.

## 1. Run it unchanged

The `team` lesson runs a researcher that reads the catalog and a guide that answers. Here **Today:** is part of the guide's normal answer, not an edit.

```sh
GOPROXY=off GOWORK=off go run ../../examples/go/main.go team
```

```text
{"lesson":"team","answer":"Today: Orbit opens at 10:30 in Hall B.","catalog_reads":1,"messages_staged":1,"events":[...]}
```

The `events` array is trimmed to `[...]` here. Its IDs change on every run. Replace `team` with `prompt`, `chain` or `tools` to run the other lessons.

## 2. Observe the same file

The example records [observation](../reference/glossary.md#observation) on every run, so there is no separate observe command. Read the `events` array from the run in step 1.

The guide [stages](../reference/glossary.md#staged-message) one message in memory and nothing is sent. The seven events arrive in the order each callback finished.

| `kind` | `path` | `boundary` |
| --- | --- | --- |
| tool | researcher, catalog | framework_hook |
| provider | researcher, research | client_request |
| model | researcher, research | framework_hook |
| agent | researcher | framework_hook |
| provider | guide, answer | client_request |
| model | guide, answer | framework_hook |
| agent | guide | framework_hook |

## 3. What observation gives you

Each event is metadata: `kind`, `path`, `status`, `attempt`, `duration_ms`, invocation and parent IDs, `framework` `go` and `fidelity` `metadata`. Each model callback has one provider attempt with the same invocation ID.

The events hold no prompt text, tool results, answers or request digests. Replay needs approved inputs and a way to reconstruct the call, and these events carry neither. The snapshot stays in memory. The program sends no HTTP request.

## 4. Where editing happens

To change the context of one call and compare a [baseline](../reference/glossary.md#baseline) with a [candidate](../reference/glossary.md#candidate), use one of these.

| Route | Runs where | Page |
| --- | --- | --- |
| Python SDK | Your machine | [Plain Python quickstart](python.md) |
| Node.js SDK | Your machine | [Node.js quickstart](node.md) |
| Registered workflow on a ContextPlay service | The service, called from Go with `PlanWorkflow`, then `RunWorkflow` | [Go and JVM project clients](https://contextplay-ai.github.io/contextplay/docs/handbook/remote-clients.html) |

The service route needs a running service, a project and a bearer with the right permissions. This program does not cover it.

## What you just saw

| Lesson | Application callbacks | Catalog reads | Messages staged | Events |
| --- | --- | ---: | ---: | ---: |
| `prompt` | answer | 0 | 0 | 2 |
| `chain` | research → answer | 0 | 0 | 4 |
| `tools` | catalog → answer | 1 | 0 | 3 |
| `team` | researcher (catalog, research) → guide (answer) | 1 | 1 | 7 |

Every lesson gives the same answer. Only `tools` and `team` read the catalog, and only `team` stages a message. No lesson produces a request digest.

## Add this to your own app

Create one `NewObservationRun` per application run. Wrap callbacks with `Observe` and a kind such as `ObservationAgent`, `ObservationTool` or `ObservationModel`, and each real provider call with `ObserveProvider`. Call `Snapshot` after your goroutines finish. Use static labels, never request text. Copy the pattern from [examples/go/main.go](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) and read [Capture metadata from application callbacks](https://github.com/contextplay-ai/contextplay/blob/main/sdk/go-client/README.md#capture-metadata-from-application-callbacks).

## If something went wrong

| Symptom | Cause and fix |
| --- | --- |
| `stat ../../examples/go/main.go: no such file or directory` | Either you are not in `contextplay/sdk/go-client`, or core was cloned without submodules and `examples/` is empty. Run `cd contextplay/sdk/go-client` from the clone's parent directory. If `ls ../../examples/go` then fails, clone again with `--recurse-submodules`. |
| `go.mod file not found in current directory or any parent directory` | You ran `go run examples/go/main.go` from the repository root, outside the Go module. Run `cd sdk/go-client` first and use the command as shown. |
| `choose prompt, chain, tools, or team` | The lesson name is misspelled. Use one of the four names, or omit it to run `team`. |

On Windows, see [Windows](../reference/troubleshooting.md#windows).

## Next

- [Java quickstart](java.md) for the same lessons in Java.
- [Plain Python quickstart](python.md) to edit and replay a call.
- [Example gallery](../gallery/README.md) for the Go stream lesson.
