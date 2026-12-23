# Troubleshooting

**Reference** · 21 symptoms · each one reproduced unless marked

Find the message you see in a table, then follow its entry. Each entry gives the exact text, the cause and a fix. For a message about a model or your own `Experiment`, such as `unknown step or field`, open the [handbook's troubleshooting page](https://contextplay-ai.github.io/contextplay/docs/handbook/troubleshooting.html).

| Message or behaviour | Where it appears | Entry |
| --- | --- | --- |
| A message about a missing key, such as `Could not resolve authentication method` | Quickstarts, plays 1 to 5 | [No key in this terminal](#no-key-in-this-terminal) |
| `command not found` for `python3`, `git`, `uv` or `cargo` | Any page | [Command not found](#command-not-found) |
| `No matching distribution found for contextplay==0.1.0` | First replay, any SDK install | [Python too old for the SDK](#python-too-old-for-the-sdk) |
| `ensurepip is not available`, then `No module named pip` | `python3 -m venv` | [Virtual environment has no pip](#virtual-environment-has-no-pip) |
| `No module named 'contextplay'` or `No module named 'yaml'` | First replay, `scripts/observe.py`, `scripts/replay.py` | [SDK not in this interpreter](#sdk-not-in-this-interpreter) |
| `Run contextplay init in an empty directory` | `contextplay init` | [Init needs an empty directory](#init-needs-an-empty-directory) |
| `Address already in use (os error 98)`, or `(os error 48)` on macOS | `contextplay serve` | [Port 8417 in use](#port-8417-in-use) |
| `ScopedValue is a preview API and is disabled by default` | Java quickstart, offline Java files | [Java version](#java-version) |
| `Cannot find package 'contextplay'` | Node.js | [Node cannot find contextplay](#node-cannot-find-contextplay) |
| Commands fail on Windows | Any page | [Windows](#windows) |

These messages come from the [offline example files](../gallery/offline-files.md) and the [labs](../README.md#go-deeper-with-the-labs):

| Message or behaviour | Where it appears | Entry |
| --- | --- | --- |
| `Experiment refused. Check the pinned script, ...` | `scripts/replay.py` | [Experiment refused](#experiment-refused) |
| Refusal with the planner variable set | `scripts/replay.py` | [Planner not found](#planner-not-found) |
| `No module named examples.python.api` | Labs on core main | [No module named examples](#no-module-named-examples) |
| `No module named pip` after `uv venv` | A uv environment | [No module named pip](#no-module-named-pip) |
| `differs from the profile pin`, `package_version_mismatch` | Observation, labs | [Package version mismatch](#package-version-mismatch) |
| `runtime_mismatch` | Labs on Python 3.14 | [Runtime mismatch](#runtime-mismatch) |
| `No package metadata was found`, `package_missing` | Observation, labs | [Package missing](#package-missing) |
| Only `candidate` in the report | Replay, labs | [Only one answer](#only-one-answer) |
| `Input should be a valid string` | `tutorial.py`, labs | [YAML validation error](#yaml-validation-error) |
| `Use CPython 3.12 or later for script observation` | `scripts/observe.py` | [Wrong Python](#wrong-python) |
| Shared packages change version | One environment for every track | [ADK and CrewAI conflict](#adk-and-crewai-conflict) |

## No key in this terminal

The file calls Claude or OpenAI and finds no key. Each library says it in its own words:

| You use | Claude | OpenAI |
| --- | --- | --- |
| Plain Python, Node.js | `Could not resolve authentication method` | |
| LangGraph, LangChain, Deep Agents | `Anthropic authentication failed` | `Missing credentials` |
| Google ADK | `Missing Anthropic API Key` | `Missing credentials` |
| CrewAI | `ANTHROPIC_API_KEY is required for model` | `OPENAI_API_KEY is required for model` |
| Go | `no Anthropic credentials found` | |
| Java | `NullPointerException: value` | |

A key that you export is gone when that terminal closes. Run the `export` line of the page again, in the terminal that runs the file. [Keys and models](https://contextplay-ai.github.io/contextplay/docs/handbook/troubleshooting.html#keys-and-models) has the other messages about keys and model names.

## Command not found

Your shell does not know the tool the page asks for. The text varies by shell. Bash prints a line that ends like this:

```text
bash: line 1: cargo: command not found
```

Install the tool, then open a new terminal so the shell finds it. Each row of the [version table](../start/before-you-begin.md#versions) links the official installer.

- `python3`: install Python 3.11 or newer. Every Python page needs it.
- `git`: install Git. The first replay needs it to clone this repository.
- `uv`: install [uv](https://docs.astral.sh/uv/). The labs and the offline example files need it. The first replay does not.
- `cargo`: install Rust 1.89 or newer with rustup. It builds Studio in [play 6](../playbook/06-studio.md) and the [planner](glossary.md#planner) for the offline example files. The first replay does not need it. The rustup installer adds `$HOME/.cargo/bin` to your shell profile. Until you open a new terminal, load it in the current one:

**Not verified here.** Rust was already installed on the test machine, so the line below was not run after a fresh rustup install.

```sh
. "$HOME/.cargo/env"
```

**Check.** `cargo --version` prints `cargo 1.89` or newer.

## Python too old for the SDK

The SDK install stops before anything downloads.

```sh
.venv-start/bin/python -m pip install contextplay==0.1.0
```

```text
ERROR: Ignored the following versions that require a different python version: 0.1.0 Requires-Python >=3.11
ERROR: Could not find a version that satisfies the requirement contextplay==0.1.0 (from versions: none)
ERROR: No matching distribution found for contextplay==0.1.0
```

`contextplay==0.1.0` needs Python 3.11 or newer, and the environment was created with an older `python3`. Check which versions you have, for example `python3.13 --version`, then remove the environment and create it again with a newer interpreter from the root of the tutorials checkout.

```sh
rm -rf .venv-start
python3.13 -m venv .venv-start
.venv-start/bin/python -m pip install contextplay==0.1.0
```

Any version from 3.11 up works for the first replay. The examples scripts need more, see [Wrong Python](#wrong-python).

**Check.** `.venv-start/bin/python --version` prints 3.11 or newer, and the install ends with `Successfully installed`.

## Virtual environment has no pip

On Debian and Ubuntu, `python3 -m venv` needs a separate system package. Without it the command stops with this message, and it leaves a folder that has no pip.

```text
The virtual environment was not created successfully because ensurepip is not
available.  On Debian/Ubuntu systems, you need to install the python3-venv
package using the following command.
```

If you go on to the install line anyway, it prints this:

```text
/path/to/contextplay-tutorials/.venv-start/bin/python: No module named pip
```

Install the package the message names, for your Python version, then remove the folder and create it again from the root of the tutorials checkout.

**Not verified here.** The test machine already has the venv package, so the first message was copied from the Debian `venv` module and the `apt` line was not run. The `No module named pip` line was reproduced.

```sh
sudo apt install python3.12-venv
rm -rf .venv-start
python3 -m venv .venv-start
```

If you cannot install system packages, [uv](https://docs.astral.sh/uv/) can create the environment instead. Then install with `uv pip install --python .venv-start/bin/python contextplay==0.1.0`, as in [No module named pip](#no-module-named-pip).

**Check.** `.venv-start/bin/python -m pip --version` prints a pip version.

## SDK not in this interpreter

The script starts, then stops at its first import.

```text
ModuleNotFoundError: No module named 'contextplay'
```

The interpreter that ran the script is not the one you installed the SDK into. Usually the command started with `python3` instead of the environment's own interpreter. Run the script with the explicit path the page shows, from the root of the tutorials checkout.

```sh
.venv-start/bin/python start/first_replay.py
```

In an examples checkout, `scripts/observe.py` and `scripts/replay.py` import PyYAML before the SDK, so the same mistake prints this instead:

```text
ModuleNotFoundError: No module named 'yaml'
```

The SDK installs PyYAML, so the cure is the same. Run the launcher with the interpreter of the environment the page created, for example `.venv-python/bin/python`, or install the SDK into the one you used. For a framework package that is missing, see [Package missing](#package-missing).

**Check.** The first replay prints its table, ending with **Release unchanged: yes**.

## Init needs an empty directory

`contextplay init` writes a starter workspace and refuses a directory that already has files.

```sh
contextplay init
```

```text
{"code":"CLI_ERROR","message":"Run contextplay init in an empty directory"}
```

Create a new directory and run `init` before you create the virtual environment, because `.venv` counts as content.

```sh
mkdir contextplay-demo
cd contextplay-demo
contextplay init
```

**Check.** `init` prints `"status":"initialized"` and creates `config.yaml`, `web` and `workflows`.

## Port 8417 in use

`contextplay serve` stops at once.

```text
{"code":"CLI_ERROR","message":"Address already in use (os error 98)"}
```

On macOS the same message ends with `(os error 48)`. The number is the operating system's own code for a port in use.

Another program already listens on `127.0.0.1:8417`, usually an earlier `contextplay serve` in another terminal. Stop that one with Ctrl+C. To keep both, start the new one on another loopback port from the workspace directory.

```sh
contextplay serve --listen 127.0.0.1:8418
```

**Check.** The server prints `ContextPlay at http://127.0.0.1:8418` and the page loads at that address.

## Java version

The ContextPlay client for Java does not compile with an older JDK.

```text
error: ScopedValue is a preview API and is disabled by default.
```

JDK 21 to 24 print this line. Even older ones print `cannot find symbol` for the same class, `ScopedValue`. Install [JDK 25 or later](https://jdk.java.net/), open a new terminal and look at both versions:

```sh
java -version
javac -version
```

**Check.** Both print 25 or later. Then run the `javac` line of your page again.

## Node cannot find contextplay

Node.js stops before your script runs.

```text
Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'contextplay' imported from /path/to/experiment.mjs
```

The package is not installed in the directory that holds the script, or in any parent directory. Install it beside the script. The install needs network access and Node.js 20 or newer.

```sh
npm install contextplay@0.1.0
node experiment.mjs
```

## Windows

**Not verified here.** No program page was run on Windows, and the ContextPlay repositories do not cover it.

The Studio and CLI state Linux or macOS. Command blocks in this program use POSIX shell syntax and paths such as `.venv/bin/python`. On Windows, use a Linux or macOS machine for now. Windows Subsystem for Linux may work but was not tested.

## Experiment refused

You run a replay from a `contextplay-examples` checkout and the launcher prints one line, then exits with status 2.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --compare
```

```text
Experiment refused. Check the pinned script, dependencies, planner, inputs and budget.
```

The launcher uses this one line for every refusal. On a first run the usual cause is the [planner](glossary.md#planner): `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset, and the default path `target/debug/contextplay-plan` exists only in a core checkout after a Cargo build. No model call runs. The writer did not run in either arm.

Install the registry planner once, point the variable at it, then run the same command again from the examples checkout. The install needs network access and Rust 1.89 or newer.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
.venv-demo/bin/python scripts/replay.py langgraph prompt --compare
```

**Check.** The report shows **Open the survey gate at 06:40.** for the baseline and **Close the survey gate at 06:40.** for the candidate.

**If it does not match.** Work through the other causes the launcher covers, in this order: CPython 3.12 or newer ([Wrong Python](#wrong-python)), the pinned package versions ([Package version mismatch](#package-version-mismatch)), an unchanged script file, an input that matches the profile pattern, and a saved input younger than one hour. A workflow comparison needs a [budget](glossary.md#budget) of four. A refused arm is never retried automatically.

## Planner not found

You set `CONTEXTPLAY_PLANNER_EXECUTABLE`, but the replay is still refused with the [Experiment refused](#experiment-refused) line. The launcher does not say that the file is missing. Check that the variable names an existing file.

```sh
ls -l "$CONTEXTPLAY_PLANNER_EXECUTABLE"
```

`cargo install --root DIR` places the binary in `DIR/bin/contextplay-plan`. Without `--root` it goes to `~/.cargo/bin/contextplay-plan`. A build from a core checkout puts it in `target/debug/contextplay-plan`. Use an absolute path, and export the variable in the same terminal that runs the launcher.

## No module named examples

You follow a lab on the current core `main` branch and Python cannot find the lesson module.

```sh
.venv/bin/python -m examples.python.api prompt
```

```text
/path/to/core/.venv/bin/python: No module named examples.python.api
```

The labs in [labs/](../labs/python.md) use `examples.<track>.api`, which exists only at the core revision in [core.ref](../core.ref). Core `main` replaced it with `examples.runner`. Run the same lesson through the runner from the core checkout root.

```sh
.venv/bin/python -m examples.runner python prompt
```

Two related messages have different causes. A message that contains `No module named 'examples'` means the command ran outside the core checkout root, so change to that directory first. `No module named examples.runner` means the `examples/` folder is empty because core was cloned without submodules. Clone with `git clone --recurse-submodules`, or run `git submodule update --init --recursive` in an existing clone.

**Check.** The runner prints one JSON line whose candidate answer is **Today: Orbit opens at 10:30 in Hall B.**

## No module named pip

You created the environment with `uv venv` and then called pip inside it.

```sh
uv venv --python 3.13 .venv-demo
.venv-demo/bin/python -m pip install contextplay==0.1.0
```

```text
/path/to/contextplay-examples/.venv-demo/bin/python: No module named pip
```

A uv environment has no pip of its own. Install through uv and name the interpreter. The install needs network access.

```sh
uv pip install --python .venv-demo/bin/python contextplay==0.1.0
```

If you prefer pip, create the environment with `python3 -m venv` instead, as [First replay](../start/first-replay.md#1-install-and-run) does.

## Package version mismatch

The installed framework version differs from the version the example pins. The standalone observer stops before the script starts.

```text
observe.py: error: Observation setup failed before execution: langgraph 1.2.25 differs from the profile pin 1.3.3
```

In a lab on core `main`, workflow scope stops with a reason code, and `examples.matrix` reports the same code for every lesson.

```text
contextplay.integrations.startup.UnsupportedCapability: workflow: package_version_mismatch
```

Profiles check exact versions, so a newer or older patch release is refused. Prompt scope still runs because it does not import the framework. Reinstall the pins from the track's `requirements.txt`. For a standalone track, run this from the examples checkout.

```sh
uv pip install --python .venv-demo/bin/python -r langgraph/standalone/requirements.txt
```

For a lab, reinstall from the core checkout root with the lab file, for example `-r examples/langgraph/requirements.txt`.

**Check.** Observation prints the normal summary line, for example `ContextPlay langgraph · complete · graph=1, model=3, tool=1` for `team.py`.

## Runtime mismatch

A LangChain, Deep Agents, Google ADK or CrewAI lesson on Python 3.14 stops in workflow scope.

```text
contextplay.integrations.startup.UnsupportedCapability: workflow: runtime_mismatch
```

The optional tracks allow Python 3.13 only. This is the example policy, not a statement about upstream Python support. Prompt scope still runs on 3.14. Plain Python and LangGraph lessons also accept 3.14. Create a 3.13 environment from the core checkout root and install the track there.

```sh
uv venv --python 3.13 tmp/museum
uv pip install --python tmp/museum/bin/python -e . -r examples/langchain/requirements.txt
tmp/museum/bin/python -m examples.runner langchain team --scope workflow --compare
```

**Check.** The candidate answer is **Today: Orbit opens at 10:30 in Hall B.** with `catalog_reads` 1 and `messages_staged` 1.

## Package missing

The framework is not installed in the environment you used. The standalone observer reports:

```text
observe.py: error: Observation setup failed before execution: No package metadata was found for langgraph
```

A lab on core `main` reports `workflow: package_missing`, and `examples.matrix` lists `package_missing` for every capability. Install the track's pinned requirements into that same environment, as in [Package version mismatch](#package-version-mismatch) for a standalone track or [Runtime mismatch](#runtime-mismatch) for a lab.

## Only one answer

The command succeeds but the report has no baseline. The `arms` object holds only `candidate`, and the launcher `budget` reads 1.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt
```

Without `--compare` the launcher and the lab run the candidate alone, by design. Add `--compare` to run the [baseline](glossary.md#baseline) as well.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --compare
```

**Check.** `arms` lists `baseline` and `candidate`, and `budget` reads 2 in prompt scope.

## YAML validation error

You edited a config file and the run stops with a validation error that names `opening`.

```text
pydantic_core._pydantic_core.ValidationError: 1 validation error for LessonConfig
opening
  Input should be a valid string [type=string_type, input_value=630, input_type=int]
```

YAML reads an unquoted `10:30` as the base-60 number 630. Labs print the same message with `Exhibit` in place of `LessonConfig`. Quote the time and keep the HH:MM form, `opening: "10:30"`. Also check the field names: `tutorial.py` uses `release_prefix` and `draft_prefix`, while the labs use `prefix` and `draft`. From the tutorials checkout, run the supplied file to compare, with the environment from [First replay](../start/first-replay.md).

```sh
.venv-start/bin/python tutorial.py --config config.yaml
```

In the labs, use `core/.venv/bin/python` instead.

**Check.** The baseline answer is **Visitor information: Orbit opens at 10:30 in Hall B.**

## Wrong Python

The examples scripts need CPython 3.12 or newer. On Python 3.11 the observer stops with a usage message, and `scripts/replay.py` prints the [Experiment refused](#experiment-refused) line.

```text
observe.py: error: Use CPython 3.12 or later for script observation
```

The SDK itself installs on Python 3.11, so a working first replay does not prove the version is right for the examples. CrewAI runs on 3.12 and 3.13 here, not on 3.14. Python 3.13 works for every framework, and the labs ask for it. Create the environment with an explicit version from the examples checkout.

```sh
uv venv --python 3.13 .venv-demo
```

## ADK and CrewAI conflict

Installing CrewAI into the same environment as the other tracks succeeds, but it moves shared packages to older versions. With the standalone requirements, adding CrewAI beside Google ADK changes `pydantic` from 2.14.4 to 2.12.5 and `httpx` from 0.29.0 to 0.28.1. The other tracks were checked against their own resolution, not this one. Keep CrewAI in its own environment, as the examples repository does. Run from the examples checkout.

```sh
uv venv --python 3.13 .venv-adk
uv pip install --python .venv-adk/bin/python -r adk/standalone/requirements.txt contextplay==0.1.0
uv venv --python 3.13 .venv-crewai
uv pip install --python .venv-crewai/bin/python \
  -r crewai/standalone/requirements.txt contextplay==0.1.0
```

**Limit.** The exact versions above come from a resolution on 2026-12-17 and move as packages release. The rule does not.

## Next

[Glossary](glossary.md) · [FAQ](faq.md) · [What next](what-next.md)
