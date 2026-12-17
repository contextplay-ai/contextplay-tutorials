# Decision record template

**Beginner** · 5 minutes · copy and fill · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

One page per draft, written after [play 5](05-decide.md). Every line comes from a report field or from a command you ran. If a line has no source, leave it blank rather than guess.

## Where each field comes from

| Record line | Source | Play |
| --- | --- | ---: |
| Binding | `binding` in a replay report | 2 |
| Release value | `base` in the replay profile, for example `replay.yaml` | 1 |
| Draft value | `--edit`, or `draft` in the replay profile | 2 |
| Release digest | `release` in a replay report, compared across scopes in the play 5 summary | 2, 5 |
| Draft digest | `draft` in a replay report, compared across scopes in the play 5 summary | 2, 5 |
| Observe summary | the `ContextPlay <framework> · complete · ...` line | 1 |
| Result, trace, inferences | `arms.<arm>.result`, `arms.<arm>.trace`, `arms.<arm>.inferences` | 2, 3 |
| Budget | `budget` in a replay report | 2, 3 |
| Request match | `arms.<arm>.writer_request_sha256`, compared across scopes | 3 |
| Target visited | `arms.<arm>.target`, `visited` or `skipped`, the last column of the play 5 summary | 5 |
| Saved input receipt used | `saved_sha256` from the save report, yes or no | 4 |

Write digests as "match" or "differ". Do not paste the hex values into the record.

## Template

Copy this block into a new Markdown file.

```markdown
# Decision: <one-line summary of the change>

Date: <YYYY-MM-DD> · Author: <name> · Outcome: <keep | revise | drop>

## Target

- Workflow file: <path>
- Binding and field: <binding>, <field>
- Why this call: <observe summary line and entry order>
- Release value: <current text>
- Draft value: <draft text>

## Prompt scope

| Arm | Result | Trace | Inferences |
| --- | --- | --- | ---: |
| Baseline | <arms.baseline.result> | <arms.baseline.trace> | <n> |
| Candidate | <arms.candidate.result> | <arms.candidate.trace> | <n> |

Budget: <budget> · Target: <visited | skipped>

## Workflow scope

| Arm | Result | Trace | Inferences |
| --- | --- | --- | ---: |
| Baseline | <arms.baseline.result> | <arms.baseline.trace> | <n> |
| Candidate | <arms.candidate.result> | <arms.candidate.trace> | <n> |

Budget: <budget> · Target: <visited | skipped>

## Across scopes

- Same draft digest: <match | differ>
- Same release compared: <match | differ>
- Baseline request: <match | differ>
- Candidate request: <match | differ>

## Other inputs

| Input | Scope | Candidate result | Candidate request across scopes |
| --- | --- | --- | --- |
| <input> | <prompt | workflow> | <result> | <match | differ> |

Saved input used: <yes | no> · Receipt checked: <yes | no>

## Decision

<keep | revise | drop>, because <one sentence that cites the rows above>.

Next draft, if revising: <text>
Handed to, if keeping: <reviewer or team>

## Limits

This record shows what ran on synthetic, offline fixtures. It says nothing about model quality, production behaviour or cost.

## Clean-up

Reports and saved inputs deleted: <yes | no>
```

## A filled example

The tide fixture after plays 1 to 4.

```markdown
# Decision: the writer says close instead of open

Date: <YYYY-MM-DD> · Author: <name> · Outcome: keep

## Target

- Workflow file: langgraph/standalone/chain.py
- Binding and field: langgraph/writer, instruction
- Why this call: graph=1, model=2; the second model entry writes the answer
- Release value: Open the survey gate
- Draft value: Close the survey gate

## Prompt scope

| Arm | Result | Trace | Inferences |
| --- | --- | --- | ---: |
| Baseline | Open the survey gate at 06:40. | writer | 1 |
| Candidate | Close the survey gate at 06:40. | writer | 1 |

Budget: 2 · Target: visited

## Workflow scope

| Arm | Result | Trace | Inferences |
| --- | --- | --- | ---: |
| Baseline | Open the survey gate at 06:40. | root, extract, writer | 2 |
| Candidate | Close the survey gate at 06:40. | root, extract, writer | 2 |

Budget: 4 · Target: visited

## Across scopes

- Same draft digest: match
- Same release compared: match
- Baseline request: match
- Candidate request: match

## Other inputs

| Input | Scope | Candidate result | Candidate request across scopes |
| --- | --- | --- | --- |
| 17:25 with the draft Inspect the gate | prompt and workflow | Inspect the gate at 17:25. | match |

Saved input used: yes · Receipt checked: yes

## Decision

keep, because the candidate says close in both scopes and reaches the writer with the same request.

Handed to: <reviewer or team>

## Limits

This record shows what ran on synthetic, offline fixtures. It says nothing about model quality, production behaviour or cost.

## Clean-up

Reports and saved inputs deleted: yes
```

## Next

[Play 5: Decide](05-decide.md) · [Play 6: Take it to the Studio](06-studio.md) · [Playbook](README.md)
