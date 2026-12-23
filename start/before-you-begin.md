# Before you begin

**Beginner** · 5 minutes · Git, Python 3.11+ · offline

You want to see one edit change one answer. What do you need on your machine for that?

Two tools. Git copies this repository, and Python 3.11 or later runs the SDK. You need no account, server or model key.

## Install check

Run these lines in any folder.

```sh
python3 --version
git --version
```

**Check** that the first line prints Python 3.11 or later. Any version of Git works.

**If it does not match.** For `command not found`, see [Command not found](../reference/troubleshooting.md#command-not-found). For an older Python, see [Python too old for the SDK](../reference/troubleshooting.md#python-too-old-for-the-sdk).

That is all [your first replay](first-replay.md) needs. The rest of this page can wait until another page asks for a tool.

## What the other pages need

| You want to | You need |
| --- | --- |
| Do the first replay, read its report and make your own edit | Git, Python |
| Try a [Python quickstart](../quickstarts/README.md), an [example app](../gallery/README.md) or plays 1 to 5 of the [playbook](../playbook/README.md) | Python, your own model key |
| Try the [Node.js quickstart](../quickstarts/node.md) or a [Node.js example app](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node.html) | Node.js, your own Anthropic key |
| Use Studio in [play 6](../playbook/06-studio.md) | Rust, a C toolchain, Python, Linux or macOS |
| Record the calls of a [Go](../quickstarts/go.md) app | Go, Git, your own Anthropic key |
| Record the calls of a [Java](../quickstarts/java.md) app | JDK, Git, your own Anthropic key |
| Run an [offline example file](../gallery/offline-files.md) | uv, Python 3.13, Git. Rust too, if you replay it |
| Follow a [framework lab](../README.md#2-follow-a-framework-lab) | uv, Python 3.13, Git |

Each page gives its own install commands.

## Versions

| Tool | Version | Install from |
| --- | --- | --- |
| Python | 3.11 or later. CrewAI needs 3.11 to 3.13 | [python.org](https://www.python.org/downloads/) |
| Git | Any current release | [git-scm.com](https://git-scm.com/downloads) |
| Node.js | 20 or later | [nodejs.org](https://nodejs.org/en/download) |
| uv | Any current release | [uv](https://docs.astral.sh/uv/) |
| Rust | 1.89 or later | [rustup.rs](https://rustup.rs/) |
| Go | 1.25 or later | [go.dev](https://go.dev/dl/) |
| JDK | 25 or later | [jdk.java.net](https://jdk.java.net/) |

ContextPlay itself is version 0.1.0 everywhere: `contextplay==0.1.0` from PyPI, `contextplay@0.1.0` from npm and `contextplay` from crates.io. Cargo compiles the last one on your machine, which takes a few minutes the first time.

Windows is not a tested path. See [Windows](../reference/troubleshooting.md#windows).

## Next

- [Zero to first replay in 10 minutes](first-replay.md)
- [Start here](README.md)
