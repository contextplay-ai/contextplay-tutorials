# Authoring the beginner program

These rules keep `start/`, `quickstarts/`, `gallery/`, `playbook/` and `reference/` reading as one program by one hand. The scripts in `scripts/` check most of them. The rest is for the reviewer.

## Check your page

Run the static checks from the repository root before every commit. They need only Python 3 and finish in seconds.

```sh
scripts/check-beginner.sh --static
```

Then run the verify script for the pages you changed, for example `bash verify/wp2.sh`, or all of them in fast mode.

```sh
scripts/check-beginner.sh --fast
```

| Mode | What runs | Network |
| --- | --- | --- |
| `--static` | `check_style.py`, `check_links.py` and its test, `bash -n` on every verify script, compile checks for the starters | None |
| `--fast` (default) | Static checks, then every `verify/wpN.sh` with a local examples copy instead of a clone, only the LangChain track for `wp3`, no framework entries for `wp5`, and one shared planner | Installs only, unless `--offline` |
| `--full` | Static checks, then every verify script with its own defaults: real clones, all four `wp3` tracks, framework entries in `wp5` | Installs and clones |

Add `--offline` to use only warm uv, Cargo and npm caches. Name scripts to run a subset: `scripts/check-beginner.sh wp1 wp5`. CI runs `--static` and `verify/wp1.sh`.

`check_links.py` resolves every relative link, image and `#anchor`. It also checks absolute `github.com/contextplay-ai/<repo>/blob/main/...` links and handbook links against the `origin/main` ref of local checkouts next to this one, or the folders in `CONTEXTPLAY_CORE_DIR`, `CONTEXTPLAY_EXAMPLES_DIR` and `CONTEXTPLAY_DOCS_DIR`. A link into the page's own repository is checked in the working tree. A checkout without `origin/main` is checked in its working tree with a `WARN` line. It never fetches a URL, so run `git fetch` in those checkouts first.

`check_style.py` skips fenced code blocks and inline code. It enforces the voice rules, the marker spelling, fences, headings, whitespace, the word limits and the SVG rules below.

## Voice: write what ran

- Open with a concrete question or a small scene from the fixture. "A visitor asks when Orbit opens. Can you try 'Today:' without running the researcher?"
- Use second person and the imperative. Short sentences, one idea each, present tense.
- State what executed and what did not. Name the scope every time a result is shown.
- Say what a check proves and what it does not prove.
- Give the reassurance once per page, near the top: synthetic data, offline, no server, no model key.
- Use questions as headings where they are the reader's real question.

Do not write any of these, in prose or headings:

- Hype words: `powerful`, `seamless`, `effortless`, `magic`, `blazing`, `revolutionary`, `supercharge`, `unlock`, `game-changing`.
- Filler: `simply`, `just`, `obviously`, `easy`. The template heading "What you just saw" is the one exception.
- Em dashes, emojis, exclamation marks outside fixture strings, GitHub alert blocks such as `> [!NOTE]`.
- Promises about production capacity, model quality or security. The launcher guard is process separation, not an OS sandbox.
- Any claim that observation enables replay. Observation records metadata. Replay needs approved inputs and a reconstructable call.
- Invented features, UI labels, flags, outputs, fixtures or people.

Write "ContextPlay" in prose. Framework names are Plain Python, LangGraph, LangChain, Deep Agents, Google ADK, CrewAI, Node.js, Go and Java.

## Vocabulary

Use these terms exactly, define each on first use, and link it to its [glossary](reference/glossary.md) anchor.

| Term | Meaning | Do not substitute |
| --- | --- | --- |
| context | The text a model call receives | "prompt" as a catch-all |
| edit | One change to one field of one step | tweak, patch |
| draft, release | The value being tried; the approved value, fixed during an experiment | new version, prod |
| baseline, candidate | The arm with the release; the arm with the draft | control, variant |
| arm | One side of a comparison | run |
| scope | How much of the workflow executes: prompt or workflow | mode, except the CLI flag `--mode` |
| replay | Run again with the edit applied | rerun, retry |
| observation | Recorded metadata about calls, never their text | logging, trace capture |
| handoff, saved input | The value one step passes on; a recorded input that can be verified and reused | payload, cache |
| digest | SHA-256 of a request or release | hash, except once as a gloss |
| planner, profile, budget | The Rust binary that authorizes a plan; the YAML that registers a chain; the maximum inferences | engine, config, limit |

