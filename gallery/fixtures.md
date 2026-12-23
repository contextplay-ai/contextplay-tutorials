# Fixture map

**Reference** · six stories · read as needed

One page talks about Orbit opening at 10:30. The next one opens a survey gate at North Pier. Are these the same example? No. ContextPlay uses six synthetic stories, and each repository picks the one that fits its lesson. This page tells you which story you are looking at and where else it appears.

All six stories are synthetic. No real people, customers or services are involved. The files named on this page run without a model key. The [quickstarts](../quickstarts/README.md) and the [example gallery](README.md) tell the museum story on a real model, with your own key.

## The six stories at a glance

| Story | Synthetic facts | What you will see | Runnable | Offline files |
| --- | --- | --- | --- | ---: |
| [Museum](#museum) | Orbit opens at 10:30 in Hall B | Visitor information: Orbit opens at 10:30 in Hall B. | Yes | 38 |
| [Tide board](#tide-board) | North Pier low tide at 06:40, or 17:25 | Open the survey gate at 06:40. | Yes | 13 |
| [Parcel](#parcel) | Parcel P-104, glass laboratory jars, Dock 7 | P-104 \| DISPATCH TO Dock 7 | Yes | 4 |
| [Inventory](#inventory) | Cedar Parts has 7 GX-42 kits and ships Thursday | Dispatch note: Reserve two Gasket kit GX-42 units. | Yes | 8 |
| [Release notes](#release-notes) | v2.1, offline mode, section 2.1 | v2.1 works offline. | No, illustration only | 0 |
| [Studio slides and research](#studio-slides-and-research) | A slide title, a research query | Keyboard shortcuts for beginners. | In the Studio and CLI | 0 |

The counts come from [catalog.yaml](catalog.yaml), which tags every [offline file](offline-files.md) with its story.

## Two sets of 24

The examples repository has "24 independent scripts" and "24 instrumented examples". They are different files.

- The 24 standalone scripts live in `<track>/standalone/`. They use the tide board, parcel and inventory stories, and none of them imports ContextPlay.
- The 24 museum lessons live directly in `<track>/`. All of them use the museum story and emit events through the SDK.

Both sets use the same four lesson names, `prompt`, `chain`, `tools` and `team`, so a name alone does not tell you which set you are in. Check the folder.

## Museum

A visitor asks when Orbit opens. A researcher reads the exhibit catalog, a writer answers, and the team lesson stages one message in memory. The released writer starts with `Visitor information: `. The usual draft starts with `Today: `.

Where it appears:

- [tutorial.py](../tutorial.py) and the six [framework labs](../README.md#2-follow-a-framework-lab) in this repository, and the [first replay](../start/first-replay.md).
- The [quickstarts](../quickstarts/README.md), the [example gallery](README.md) and plays 1 to 5 of the [playbook](../playbook/README.md). They call a real model, so the wording varies.
- The 24 museum lessons and [python/quickstart.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/quickstart.py) in the examples repository.
- The [Go](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/README.md) and [Java](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/README.md) observation lessons, which print **Today: Orbit opens at 10:30 in Hall B.**
- The [streaming examples](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/README.md), as a museum assistant that emits a text part and a proposed tool call.

## Tide board

A tide board says North Pier low tide is at 06:40. The survey team used to open the gate at low tide. Now they want to close it.

Where it appears:

- The 12 standalone scripts for LangGraph, LangChain and Deep Agents. The `team.py` files print **Field dispatch for North Pier: low tide at 06:40.**
- Their replay profiles, where the draft is `Close the survey gate`. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay.md) also uses 17:25 and the draft `Inspect the gate`.
- The [Node.js SDK example](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md), which keeps only the time and the verbs: **Open at 06:40** becomes **Close at 06:40**.

## Parcel

A shipping label for parcel P-104 holds glass laboratory jars bound for Dock 7.

Where it appears: the four [Plain Python standalone scripts](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/README.md), which use only the standard library. Their replay profile changes `FRAGILE` to `HANDLE GENTLY`.

## Inventory

Gasket kit GX-42 is needed Friday. A researcher looks up the supplier: Cedar Parts has 7 GX-42 kits and ships Thursday. A writer turns that into a purchasing note.

Where it appears: the eight standalone scripts for [Google ADK](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/README.md) and [CrewAI](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/README.md). Their folder READMEs call these "repair shop workflows". The replay guide calls the same story an "inventory dispatch". Their replay profiles change `Dispatch note` to `Priority dispatch`.

## Release notes

A release summary says a feature works offline. Does it work on mobile? The baseline answer is **v2.1 works offline.** With a writer instruction to name the platform and cite the release note, prompt replay with the saved note gives **Offline mode on desktop. [§2.1]**. Full workflow replay retrieves an updated note and gives **Offline mode on desktop and mobile. [§2.1]**

Where it appears: the opening of the [core README](https://github.com/contextplay-ai/contextplay/blob/main/README.md) and the illustrations on the ContextPlay.ai site. There is no runnable file for this story. Use the museum or tide board story to try the same idea.

## Studio slides and research

The local Studio ships two synthetic workflows. Slides Studio compares a slide title with the shorter **Keyboard shortcuts for beginners.** The Research assistant answers a query from a synthetic catalog with topics such as battery storage.

Where it appears: the [core README](https://github.com/contextplay-ai/contextplay/blob/main/README.md), the slide fixture [sdk/fixtures/slides.json](https://github.com/contextplay-ai/contextplay/blob/main/sdk/fixtures/slides.json), the [research workflow manifest](https://github.com/contextplay-ai/contextplay/blob/main/workflows/research.yaml), and [Take it to the Studio](../playbook/06-studio.md). These run inside the Studio and the `contextplay` CLI, not as single files, so the list of offline files leaves them out.

## Next

- [Offline example files](offline-files.md) lists every file with its rating and expected output.
- [Pick your framework](../quickstarts/README.md) runs the museum story on a real model.
- [Glossary](../reference/glossary.md) defines track, lesson and scope.
