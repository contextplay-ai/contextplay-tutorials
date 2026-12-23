# Node.js quickstart

**Beginner** · 5 minutes · Node.js 20 or later, an Anthropic key · needs network

A visitor asks your museum help desk, "When does Orbit open?" You want the answer to start with "Today:", so you try one more sentence in the instruction and read the old and the new answer side by side.

No key yet? [Try the edit in your browser](https://contextplay-ai.github.io/contextplay/docs/). There is nothing to install.

## 1. Set up

In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
mkdir museum-node
cd museum-node
npm init -y
npm install contextplay@0.1.0 @anthropic-ai/sdk@1.25.0
export ANTHROPIC_API_KEY="paste-your-key-here"
```

This page uses Claude. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `ask.mjs`

```js
import { json } from "node:stream/consumers";

import Anthropic from "@anthropic-ai/sdk";

const client = new Anthropic();
const request = await json(process.stdin);
const reply = await client.messages.create({
  model: process.env.MODEL ?? "claude-opus-5-6",
  max_tokens: 16000,
  ...request,
});
console.log(JSON.stringify(reply.content));
```

It sends one request to Claude and prints the reply. ContextPlay calls your functions one after the other and refuses promises, so your app starts this script for each model call and waits for it.

## 3. Save this as `simple-prompt.mjs`

```js
import { execFileSync } from "node:child_process";

import { Experiment } from "contextplay";

const INSTRUCTION =
  "You run a museum help desk. Orbit opens at 10:30 in Hall B. Reply in one sentence.";
const RELEASE = { reply: { instruction: INSTRUCTION } };

function render(step, recipe, inputs) {
  return { system: recipe.instruction, messages: [{ role: "user", content: inputs }] };
}

function infer(step, request) {
  const input = JSON.stringify(request);
  const reply = execFileSync(process.execPath, ["ask.mjs"], { input, encoding: "utf8" });
  return JSON.parse(reply).find((block) => block.type === "text").text;
}

function workflow(question, invoke) {
  return invoke("reply", question);
}

const experiment = new Experiment(RELEASE, render, infer, workflow);
const question = "When does Orbit open?";
const first = experiment.run("workflow", undefined, { entry: question }).candidate;
console.log("app       ", first.result);

const value = INSTRUCTION + " Start with 'Today:'.";
const edit = { step: "reply", field: "instruction", value };
const saved = first.calls[0];
const arms = experiment.run("prompt", edit, { snapshot: saved, compare: true });
for (const [arm, run] of Object.entries(arms)) {
  console.log(arm.padEnd(10), run.result);
}
```

`RELEASE` holds the text you may edit. `render` builds a request from it and `infer` hands the request to `ask.mjs`. In `workflow`, `invoke` stands where the model call would be, so ContextPlay can save that call. A single run is always named `candidate`, even without an edit.

## 4. Run it

Use the same folder and terminal. One run makes three short model calls, billed to your key.

```sh
node simple-prompt.mjs
```

```text
app        Orbit opens at 10:30 in Hall B.
baseline   Orbit opens at 10:30 in Hall B.
candidate  Today: Orbit opens at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ. **Check** that only `candidate` starts with `Today:`.

**If it does not match.** `Could not resolve authentication method` means the key is not set in this terminal: run the `export` line again. `Cannot find package 'contextplay'` means the packages are not in this folder. See [Node cannot find contextplay](../reference/troubleshooting.md#node-cannot-find-contextplay).

## What you just saw

Each line is one model call. `app` is your app's own run. Then ContextPlay asked the model the saved question twice more, without running the app again: once with the instruction you have today, the [`baseline`](../reference/glossary.md#baseline), and once with your [edit](../reference/glossary.md#edit), the [`candidate`](../reference/glossary.md#candidate). Repeating one saved call like this is called [prompt scope](../reference/glossary.md#prompt-scope).

The instruction is the only difference between the last two requests. To keep the edit, copy the new sentence into `INSTRUCTION` and put your next idea in `value`. ContextPlay never changes your file.

**Limit.** A live model can word the same answer differently each time. Run the comparison a few times before you decide.

## Next

- [Five Node.js examples, step by step](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node.html). This was the first. The others add your documents, tools and a team of agents.
- [Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html)
- [Node.js SDK README](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md) covers TypeScript.