## Page shape

- Hubs (`README.md` in each program folder) open with the lockup block from this repository's README, paths adjusted to depth, and end with the licence line. Leaf pages open with `# Title` and one metadata line: `**Beginner** · 10 minutes · Python 3.11+ · offline`.
- One H1 in sentence case. Numbered H2 for procedures. Nothing deeper than H3.
- Leaf pages end with a "Next" section of two or three links.
- Prose word limits, not counting code blocks, tables, HTML and URLs: 900 for quickstarts and plays, 600 for start pages other than the hub.
- The nine quickstarts share the headings in [Quickstart template](#quickstart-template). Do not rename them.
- Tables for choices and expected results. Right-align numeric columns. Use ` · ` in link rows and metadata.
- Bold only for expected output strings in prose and UI labels. Code font for commands, files, fields and flags.
- Allowed bold lead-ins: **Check**, **If it does not match**, **Limit**, and the unverified marker **Not verified here.**

## Quickstart template

Every quickstart uses these headings in this order, so a reader who did one can skim another. This table is for authors. The reader hub shows only the five steps.

| Order | Heading | What it gives the reader |
| ---: | --- | --- |
| 1 | `# <Framework> quickstart` | Metadata line and a one-sentence scene from the example story |
| 2 | `## What you will see` | The exact strings to expect |
| 3 | `## Before you begin` | Versions, the clone, one environment command block and, on the six Python pages, the planner install with its build time |
| 4 | `## 1. Run it unchanged` | The example's own answer. The six Python pages run `chain.py`, the file they replay later, and give `team.py` one sentence with a gallery link |
| 5 | `## 2. Observe the same file` | The same answer plus a summary of calls |
| 6 | `## 3. Change the context for one call` | Baseline and candidate in prompt scope |
| 7 | `## 4. Run the full workflow` | The same edit in workflow scope |
| 8 | `## What you just saw` | Steps and inferences per arm, one paragraph on `root`, `extract` and `writer`, and the digest check |
| 9 | `## Add this to your own app` | The one hook for the framework, run once with its output |
| 10 | `## If something went wrong` | The three most likely failures |
| 11 | `## Next` | The playbook first, then the gallery, then the matching lab, labelled as needing a core checkout. Node.js, Go and Java have no lab and link sibling quickstarts instead |

Node.js replaces steps 1 and 2 with the plain-function `Experiment`. Go and Java replace steps 3 and 4 with "What observation gives you" and "Where editing happens".

## Command blocks

- Fence languages: `sh` for commands, `text` for output, then `json`, `yaml`, `python` or `js`. Never an unlabeled fence.
- No `$` prompt. One command per line. Comments on their own line.
- Say which directory to run from in the sentence before the block.
- Use explicit interpreter paths such as `.venv-demo/bin/python`. Use `python3 -m venv` with `python -m pip`, or `uv venv` with `uv pip install --python PATH`. Never `pip` inside a uv environment.
- Pin versions as the repositories do: `contextplay==0.1.0`, `contextplay@0.1.0`, `--version 0.1.0`, framework pins from each track's `requirements.txt`.
- Trim output to the lines that matter. Show run IDs as `<run id>`. Never print a digest value in prose: say "the two `answer_request` values match".

## Verified or marked

Every command block is run by its owner's `verify/wpN.sh` and its output checked with `grep -F`, or it sits directly under this marker:

```text
**Not verified here.** One sentence on what was not run and why.
```

The rule for marking is about the verify script, not about the page. Mark a block when the script, run with its own defaults, does not execute that exact command for real. Do not mark a block the script does run.

The clone blocks show the rule at work. No clone block carries a marker:

| Page | What its verify script does with `git clone` | Marked |
| --- | --- | --- |
| The six Python quickstarts | `wp2.sh` and `wp3.sh` run the clone for real (`CONTEXTPLAY_VERIFY_CLONE=1` is the default) | No |
| `quickstarts/go.md` | Runs `git clone --recurse-submodules` unless a populated core is supplied | No |
| `quickstarts/java.md` | Nothing on the page runs end to end without JDK 25, so one page-level marker under the capability line covers every block | Once, for the page |
| `playbook/README.md` | `wp6.sh` runs the clone for real (`CONTEXTPLAY_VERIFY_CLONE=1` is the default) | No |
| `start/first-replay.md` | `wp1.sh` does not clone. It copies the files from the working tree, because `start/` is on `main` only after this branch merges | No, as an exception. Run the clone once from `main` after the merge, as [Publish order](#publish-order) requires |

Prefer making the script run the command over keeping a marker. When a whole page cannot run on the test machine, use one marker at the top instead of one per block.

Write the marker sentence about the command, not about the machine that ran the check. A reader takes "this host" to mean their own computer. Write "The test machine has JDK 21", or "No browser session was run", never "This host used a local copy". `--fast` mode copies instead of cloning for speed; markers follow the script defaults, which is what `--full` runs. When you change a verify script to run a block for real, remove its marker in the same commit.

Use `SKIP` in a verify script only for a missing toolchain, and mark the block on the page.

## Verify scripts

Each `verify/wpN.sh` uses `set -euo pipefail`, writes only under `${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}`, finds checkouts through `CONTEXTPLAY_TUTORIALS_DIR`, `CONTEXTPLAY_EXAMPLES_DIR` and `CONTEXTPLAY_CORE_DIR`, runs commands in page order, prints one `PASS`, `FAIL` or `SKIP <reason>` line per command, and exits non-zero on any `FAIL`. A core copy with the examples mounted is built like this, outside any checkout:

```sh
cp -r ../contextplay "$WORK/core"
rm -rf "$WORK/core/examples"
cp -r ../contextplay-examples "$WORK/core/examples"
```

## Links

- Inside this repository: relative links. Other packages' pages may link only to the anchors in the glossary, troubleshooting and start pages, which their owners keep stable.
- Other repositories: `https://github.com/contextplay-ai/<repo>/blob/main/<path>`. Handbook: `https://contextplay-ai.github.io/contextplay/docs/handbook/<page>.html`.
- Link text names the destination or the action, never "here" or a bare URL.

### Publish order

Absolute links say `blob/main`, so the target must be on `main` before the page that links to it is published. Pages in `contextplay-docs` and the other repositories that link into this program follow this order:

1. Merge this repository's branch first.
2. Check the other repository's page against `main` of this repository. For the handbook entry page:

   ```sh
   git fetch origin
   python3 scripts/check_links.py ../contextplay-docs/start-here.md
   ```

3. Merge the other repository's branch only when that check passes. Say so in both pull request descriptions.

A run on this repository's own pages checks `contextplay-tutorials` links in the working tree, because those pages reach `main` together. Add `--tutorials-ref origin/main` to check them against `main` too.

## Data and safety

- Synthetic fixtures only: Orbit in Hall B at 10:30, North Pier low tide at 06:40 and 17:25, parcel P-104 glass jars, Cedar Parts GX-42 kits, release notes v2.1, the slides title.
- Offline by default. Network only for installs and clones, said once per page.
- No secrets, tokens, real endpoints or email addresses. Loopback only for servers: `127.0.0.1:8417`.

## Diagrams

Model new SVGs on `brand/replay-paths.svg`. Hand-written, under 6 KB, `viewBox="0 0 800 H"`, `role="img"` with `<title>` and `<desc>`, a Paper card with `rx="16"`, system fonts. Colours: Paper `#faf9f6`, Ink `#252033`, Violet `#5137a4`, Lilac `#b5a0ee`, Mist `#f0eafb`, White, Muted `#605970`, Rule `#ded7e7`. No gradients, filters, animation, scripts, raster images or Mermaid. Never show state by colour alone: a skipped step also says "Skipped". Violet fill marks the selected or executed call; any other Violet node carries a state word such as "Decision" or "Metadata only". One image per page, with alt text that states what it shows.

Diagrams render at about 400 px wide on a phone, half their 800-unit size. Keep notes at 16 px or more and labels at 18 px, keep notes to one short line, and leave at least 26 units between any node and the card edge. A title or alt text that says "every" must be true of every page that shows the image.

## Files

UTF-8, LF, final newline, no trailing spaces. Do not edit `labs/`, `tutorial.py`, `config.yaml`, `core.ref` or `scripts/check.sh` from a program change.
