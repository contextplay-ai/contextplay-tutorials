# Go quickstart

**Beginner** · 10 minutes · Go 1.25 or later, Git, an Anthropic key · needs network

Your museum's help desk is written in Go and asks Claude a question for every visitor. You want a record of each call: what ran, how long it took and how it ended. Visitors' questions and Claude's answers must stay out of it.

Recording calls without their text is called [observation](../reference/glossary.md#observation).

**Limit.** The Go client observes. It cannot change an instruction and compare the two answers. The [Plain Python](python.md) and [Node.js](node.md) quickstarts do that.

## 1. Set up

The Go client is not published as a module, so you clone the ContextPlay repository next to your project. In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
git clone --depth 1 https://github.com/contextplay-ai/contextplay.git
mkdir museum-go
cd museum-go
go mod init museum
go mod edit -replace contextplay.dev/sdk/go-client=../contextplay/sdk/go-client
go get contextplay.dev/sdk/go-client github.com/anthropics/anthropic-sdk-go/v2@v2.25.0
export ANTHROPIC_API_KEY="paste-your-key-here"
```

The `-replace` line tells Go to take the client from your clone. If `go get` prints `requires go >= 1.25`, your Go is older: install a newer one from [go.dev](https://go.dev/dl/). [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `main.go`

```go
// One Claude call in an observed function. Prints the answer, then what ContextPlay recorded.
package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"log"
	"math/rand/v2"

	contextplay "contextplay.dev/sdk/go-client"
	"github.com/anthropics/anthropic-sdk-go/v2"
)

const instruction = "You run a museum help desk. " +
	"Orbit opens at 10:30 in Hall B. Reply in one sentence."

func askClaude(ctx context.Context, question string) (string, error) {
	client := anthropic.NewClient()
	reply, err := client.Messages.New(ctx, anthropic.MessageNewParams{
		Model:     "claude-opus-5-6",
		MaxTokens: 16000,
		System:    []anthropic.TextBlockParam{{Text: instruction}},
		Messages: []anthropic.MessageParam{
			anthropic.NewUserMessage(anthropic.NewTextBlock(question)),
		},
	})
	if err != nil {
		return "", err
	}
	answer := ""
	for _, block := range reply.Content {
		if text, ok := block.AsAny().(anthropic.TextBlock); ok {
			answer += text.Text
		}
	}
	return answer, nil
}

func main() {
	name := fmt.Sprintf("museum-%d", rand.Uint64())
	run, err := contextplay.NewObservationRun(name, contextplay.ObservationLimits{})
	if err != nil {
		log.Fatal(err)
	}

	ctx := run.Context(context.Background())
	answer, err := contextplay.Observe(ctx, contextplay.ObservationModel, "answer",
		func(ctx context.Context) (string, error) {
			return askClaude(ctx, "When does Orbit open?")
		})
	if err != nil {
		answer = "The call failed: " + err.Error()
	}
	fmt.Println(answer)

	events, _ := run.Snapshot()
	var pretty bytes.Buffer
	json.Indent(&pretty, events, "", "  ")
	fmt.Println(&pretty)
}
```

`askClaude` is ordinary code with Anthropic's Go SDK. In `main`, `NewObservationRun` starts a recorder for one run, and `run.Context` puts it into a context. `Observe` calls your function once, hands back its answer and records the call under the label `answer`. `Snapshot` returns the record as JSON.

## 3. Run it

Use the same folder and terminal. One run makes one short model call, billed to your key.

```sh
go run .
```

```text
Orbit opens at 10:30 in Hall B.
{
  "events": [
    {
      "format": 1,
      "id": "go-78762fd2df6bd0128b41d311ca439ba7-2",
      "run_id": "museum-8111973953043726754",
      "invocation_id": "go-78762fd2df6bd0128b41d311ca439ba7-1",
      "attempt": 0,
      "framework": "go",
      "kind": "model",
      "boundary": "framework_hook",
      "fidelity": "metadata",
      "path": [
        "answer"
      ],
      "status": "complete",
      "duration_ms": 2
    }
  ]
}
```

The answer comes from a scripted test model, so your wording, IDs and times will differ. **Check** that `status` is `complete`, and that the event holds neither the question nor the answer.

**If it does not match.** `no Anthropic credentials found` means the key is not set in this terminal: run the `export` line again.

## What you just saw

The program prints Claude's answer, then one event for the call. `kind` and `path` say what ran: a model call with the label `answer`. `status` says how it ended, and `duration_ms` how long it took. When a run makes several calls, their events share one `run_id`.

The event stays in your program: `Snapshot` sends nothing anywhere.

**Limit.** An event holds no text, so nobody can replay the call from it.

## Next

- [Watch a call fail](https://contextplay-ai.github.io/contextplay/docs/handbook/example-go.html#5-watch-a-call-fail) goes on in the same folder. The page then covers tools, agents and retries.
- [Go and JVM project clients](https://contextplay-ai.github.io/contextplay/docs/handbook/remote-clients.html) runs a workflow on a ContextPlay service from Go.
