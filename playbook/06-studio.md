# Take it to Studio

**Beginner** · 15 minutes · Rust 1.89 or later, Python 3.11 or later, a browser · offline after the install

Studio does the steps of plays 1 to 5 with buttons, on a web page that runs on your own machine. It also keeps edits, test cases and releases in one place.

Studio cannot call Claude or OpenAI, and it does not open `desk.py`. So this play uses the sample app that comes with it. The app writes the title of a slide, and a shorter instruction makes the title fit on one line. The model is scripted: you need no key, and nothing leaves your machine.

## 1. Start Studio

You need Linux or macOS, [Rust](https://www.rust-lang.org/tools/install) with Cargo, and a C toolchain: Apple's command line tools on macOS, the package `build-essential` on Ubuntu. Run these lines in the folder where you keep your projects. Cargo compiles Studio on your machine, which can take a few minutes.

```sh
cargo install --locked contextplay --version 0.1.0
mkdir contextplay-demo
cd contextplay-demo
contextplay init
python3 -m venv .venv
.venv/bin/python -m pip install 'contextplay[worker]==0.1.0'
contextplay serve
```

The last line prints an address and keeps running:

```text
ContextPlay at http://127.0.0.1:8417
```

Open `http://127.0.0.1:8417/slides.html`.

## 2. Compare one call

This is play 2 in the browser.

The sample comes with one saved call, made with `Write a descriptive title.` The **Title instruction** card already holds the edit, `Write a short title.`

1. In that card, turn on **Compare with baseline**.
2. Choose **Run this prompt**. Studio shows a plan first: at most 2 model calls. Choose **Execute**.
3. Scroll down to the **Experiment result** card.

**Check** the two titles: a long one under **Baseline replay** and a short one under **Candidate**.

![The Experiment result card: the long title under Baseline replay on the left, the short title under Candidate on the right](../brand/studio-compare.png)

## 3. Run the whole app

This is play 3. Choose **Run full workflow**, then **Execute**. In the same card, **Baseline replay** now says **Layout · wrap** and **Candidate** says **Layout · single line**: the short title fits on the slide.

Press `Ctrl+C` in the terminal to stop Studio.

## Where the other plays are

| Play | In Studio |
| --- | --- |
| 1. Find the call | **Workflow map** shows the steps, **Inputs & context** shows what a call received |
| 4. Change the input | **Test inputs** takes your own input, **Scenarios** keeps test cases |
| 5. Decide | **Evaluations** scores an edit on every case, **Versions** keeps and releases it |

## If it does not match

- **`Run contextplay init in an empty directory`**: the folder has files in it. Start in a new one.
- **`Address already in use`**: another program uses the port. Run `contextplay serve --listen 127.0.0.1:8418` and open that address, with `/slides.html` at the end.

## Next

- [Tour Studio](https://contextplay-ai.github.io/contextplay/docs/handbook/studio.html) goes through the same page, card by card.
- [Open the museum workflows in Studio](https://contextplay-ai.github.io/contextplay/docs/handbook/studio-museum.html) runs the help desk with documents, tools and a team of agents.
- [Register your own workflow](https://contextplay-ai.github.io/contextplay/docs/handbook/platform-workflows.html) describes your own app in a file, so that it opens in Studio.
