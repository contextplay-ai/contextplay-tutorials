# Java quickstart

**Beginner** · 10 minutes · JDK 25 or later, Git, an Anthropic key · needs network

Your museum's help desk is written in Java and asks Claude a question for every visitor. You want a record of each call: what ran, how long it took and how it ended. Visitors' questions and Claude's answers must stay out of it.

Recording calls without their text is called [observation](../reference/glossary.md#observation).

**Limit.** The Java client observes. It cannot change an instruction and compare the two answers. The [Plain Python](python.md) and [Node.js](node.md) quickstarts do that.

## 1. Set up

The Java client is not published as a package, so you clone the ContextPlay repository next to your project. In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
git clone --depth 1 https://github.com/contextplay-ai/contextplay.git
mkdir museum-java
cd museum-java
javac -d client ../contextplay/sdk/jvm-client/src/main/java/ai/contextplay/ObservationRecorder.java
export ANTHROPIC_API_KEY="paste-your-key-here"
```

The `javac` line compiles the one class you need into a folder named `client`. It prints nothing when it works. If it prints `ScopedValue is a preview API and is disabled by default` or `cannot find symbol`, your JDK is older than 25: install a newer one from [jdk.java.net](https://jdk.java.net/). [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `Museum.java`

```java
// One Claude call in an observed method. Prints the answer, then what ContextPlay recorded.

import ai.contextplay.ObservationRecorder;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.UUID;
import java.util.regex.Pattern;

class Museum {
    static final String API = System.getenv()
            .getOrDefault("ANTHROPIC_BASE_URL", "https://api.anthropic.com");
    static final String REQUEST = """
        {
          "model": "claude-opus-5-6",
          "max_tokens": 16000,
          "system": "You run a museum help desk. Orbit opens at 10:30 in Hall B.",
          "messages": [{"role": "user", "content": "When does Orbit open? Reply in one sentence."}]
        }
        """;
    // The JDK has no JSON parser. This pattern finds the answer. In an app, use a JSON library.
    static final Pattern TEXT = Pattern.compile("\"text\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");

    static String askClaude() throws Exception {
        HttpRequest request = HttpRequest.newBuilder(URI.create(API + "/v1/messages"))
                .header("content-type", "application/json")
                .header("anthropic-version", "2026-10-21")
                .header("x-api-key", System.getenv("ANTHROPIC_API_KEY"))
                .POST(HttpRequest.BodyPublishers.ofString(REQUEST))
                .build();
        HttpResponse<String> reply = HttpClient.newHttpClient()
                .send(request, HttpResponse.BodyHandlers.ofString());
        if (reply.statusCode() != 200) {
            throw new IOException(reply.body());
        }
        var text = TEXT.matcher(reply.body());
        return text.find() ? text.group(1) : reply.body();
    }

    public static void main(String[] args) {
        var recorder = new ObservationRecorder("museum-" + UUID.randomUUID());
        try {
            String answer = recorder.where(
                    () -> ObservationRecorder.model("answer", () -> askClaude()));
            System.out.println(answer);
        } catch (Exception error) {
            System.out.println("The call failed: " + error);
        }
        String events = new String(recorder.snapshot().orElseThrow());
        System.out.println(events.replace(",\"", ",\n \""));
    }
}
```

`askClaude` sends one HTTP request with the client that comes with the JDK, so there is nothing else to install. In `main`, `new ObservationRecorder` starts a recorder for one run, and `recorder.where` runs your code with it switched on. `ObservationRecorder.model` calls your method once, hands back its answer and records the call under the label `answer`. `snapshot` returns the record as JSON.

## 3. Run it

Use the same folder and terminal. One run makes one short model call, billed to your key.

```sh
java -cp client Museum.java
```

```text
Orbit opens at 10:30 in Hall B.
{"events":[{"format":1,
 "id":"06d091da-c1fb-4fa8-ae19-b920f8be79db-2",
 "run_id":"museum-59959dca-0a74-4d76-80a9-d7867e5c6cda",
 "invocation_id":"06d091da-c1fb-4fa8-ae19-b920f8be79db-1",
 "attempt":0,
 "framework":"jvm",
 "kind":"model",
 "boundary":"framework_hook",
 "fidelity":"metadata",
 "path":["answer"],
 "status":"complete",
 "duration_ms":155}]}
```

The answer comes from a scripted test model, so your wording, IDs and times will differ. **Check** that `status` is `complete`, and that the event holds neither the question nor the answer.

**If it does not match.** `NullPointerException: value` means the key is not set in this terminal: run the `export` line again.

## What you just saw

The program prints Claude's answer, then one event for the call. `kind` and `path` say what ran: a model call with the label `answer`. `status` says how it ended, and `duration_ms` how long it took. When a run makes several calls, their events share one `run_id`.

The event stays in your program: `snapshot` sends nothing anywhere.

**Limit.** An event holds no text, so nobody can replay the call from it.

## Next

- [Watch a call fail](https://contextplay-ai.github.io/contextplay/docs/handbook/example-java.html#5-watch-a-call-fail) goes on in the same folder. The page then covers tools, agents and retries.
- [Go and JVM project clients](https://contextplay-ai.github.io/contextplay/docs/handbook/remote-clients.html) runs a workflow on a ContextPlay service from Java.
