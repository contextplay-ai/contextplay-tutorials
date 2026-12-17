# Node.js quickstart

**Beginner** · 10 minutes · Node.js 20+ · offline

A tide board writer prints **Open at 06:40**. You want it to say **Close at 06:40**. Can you try that wording on the writer alone, then with the extract step in front of it, without changing the functions?

Everything on this page runs on your machine with synthetic data and a deterministic model. No server, account or model key. Only `npm install` uses the network.

Run: yes. Edit and replay locally: yes, with plain functions. Observe: not covered on this page. Framework adapters: none. The Node.js SDK has no LangGraph or LangChain adapter, so you pass your own functions.

## What you will see

| Check | Expected result |
| --- | --- |
| Baseline and candidate, prompt scope | Open at 06:40 → Close at 06:40 |
| Steps in prompt scope | [ 'writer' ] |
| Baseline and candidate, workflow scope | Open at 06:40 → Close at 06:40 |
| Steps in workflow scope | [ 'extract', 'writer' ] |
| Digest check | same writer request: true |

## Before you begin

Use Node.js 20 or later. Check the [version table](../start/before-you-begin.md#versions) for the other pages. You do not need the core or examples repository for this page.

## 1. Install the SDK

Make a new empty directory next to your tutorials checkout and run these commands inside it. The copy command assumes the tutorials checkout is at `../contextplay-tutorials`; adjust that path if yours differs.

```sh
npm install contextplay@0.1.0
cp ../contextplay-tutorials/quickstarts/starters/experiment.mjs .
```

`npm install` adds one package, `contextplay`, with no dependencies of its own. The starter is the example from the [Node.js SDK README](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md) with comments, a workflow baseline and a digest check added. Keep the `.mjs` extension so Node.js loads it as an ES module.

## 2. Read the plain-function experiment

Open [experiment.mjs](starters/experiment.mjs). An `Experiment` takes four things.

| Argument | In the starter | What it is |
| --- | --- | --- |
| Release | `{ extract: { prefix: "" }, writer: { prefix: "Open at " } }` | The approved [context](../reference/glossary.md#context) for each step |
| Render | `(step, recipe, input) => ({ prefix: recipe.prefix, input })` | Builds the request a step receives |
| Infer | `(step, request) => request.prefix + request.input` | A deterministic stand-in for the model call |
| Workflow | `invoke("writer", invoke("extract", entry))` | The order steps run in: extract, then writer |

The [edit](../reference/glossary.md#edit) changes one field of one step: `{ step: "writer", field: "prefix", value: "Close at " }`. In the Python pages the same idea is called a [binding](../reference/glossary.md#binding): the named place where one call reads its context. The [release](../reference/glossary.md#release) itself does not change.

## 3. Change the context for one call

The first `experiment.run` uses [prompt scope](../reference/glossary.md#prompt-scope). It runs only the writer with a fixed input, `06:40`, and `compare: true` asks for both arms. Run the starter from the same directory.

```sh
node experiment.mjs
```

```text
Open at 06:40 → Close at 06:40
[ 'writer' ]
Open at 06:40 → Close at 06:40
[ 'extract', 'writer' ]
same writer request: true
```

The first line is the [baseline](../reference/glossary.md#baseline) result, then the [candidate](../reference/glossary.md#candidate) result. The second line lists the steps the candidate called: only `writer`. Extract did not run.

## 4. Run the full workflow

The second `experiment.run` uses [workflow scope](../reference/glossary.md#workflow-scope). It starts at the workflow entry with `06:40`, so extract runs first and passes its result to the writer. Lines three and four show both arms and both steps. There is no `root` step here: the workflow function is not recorded as a call.

## What you just saw

| Scope | Steps per arm | Inferences per arm | Arms returned |
| --- | --- | ---: | --- |
| Prompt | writer | 1 | baseline, candidate |
| Workflow | extract → writer | 2 | baseline, candidate |

An [inference](../reference/glossary.md#inference) is one model call, here one call to the `infer` function. The last line compares the [digest](../reference/glossary.md#digest) of the writer's request in the two candidate arms. Extract passes `06:40` through unchanged, so the writer received the same request in both scopes. Each arm also carries `revision`, the digest of the context it used, so baseline and candidate differ there.

**Limit.** A matching digest shows the writer received the same request. It says nothing about model quality.

## Add this to your own app

Wrap your own functions the same way: a release object keyed by step, a `render` function, an `infer` function that calls your model, and a `workflow` function that calls `invoke` for each step. Keep side effects such as sending messages staged while you compare candidates. Copy [experiment.mjs](starters/experiment.mjs) as the starting point and read the [Node.js SDK README](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md) for TypeScript setup.

**Limit.** `render`, `infer` and `workflow` must be synchronous. The SDK rejects asynchronous callbacks: an `async` `infer` fails with `infer must be a synchronous callback`. Most Node.js model clients are asynchronous, so this page fits a recorded or deterministic stand-in, not a live client call.

## If something went wrong

| Symptom | Cause and fix |
| --- | --- |
| `Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'contextplay'` | The script is not in the directory where you ran `npm install`. See [Node cannot find contextplay](../reference/troubleshooting.md#node-cannot-find-contextplay). |
| `unknown step or field` | The edit names a step or field that is not in the release. Check the spelling of `step` and `field`. |
| `prompt invocation inputs required` | A prompt-scope run needs `snapshot: { step, inputs }`. Workflow scope needs `entry` instead. |

On Windows, see [Windows](../reference/troubleshooting.md#windows).

## Next

- [Playbook](../playbook/README.md) for a repeatable procedure on a real change.
- [Example gallery](../gallery/README.md) for the Node.js row and the streaming examples.
- [Pick another framework](README.md).
