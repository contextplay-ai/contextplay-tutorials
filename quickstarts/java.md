# Java quickstart

**Advanced** · 20 minutes · JDK 25+, Git, uv, Python 3.13, `gofmt` · offline

A visitor asks when Orbit opens. A researcher looks up the catalog, a writer answers **Today: Orbit opens at 10:30 in Hall B.** Which Java callbacks ran, and what did ContextPlay record about them?

Everything on this page runs on your machine with synthetic data and a deterministic stand-in for the model. No server, account or model key. Only installs use the network.

Observe: yes. Edit and replay locally: no. The JVM client is an observation recorder and a remote client for a ContextPlay service. It cannot run a prompt-scope or workflow-scope edit on your machine. Step 4 says where editing happens instead.

**Not verified here.** No command on this page was run end to end, because the authors' test machine has JDK 21 and the build needs JDK 25; the commands and expected values come from the [JVM museum README](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/README.md).

## What you will see

| Check | Expected result |
| --- | --- |
| Answer, every lesson | Today: Orbit opens at 10:30 in Hall B. |
| `prompt` lesson | `catalog_reads` 0, `messages_staged` 0 |
| `team` lesson | `catalog_reads` 1, `messages_staged` 1 |

## Before you begin

There is no published JAR. You build it from a core checkout.

| Tool | Why |
| --- | --- |
| JDK 25 or newer, `java` and `javac` from the same JDK | The client compiles with `--release 25` |
| Git | Clone core with its examples |
| uv and Python 3.13 | The locked environment runs the JAR build script |
| `gofmt` from Go 1.22 or newer | The build first checks the generated client sources |

The [version table](../start/before-you-begin.md#versions) lists every tool in one place. Run these from the directory that should hold the clone.

```sh
git clone --recurse-submodules https://github.com/contextplay-ai/contextplay.git
cd contextplay
uv sync --locked --python 3.13
```

## 1. Run it unchanged

From the `contextplay` directory, build the JAR into `tmp/client-demo`, then run the `team` lesson. A researcher looks up the catalog and a writer answers. Here **Today:** is part of the writer's normal answer, not an edit.

```sh
.venv/bin/python scripts/package-clients.py --output tmp/client-demo
java -cp tmp/client-demo/contextplay-jvm.jar examples/jvm/Museum.java team
```

The program prints one JSON object with `lesson`, `answer`, `catalog_reads`, `messages_staged` and `events`. Replace `team` with `prompt`, `chain` or `tools` to run the other lessons.

## 2. Observe the same file

The example records [observation](../reference/glossary.md#observation) on every run, so there is no separate observe command. Read the `events` array from the run in step 1.

The researcher looks up the catalog once. The writer keeps one [staged message](../reference/glossary.md#staged-message) in memory. Nothing is sent.

## 3. What observation gives you

Inside `ObservationRecorder.where`, the `graph`, `agent`, `tool` and `model` wrappers and `providerAttempt` record terminal metadata for each callback: kind, path, status, elapsed time, and invocation and parent identity.

Prompts, results, provider responses and exception text stay in the application. Observed events are not eligible as replay evidence: replay needs approved inputs and a way to reconstruct the call. The `snapshot` stays in memory and nothing is uploaded.

## 4. Where editing happens

To change the context of one call and compare a [baseline](../reference/glossary.md#baseline) with a [candidate](../reference/glossary.md#candidate), use one of these.

| Route | Runs where | Page |
| --- | --- | --- |
| Python SDK | Your machine | [Plain Python quickstart](python.md) |
| Node.js SDK | Your machine | [Node.js quickstart](node.md) |
| Registered workflow on a ContextPlay service | The service, called from Java with `planWorkflow`, then `runWorkflow` | [Go and JVM project clients](https://contextplay-ai.github.io/contextplay/docs/handbook/remote-clients.html) |

The service route needs a running service, a project and a bearer with the right permissions. This program does not cover it.

## What you just saw

| Lesson | Model callbacks | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| `prompt` | answer | 0 | 0 |
| `chain` | research, answer | 0 | 0 |
| `tools` | answer | 1 | 0 |
| `team` | research, answer under separate agents | 1 | 1 |

Every lesson gives the same answer. No lesson produces a request digest.

## Add this to your own app

Create one `ObservationRecorder` per run. Call `where` around the code that opts in, wrap callbacks with `ObservationRecorder.agent`, `tool` and `model`, and wrap each real provider request with `providerAttempt`. Pass static labels, never request text. Copy the pattern from [Museum.java](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) and read [Application observation](https://github.com/contextplay-ai/contextplay/blob/main/sdk/jvm-client/README.md#application-observation).

## If something went wrong

| Symptom | Cause and fix |
| --- | --- |
| `error: release version 25 not supported` during the build | `javac` is older than JDK 25. The authors reproduced this message with JDK 21. See [Java version](../reference/troubleshooting.md#java-version). |
| `.venv/bin/python: No such file or directory` from the shell | The locked environment is missing. Run `uv sync --locked --python 3.13` in `contextplay`. See [Wrong Python](../reference/troubleshooting.md#wrong-python). |
| `Could not find or load main class examples.jvm.Museum.java` | Core was cloned without submodules, or you are not in `contextplay`. Clone again with `--recurse-submodules`. |

On Windows, see [Windows](../reference/troubleshooting.md#windows).

## Next

- [Go quickstart](go.md) for the same lessons, run and checked by the authors.
- [Plain Python quickstart](python.md) to edit and replay a call.
- [Example gallery](../gallery/README.md) for the JVM stream lesson.
