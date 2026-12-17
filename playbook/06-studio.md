# Take it to the Studio

**Beginner** · 20 minutes · Rust 1.89+ · Python 3.11+ · Linux or macOS · offline after install

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

A synthetic slide is titled **A practical introduction to keyboard shortcuts for beginners**. It wraps. Does a shorter title instruction fix the layout when the whole slide workflow runs? This play asks the questions of plays 1 to 5 with the `contextplay` CLI, then in the Studio. Everything runs on your machine with synthetic data. No account or model key. The only server listens on `127.0.0.1:8417`.

## Goal

Run one title edit in prompt scope and in workflow scope from the terminal, then find the same ideas in the Studio.

## When to use it

Use the Studio to inspect runs in a browser, keep drafts and versions, or show a comparison to someone else.

## Steps

You need a C toolchain, Rust 1.89 or newer and Python 3.11 or newer. See the [version table](../start/before-you-begin.md#versions).

### 1. Install the CLI

The install compiles from crates.io and needs the network. It took about four minutes on the test machine.

```sh
cargo install --locked contextplay --version 0.1.0
```

### 2. Create a workspace

Run from any directory outside a repository. The `unset` line clears settings that would point the CLI at a remote service or another project. `init` writes only into an empty directory, so run it before you create the virtual environment.

```sh
unset CONTEXTPLAY_URL CONTEXTPLAY_CONFIG CONTEXTPLAY_TOKEN
mkdir contextplay-demo
cd contextplay-demo
contextplay init
python3 -m venv .venv
.venv/bin/python -m pip install 'contextplay[worker]==0.1.0'
```

`init` prints `"status":"initialized"`. Run every later command from `contextplay-demo`.

### 3. Read the plan before anything runs

`--dry-run` shows the plan without inference. This is the terminal version of play 1: it names the target and the change.

```sh
contextplay replay --dry-run > plan.json
.venv/bin/python -c 'import json; p = json.load(open("plan.json")); print(p["scope"], p["inferences"], p["target"]); [print(c["before"], "->", c["after"]) for c in p["changes"]]'
```

```text
prompt 1 slides/title#title.instruction
Write a descriptive title. -> Write a short title.
```

Here `target` is the binding and field the edit changes. It is not the `visited` or `skipped` value that the examples launcher reports.

### 4. Replay the title call

```sh
contextplay replay > prompt.json
.venv/bin/python -c 'import json; c = json.load(open("prompt.json"))["candidate"]; print(c["result"], c["trace"])'
```

```text
Keyboard shortcuts for beginners ['title']
```

Only the title call ran, with the recorded topic and audience. The CLI report keeps `baseline` and `candidate` at the top level, where the examples launcher uses `arms`.

### 5. Run the full workflow

```sh
contextplay replay --mode workflow --compare > workflow.json
.venv/bin/python -c 'import json; r = json.load(open("workflow.json")); print(r["status"], r["plan"]["inferences"], r["first_divergence"]); [print(k, r[k]["result"]["title"], "|", r[k]["result"]["layout"], "|", r[k]["trace"]) for k in ("baseline", "candidate")]'
```

```text
completed 4 title
baseline A practical introduction to keyboard shortcuts for beginners | wrap | ['outline', 'title', 'layout']
candidate Keyboard shortcuts for beginners | single line | ['outline', 'title', 'layout']
```

Each arm generated an outline, then a title, then measured the layout. The arms first differ at `title`. The shorter title fits on a single line.

### 6. Start the Studio

```sh
contextplay serve
```

The server prints **ContextPlay at http://127.0.0.1:8417**. Open [Slides Studio](http://127.0.0.1:8417/slides.html). Stop the server with Ctrl+C when you are done.

### 7. Repeat the comparison in the browser

**Not verified here.** No browser session was run, so the labels below come from the [Slides Studio guide](https://github.com/contextplay-ai/contextplay-docs/blob/main/workbench.md) and were not clicked.

In **Edit slide title**, choose **Try a shorter title**, then **Compare titles**. Review the plan and choose **Execute**. Then choose **Test full workflow** to run the same edit from the brief. **Save draft** keeps the change.

**Limit.** The crates.io release includes the 0.1.0 Studio. The current workbench guides, including the labels above, follow the [source checkout](https://github.com/contextplay-ai/contextplay#run-locally). Labels and pages in the installed Studio may differ.

## Check

| Check | Expected result |
| --- | --- |
| `contextplay init` | `"status":"initialized"` |
| Dry-run target | `slides/title#title.instruction`, 1 inference |
| Prompt candidate | Keyboard shortcuts for beginners, trace `title` |
| Workflow baseline | A practical introduction to keyboard shortcuts for beginners, `wrap` |
| Workflow candidate | Keyboard shortcuts for beginners, `single line` |
| Workflow trace per arm | `outline` → `title` → `layout` |
| Workflow inferences | 4 for both arms |
| `/` and `/slides.html` on `127.0.0.1:8417` | Both load |

## Where the playbook appears in the Studio

| Play | Terminal | Studio, from the guides |
| --- | --- | --- |
| 1 Find the call | `plan.target` | **Workflow map**, **Exact context** |
| 2 Edit one call | `contextplay replay` | **Compare titles** |
| 3 Run the full workflow | `--mode workflow --compare` | **Test full workflow** |
| 4 Change the input | `--inputs` | **Edit inputs**, **Edit workflow brief** |
| 5 Decide | your decision record | **Save draft**, **Versions** |

The Studio column is **Not verified here.** for the same reason as step 7.

## If it does not match

- `init` refuses: the directory is not empty. See [init needs an empty directory](../reference/troubleshooting.md#init-needs-an-empty-directory).
- `serve` cannot bind: another process uses the port. See [port 8417 in use](../reference/troubleshooting.md#port-8417-in-use).
- `pip` is missing or the worker package is not found: see [virtual environment has no pip](../reference/troubleshooting.md#virtual-environment-has-no-pip) and [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter).

**Limit.** Keep this version on trusted synthetic workloads. Customer data, untrusted code and paid team releases need separate qualification.

## What to record

In a new [decision record](decision-record.md), use `plan.target` as the binding, `Write a descriptive title.` as the release value and `Write a short title.` as the draft. Record both workflow arms with their `layout`. Note whether you also ran the browser steps.

## Next

[What next](../reference/what-next.md) · [Decision record template](decision-record.md) · [Playbook](README.md)
