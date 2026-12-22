# Before you begin

**Beginner** · 5 minutes · Git, Python 3.11+ · offline after install

You want to see one edit change one answer. What do you need on your machine for that, and what can wait until later?

For the first replay you need Git and Python 3.11 or newer. Git clones this tutorials repository, and Python runs the SDK from PyPI. No Rust, uv, core clone, server, account or model key. Installs and clones use the network once. Every lesson after that runs offline on synthetic data.

Path A is all the first replay needs. The other paths and tools can wait until a page asks for them.

## What you install, and when

Each piece is a separate install. The page that needs a piece gives its install command.

| Piece | What it is for | Where it comes from | Install path |
| --- | --- | --- | --- |
| Python SDK | The `Experiment` class that compares an edit, and the hooks that observe an app | `contextplay==0.1.0` on PyPI | A |
| Examples | Small apps to practise on, one set per framework | `contextplay-examples` on GitHub | B |
| Planner | A small program that checks each replay before any model call runs | `contextplay-plan` 0.1.0 on crates.io | B+ |
| CLI and Studio | Keep edits, test them and release one | `contextplay` 0.1.0 on crates.io | D |
| Node.js SDK | The same comparison in Node.js | `contextplay@0.1.0` on npm | E |

Each framework gets its own Python environment, named `.venv-<framework>`, so their packages never conflict. Keep the pinned versions. The examples check them before they run.

## Choose an install path

Each later page names the path it uses. Start with A. Add the others when a page asks for them.

| Path | What it gives you | Needs | Used by |
| --- | --- | --- | --- |
| A. SDK and this repository | The first replay and the report | Git, Python 3.11+ | [First replay](first-replay.md), [Read the report](read-the-report.md), [Make your own edit](make-your-own-edit.md), [Every field of the report](full-report.md) |
| B. Examples checkout | Run and observe the framework examples | Git, uv, CPython 3.13 (3.12 is the minimum for the scripts) | [Quickstarts](../quickstarts/README.md) |
| B+. Replay on a standalone chain | Edit one call in a framework example | Path B plus Rust 1.89+ to build the [planner](../reference/glossary.md#planner) once | Quickstarts, [Playbook](../playbook/README.md) |
| C. Museum lab | The framework labs at the pinned core | Git, uv, CPython 3.13, a core checkout at [core.ref](../core.ref) | [Framework labs](../README.md#2-follow-a-framework-lab) |
| D. Studio and CLI | The local Studio in a browser | Linux or macOS, a C toolchain, Rust 1.89+, Python 3.11+ | [Take it to the Studio](../playbook/06-studio.md) |
| E. Node.js | Both scopes with plain functions | Node.js 20+ | [Node.js quickstart](../quickstarts/node.md) |
| F. Go and Java | Observation of your own callbacks | Go: Go 1.22+, Git, a core checkout. Java: JDK 25+, Git, uv, Python 3.13 and `gofmt` from Go 1.22+, to build the client from a core checkout | [Go](../quickstarts/go.md), [Java](../quickstarts/java.md) |

Go and Java record [observation](../reference/glossary.md#observation) only. Editing and replay happen in the Python or Node.js SDK.

## Versions

This is the one version table for the whole program. Other pages link here.

| Tool | Version | Why you need it | Pages that need it | Install from |
| --- | --- | --- | --- | --- |
| Python | 3.11 or newer | The Python SDK, `contextplay==0.1.0` | Start here | [python.org](https://www.python.org/downloads/) |
| Git | Any current release | Clone this repository, the examples or core | Start here, quickstarts, playbook, labs | [git-scm.com](https://git-scm.com/downloads) |
| CPython for the examples scripts | 3.12 or newer | `scripts/observe.py` and `scripts/replay.py` refuse older versions | Quickstarts, playbook | [python.org](https://www.python.org/downloads/) or uv |
| CPython for framework tracks | 3.13 | Every framework track was tested on 3.13. CrewAI runs on 3.13 only. | Quickstarts, playbook | [python.org](https://www.python.org/downloads/) or uv |
| uv | Not pinned. The tutorials CI uses 0.10.8. | One environment per framework track | Quickstarts, playbook, labs | [uv](https://docs.astral.sh/uv/) |
| Rust | 1.89 or newer | Build the `contextplay-plan` planner and the `contextplay` CLI | Replay in quickstarts, playbook | [rustup.rs](https://rustup.rs/) |
| Node.js | 20 or newer | The Node.js SDK, `contextplay@0.1.0` | Node.js quickstart | [nodejs.org](https://nodejs.org/en/download) |
| Go | 1.22 or newer | The Go observation recorder, and `gofmt` for the Java build | Go and Java quickstarts | [go.dev](https://go.dev/dl/) |
| JDK | 25 or newer | Build and run the Java observation recorder | Java quickstart | [jdk.java.net](https://jdk.java.net/) |

`cargo install` compiles the planner and the CLI from source. On a 4-core test machine with its crates already downloaded, the planner built in 10 to 15 seconds. Allow a few minutes on a first install, which downloads them. The CLI is larger and took about four minutes. Install Rust before you start a quickstart, so the build does not interrupt the procedure.

Some example pages name other Rust or Node.js versions. Rust 1.89 is the minimum declared in the core `Cargo.toml`. Node.js 20 is the minimum declared by the npm package. The core repository asks for Node.js 24 only to run its own test suite.

Windows is not covered by the repositories. See [Windows](../reference/troubleshooting.md#windows).

## Install check

Run the line for each tool your path needs. Any directory works. A missing tool prints `command not found`.

```sh
python3 --version
git --version
uv --version
cargo --version
node --version
go version
java -version
```

| Check | Expected result |
| --- | --- |
| `python3 --version` | Python 3.11 or newer |
| `git --version` | Any git version string |
| `uv --version` | Any uv version string |
| `cargo --version` | cargo 1.89 or newer |
| `node --version` | v20 or newer |
| `go version` | go1.22 or newer |
| `java -version` | Version 25 or newer |

Path A needs only the first line to pass, plus `git --version`.

**If it does not match.** For a missing tool, see [Command not found](../reference/troubleshooting.md#command-not-found). For Python older than 3.11, see [Python too old for the SDK](../reference/troubleshooting.md#python-too-old-for-the-sdk). For the examples scripts, see [Wrong Python](../reference/troubleshooting.md#wrong-python). For Java, see [Java version](../reference/troubleshooting.md#java-version).

## Check an install later

Come back to these two checks after the page that does the install. The first proves the SDK is in the environment from [First replay](first-replay.md). Run it from the root of the tutorials checkout.

```sh
.venv-start/bin/python -c 'from importlib.metadata import version; print("sdk", version("contextplay"))'
```

```text
sdk 0.1.0
```

The second proves the planner file exists and can run. Run it in the terminal where a quickstart or the playbook had you install the planner and export `CONTEXTPLAY_PLANNER_EXECUTABLE`.

```sh
test -x "$CONTEXTPLAY_PLANNER_EXECUTABLE" && echo "planner ready"
```

```text
planner ready
```

**Limit.** The `export` line lasts only for the current terminal. Run it again whenever you open a new one. Forgetting it is the most common cause of `Experiment refused.` later.

**If it does not match.** A `PackageNotFoundError` means you used `python3` or another environment: use the `.venv-start/bin/python` path as written. No `planner ready` line means the variable is not set in this terminal, or it names a missing file. See [Experiment refused](../reference/troubleshooting.md#experiment-refused) and [Planner not found](../reference/troubleshooting.md#planner-not-found).

## Next

- [Zero to first replay in 10 minutes](first-replay.md)
- [Start here](README.md)
