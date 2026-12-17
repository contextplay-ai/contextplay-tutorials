"""Try one edit on one call, then on the whole workflow. Synthetic data, offline, no model key."""

from __future__ import annotations

from contextplay import Edit, Experiment, digest

# The approved context. Only the answer step has wording to change.
RELEASE = {"research": {"prefix": ""}, "answer": {"prefix": "Visitor information: "}}
CATALOG = {"Orbit": "Orbit opens at 10:30 in Hall B."}


def render(step, recipe, text):
    """Build the request a model call would receive."""
    return {"prefix": recipe["prefix"], "text": text}


def infer(step, request):
    """Stand in for a model. Research reads the catalog. Answer adds the prefix."""
    if step == "research":
        return CATALOG[request["text"]]
    return request["prefix"] + request["text"]


def workflow(entry, invoke):
    """Research the exhibit, then hand the fact to the answer step."""
    fact = invoke("research", entry)
    return invoke("answer", fact)


def main() -> None:
    """Run the same edit in prompt scope and workflow scope and print both arms."""
    experiment = Experiment(RELEASE, render, infer, workflow)
    edit = Edit("answer", "prefix", "Today: ")
    prompt = experiment.run(
        "prompt", edit, snapshot={"step": "answer", "inputs": CATALOG["Orbit"]}, compare=True,
    )
    full = experiment.run("workflow", edit, entry="Orbit", compare=True)

    print(f"{'Scope':<10}{'Arm':<11}{'Steps':<18}Answer")
    for scope, arms in (("prompt", prompt), ("workflow", full)):
        for arm in ("baseline", "candidate"):
            steps = ", ".join(call["step"] for call in arms[arm]["calls"])
            print(f"{scope:<10}{arm:<11}{steps:<18}{arms[arm]['result']}")

    def answer_request(arms, arm):
        return digest(arms[arm]["calls"][-1]["request"])

    same = all(answer_request(prompt, arm) == answer_request(full, arm) for arm in ("baseline", "candidate"))
    print()
    print(f"Answer request matches across scopes: {'yes' if same else 'no'}")
    print(f"Release unchanged: {'yes' if experiment.release == RELEASE else 'no'}")


if __name__ == "__main__":
    main()
