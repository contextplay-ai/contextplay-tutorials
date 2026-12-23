// Compare one context edit in prompt scope and workflow scope.
// Based on the example in the ContextPlay Node.js SDK README, with a workflow
// baseline and a digest check added.
// Synthetic tide data, a deterministic model, offline, no server or key.
import { Experiment, digest } from "contextplay";

// The release: the approved context for each step.
const release = { extract: { prefix: "" }, writer: { prefix: "Open at " } };
const experiment = new Experiment(
  release,
  // Build the request a step receives from its recipe and input.
  (step, recipe, input) => ({ prefix: recipe.prefix, input }),
  // The deterministic stand-in for a model call. It must be synchronous.
  (step, request) => request.prefix + request.input,
  // The workflow: extract runs first, then writer.
  (entry, invoke) => invoke("writer", invoke("extract", entry)),
);

// One edit: change the writer's prefix.
const edit = { step: "writer", field: "prefix", value: "Close at " };

// Prompt scope: only the writer runs, with a fixed input.
const single = experiment.run("prompt", edit, {
  snapshot: { step: "writer", inputs: "06:40" },
  compare: true,
});
console.log(single.baseline.result, "→", single.candidate.result);
console.log(single.candidate.calls.map(call => call.step));

// Workflow scope: start at the entry, so extract runs before the writer.
const full = experiment.run("workflow", edit, { entry: "06:40", compare: true });
console.log(full.baseline.result, "→", full.candidate.result);
console.log(full.candidate.calls.map(call => call.step));

// Did the writer receive the same request in both scopes?
const writer = full.candidate.calls.find(call => call.step === "writer");
const same = digest(single.candidate.calls[0].request) === digest(writer.request);
console.log("same writer request:", same);
