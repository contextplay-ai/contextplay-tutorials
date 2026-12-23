# What next

**Reference** · 5 questions · 3 minutes

You ran one edit in both scopes and read the report. Pick the question you have now.

| Your next question | Start here | You need |
| --- | --- | --- |
| How do I do this with my framework? | [Example gallery](../gallery/README.md) | An Anthropic or OpenAI key |
| How do I add it to the app I have? | [Your own app](#your-own-app) | Your app and the SDK |
| How does this look in a browser? | [The Studio](#the-studio) | Rust 1.89 or later, Python 3.11 or later |
| How does an edit become the release? | [Review and release](#review-and-release) | The same as the Studio |
| Can my team share the results? | [A team service](#a-team-service) | A PostgreSQL database |

## Your own app

[Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html) starts from a small app and makes four changes, one at a time. A table at its end says what each part of your own code becomes.

If you do not know yet which call writes the words you want to change, do [play 1](../playbook/01-find-the-call.md) of the playbook. It shows how to print what each call was told and what it answered.

**Limit.** Go and Java apps can record their calls. They cannot edit and replay them.

## The Studio

The Studio is a local web page that comes with the `contextplay` command. You pick a call, type an edit and read both answers, without writing code. Three pages take you through it:

1. [Take it to Studio](../playbook/06-studio.md) compares one edit on a slide title.
2. [Tour Studio](https://contextplay-ai.github.io/contextplay/docs/handbook/studio.html) shows the same page step by step, with a picture for each step.
3. [Open the museum workflows in Studio](https://contextplay-ai.github.io/contextplay/docs/handbook/studio-museum.html) runs documents, tools and a team of agents.

The Studio adds two scopes between prompt and workflow. Agent scope runs the selected call with the rest of its agent. Downstream scope also runs the calls that use its answer. The picture shows how many calls each scope makes in the sample workflow named Research assistant.

![A ladder of four scopes for the Research assistant example: prompt runs one call per arm, agent two, downstream four and workflow eight.](../brand/scope-ladder.svg)

**Limit.** The models in these sample workflows are scripted. They show what an edit reaches, not how a real model would answer.

## Review and release

A good candidate is not a [release](glossary.md#release) yet. First write down what you compared and why, as [play 5](../playbook/05-decide.md) does. Then test the edit on more than one question, and keep some questions back for a final check.

- [Register your own workflow](https://contextplay-ai.github.io/contextplay/docs/handbook/platform-workflows.html) does this in the Studio: test questions, a review and a release.
- [Evaluate an edit from the command line](https://contextplay-ai.github.io/contextplay/docs/handbook/cli-evaluate.html) and [Release and roll back from the command line](https://contextplay-ai.github.io/contextplay/docs/handbook/cli-release.html) do it in the terminal.

**Limit.** ContextPlay checks what you ask it to check. Whether the questions are the right ones is your decision.

## A team service

[Run a shared team service on one machine](https://contextplay-ai.github.io/contextplay/docs/handbook/team-service.html) shares one Studio between several people, with a token for each of them. Your apps can [send observations to it](https://contextplay-ai.github.io/contextplay/docs/handbook/send-observations.html).

**Limit.** The team service is a pilot. Test it with synthetic data before you put anything else on it.

## Next

[Playbook](../playbook/README.md) · [Glossary](glossary.md) · [FAQ](faq.md)
