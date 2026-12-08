<div align="center">
  <img src="./assets/HypeOMeter.png" alt="Hype-o-meter" width="100%"/>
</div>

# 📊 hype-o-meter

> *"I opened LinkedIn for five minutes.*
> *Seventeen people had reinvented the future.*
> *Nobody had pushed a commit."*
>
> *— Kevin Sigmoid, 2026*

**Deterministic hype detection. Because LinkedIn is not peer-reviewed.**

[![License](https://img.shields.io/badge/License-BSD--4--Clause-yellow)](./LICENSE)
[![Fortran](https://img.shields.io/badge/Fortran-Since%201957-734f96)](https://fortran-lang.org/)
[![Kevin Approved](https://img.shields.io/badge/Kevin-Approved-ff69b4)](https://github.com/kevin-sigmoid-org)
[![Runtime AI](https://img.shields.io/badge/Runtime%20AI-0%25-brightgreen)](https://github.com/kevin-sigmoid-org)
[![LinkedIn Threat Level](https://img.shields.io/badge/LinkedIn%20Threat%20Level-Critical-red)](https://github.com/kevin-sigmoid-org)
[![Dependencies](https://img.shields.io/badge/Runtime%20Frameworks-None-blue)](https://github.com/kevin-sigmoid-org)
[![Thought Leadership](https://img.shields.io/badge/Thought%20Leadership-Under%20Investigation-orange)](https://github.com/kevin-sigmoid-org)

---

## The Problem

Every morning, somewhere on LinkedIn:

- Someone discovers a revolutionary technology.
- Someone replaces an entire department with three AI agents.
- Someone increases productivity by 847%.
- Someone announces the death of a profession.
- Someone sells a course about surviving the death of that profession.

Kevin noticed a pattern.

```mermaid
flowchart TD
    A[Discover a new technology] --> B[Declare everything else obsolete]
    B --> C[Invent a productivity percentage]
    C --> D[Add a personal transformation story]
    D --> E[Call yourself a thought leader]
    E --> F[Offer a free webinar]
    F --> G[Sell a paid course]
    G --> H[Discover another technology]
    H --> B
    F --> K[Kevin opens his terminal]
    K --> L[Fortran enters the conversation]
```

*The modern innovation lifecycle. According to Kevin.*

---

## The Anatomy of a LinkedIn Post

```mermaid
pie title The anatomy of a revolutionary LinkedIn post
    "Actual technical information" : 5
    "Personal branding" : 20
    "Unverified productivity claims" : 15
    "Artificial urgency" : 10
    "Things that will change everything" : 25
    "Selling something" : 25
```

*Illustrative satire. Not empirical data.*

*Kevin refuses to manufacture statistics while criticizing manufactured statistics.*

---

## What is hype-o-meter?

A deterministic, offline, multilingual text analyzer that measures hype, corporate jargon, commercial patterns and technical evidence signals.

Written in **Fortran**.

Yes. Fortran.

The language was first released in 1957.

Before:

- LinkedIn.
- The Internet.
- Scrum.
- Prompt engineering.
- Cloud computing.
- Your AI transformation consultant.
- Your AI transformation consultant's AI transformation consultant.

Kevin considers this an architectural advantage.

```text
LANGUAGE:           FORTRAN
FIRST RELEASE:      1957
LLM REQUIRED:       NO
API KEY REQUIRED:   NO
CLOUD REQUIRED:     NO
SUBSCRIPTION:       NO
VC FUNDING:         NO
EXISTENTIAL CRISIS: OPTIONAL
```

**Auditing the future of technology with the technology of 1957.**

---

## The Kevin Sigmoid Ecosystem

```mermaid
flowchart TD
    A[Modern professional suffering]
    A --> B[Corporate meetings]
    A --> C[Git repositories]
    A --> D[LinkedIn publications]

    B --> E[meeting-entropy]
    C --> F[commit-mood-ring]
    D --> G[hype-o-meter]

    E --> H[Python]
    F --> I[Perl]
    G --> J[Fortran]

    H --> K[Kevin Sigmoid Org]
    I --> K
    J --> K

    K --> L[Mathematics]
    K --> M[Strong opinions]
    K --> N[Absolutely no investors]
```

| Tool | Language | What Kevin investigates |
|------|----------|-------------------------|
| [meeting-entropy](https://github.com/kevin-sigmoid-org/meeting-entropy) | Python | Why your meeting should have been an email |
| [commit-mood-ring](https://github.com/kevin-sigmoid-org/commit-mood-ring) | Perl | Why your developers commit on Sunday nights |
| hype-o-meter | Fortran | Why your post should have remained a thought |

*Different languages. Same disappointment.*

---

## How It Works

```mermaid
flowchart LR
    A[Text input] --> B[Deterministic text normalization]
    B --> C[54 rule families]

    C --> D[Hype signals]
    C --> E[Corporate jargon]
    C --> F[Commercial patterns]
    C --> G[Technical evidence signals]

    D --> H[Weighted score]
    E --> H
    F --> H
    G --> H

    H --> I[Length normalization]
    I --> J[Sigmoid function]
    J --> K[Hype score]

    D --> L[Shannon entropy]
    E --> L
    F --> L

    L --> M[Terminal report]
    K --> M

    M --> N[Kevin delivers his verdict]
```

No neural networks.

No embeddings.

No probabilistic text generation.

No agent asking another agent whether the first agent understood the problem.

Just rules, mathematics and consequences.

---

## The Science™

### 1. The weighted score

Every rule has a weight.

Positive weights identify hype signals.
Negative weights identify evidence and methodology signals.

Repeated occurrences are capped.

```text
R = Σ wᵢ × min(hᵢ, cᵢ)
```

Where:

- `wᵢ` = signed weight of rule i
- `hᵢ` = number of detected occurrences
- `cᵢ` = maximum scoring occurrences
- `R` = raw weighted score

Kevin does not believe that saying "revolutionary" 500 times makes something 500 times more revolutionary.

---

### 2. Length normalization

A single buzzword in a short advertisement should not have the same influence as a single buzzword in a 2,000-word technical document.

```text
z = R / (12 × max(1, sqrt(words / 120)))
```

This attenuates the influence of a fixed raw score as document length increases.

```mermaid
xychart-beta
    title "Same raw hype score, different document lengths"
    x-axis ["120", "240", "480", "960", "1920", "3840"]
    y-axis "Hype score (%)" 50 --> 100
    line [88.1, 80.4, 73.1, 67, 62.2, 58.7]
```

*Calculated using a constant raw score of +24.*

*Kevin reads documentation before judging it.*

---

### 3. The sigmoid function

Kevin has a surname.

He intends to use it.

```text
                    100
Hype(z) = ------------------------
                 1 + e^(-z)
```

```mermaid
xychart-beta
    title "The Kevin Sigmoid Function"
    x-axis ["-6", "-5", "-4", "-3", "-2", "-1", "0", "1", "2", "3", "4", "5", "6"]
    y-axis "Hype score (%)" 0 --> 100
    line [0.25, 0.67, 1.80, 4.74, 11.92, 26.89, 50, 73.11, 88.08, 95.26, 98.20, 99.33, 99.75]
```

```text
100% |                               ************
     |                           ****
     |                         **
     |                        *
     |                      **
 50% |--------------------*----------------------
     |                  **
     |                 *
     |               **
     |           ****
  0% |***********
     +-------------------------------------------
       Evidence          Neutral          Hype
```

A raw score of zero produces exactly 50%.

Kevin has no mathematical prejudice against LinkedIn.

Personally, however, he has concerns.

---

### 4. Bullshit Entropy

Inherited from the philosophical foundations of
[meeting-entropy](https://github.com/kevin-sigmoid-org/meeting-entropy).

Shannon entropy measures the diversity of detected hype categories.

```text
S = -Σ pᵢ × log₂(pᵢ)
```

Where `pᵢ` is the proportion of positive rule hits belonging to category i.

Repeating the same buzzword produces low category entropy.

Combining artificial urgency, revolutionary claims, engagement bait, corporate jargon and commercial promises produces higher entropy.

```mermaid
graph TD
    A[Positive rule hits] --> B{Category distribution}
    B --> C[One dominant category]
    B --> D[Multiple balanced categories]
    C --> E[Low entropy]
    D --> F[High entropy]
    E --> G[Specialized bullshit]
    F --> H[Diversified bullshit portfolio]
```

Entropy is reported in bits and as a normalized percentage.

It measures diversity, not the truthfulness of a statement.

---

### 5. Hype Density

```text
Density = 100 × positive_hits / max(words, 1)
```

The number of detected positive rule hits per 100 words.

This metric is particularly useful when comparing documents of different lengths.

Because 20 hype signals in a 100-word post are not the same as 20 hype signals in a technical manual.

Matches can overlap, so density can exceed 100.

Entropy and density are reported independently of the sigmoid score.

Kevin enjoys having more than one metric.

Unlike your quarterly dashboard.

---

## The Bullshit Dictionary

54 rule families in deep analysis mode.

```mermaid
mindmap
    root((Hype Corpus))
        Technological Hype
            Revolutionary
            Game changer
            Disruption
            Exponential growth
        Corporate Bullshit
            Synergy
            Leverage
            Workflow
            Feedback
            Paradigm
        Engagement Bait
            Comment interested
            Artificial urgency
            FOMO
        Commercial Patterns
            Free webinar
            Sales funnel
            Bait and switch
        Unsupported Claims
            Guaranteed results
            Absolute generalizations
            Metrics without methodology
        Evidence Signals
            Source code
            Licenses
            Reproduction instructions
            Technical measurements
            Explicit limitations
```

The corpus includes French, English, German and universal corporate vocabulary.

Some expressions are perfectly legitimate in technical contexts.

Kevin still identifies corporate jargon, but applies limited weights to ordinary terms.

A workflow is not a crime.

An AI-powered revolutionary workflow ecosystem might deserve further investigation.

Run the following command to inspect every rule:

```bash
hype-o-meter --rules
```

No secret algorithm.

No proprietary AI model.

You can inspect exactly why Kevin is disappointed.

---

## The Corporate Contamination Index

Corporate language deserves its own investigation.

| Expression | Kevin's interpretation |
|------------|------------------------|
| Synergy | Two departments doing what one could have done |
| Feedback | An opinion with a calendar invitation |
| Workflow | Sometimes useful. Frequently decorated |
| Leverage | Using something, but with a higher salary |
| Paradigm shift | Changing something with an expensive PowerPoint |
| Circle back | Not now. Possibly never |
| Clearly | Frequently followed by something unclear |
| Concrètement | Frequently followed by something abstract |
| Ecosystem | A collection of things that may not communicate |
| Thought leadership | Having thoughts in public |

*These descriptions are satire. The actual engine uses explicit weighted rules.*

---

## The Commercial Funnel

Some publications are educational.

Some publications are advertisements wearing an educational costume.

```mermaid
flowchart TD
    A[Interesting technological observation]
    A --> B[Predict the future]
    B --> C[Create professional anxiety]
    C --> D[Introduce the author as the solution]
    D --> E[Invite readers to a free webinar]
    E --> F[Commercial conversion]

    B -. Strong hype signal .-> G[Hype-o-meter]
    E -. Commercial CTA .-> G
    G --> H[BAIT_AND_SWITCH]
    H --> I[Kevin raises an eyebrow]
```

The `BAIT_AND_SWITCH` rule identifies a strong hype marker occurring on an earlier line than a commercial call to action.

It detects a sequence of textual signals.

It does not read minds, infer commercial intent or prove deception.

Kevin is a Fortran program.

Not a judge.

---

## Terminal Dashboard

```text
 +----------------------------------------------+
 | KEVIN SIGMOID SYSTEMS // HYPE-O-METER  1.1.0 |
 +----------------------------------------------+
   No neural networks were harmed in this audit.
 [OK] Moral compass calibrated.
```

The terminal report provides:

- Detected rule families.
- Exact matching expressions.
- Occurrence counts.
- Signed weighted contributions.
- Matching line numbers.
- Raw score.
- Sigmoid position.
- Hype score.
- Publication value.
- Shannon entropy.
- Hype density.
- ASCII visualizations.
- Kevin's verdict.

And yes, there are terminal animations.

Kevin could have made another JavaScript dashboard.

Kevin chose dignity.

---

## A Real Audit

Kevin was allowed to analyze the French README of
[OculiX](https://github.com/oculix-org/Oculix),
an open-source visual automation project.

Even his creator is not immune.

```text
INPUT: OculiX README
WORDS: 1954   LINES: 132   RULES: 54/54

RULE                                 HITS   POINTS
--------------------------------------------------
CAPS                                   5        6
SOURCE_CODE                            3      -12
LICENSE                                3       -4
ABSOLUTE_GENERALIZATION                1        4

RAW WEIGHTED SUM: -6
z = -0.12390771

HYPE [###################.....................] 47/100
PUBLICATION VALUE: 53/100

BULLSHIT ENTROPY: 0.65002242 bits
HYPE DENSITY: 0.30706244 hits / 100 words

VERDICT: MIXED SIGNAL. THE JURY IS OUT.
```

*Actual execution under Windows, December 2026.*

The audit exposed two limitations:

- Technical acronyms can trigger capitalization rules.
- A testing objective can be mistaken for an absolute claim.

Kevin publishes his false positives.

Kevin would like other benchmarking tools to consider doing the same.

---

## Installation

You will compile it yourself.

This is not a mistake.

This is Fortran.

### Linux / macOS

```bash
git clone https://github.com/kevin-sigmoid-org/hype-o-meter.git
cd hype-o-meter
./install.sh
```

If necessary:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

The installer detects the required GNU Fortran and C compilers.

On supported systems, it offers to install missing compiler packages.

Already have your compilers?

```bash
./install.sh --no-deps
```

Kevin respects existing development environments.

He learned this lesson the hard way.

### Windows

Use a native GCC/GFortran toolchain, such as
[WinLibs](https://winlibs.com/).

Extract it locally, then:

```powershell
git clone https://github.com/kevin-sigmoid-org/hype-o-meter.git
cd hype-o-meter

.\install.cmd -CompilerBin "C:\FortranPortable\mingw64\bin"
```

Run the newly compiled executable:

```powershell
.\build\hype-o-meter.exe --all --demo
```

The Windows installer does not install or update compiler packages.

No Pacman.
No Winget.
No WSL.
No surprise system upgrades.

The persistent user PATH is only modified if explicitly requested with `-AddToPath`.

### Supported platforms

| Platform | Status |
|----------|--------|
| Linux | Build and regression tests executed |
| Windows x64 | Native compilation and execution demonstrated |
| macOS | Build supported; independent validation pending |

The GitHub Actions workflow provides build and test jobs for all three platforms.

---

## Usage

```bash
# Kevin introduces himself
hype-o-meter --all --demo

# Audit a LinkedIn publication
hype-o-meter --all post.txt

# Audit your own README
hype-o-meter --all README.md

# Audit every supported text file in a directory
hype-o-meter --all ./drafts

# Audit something before posting it
hype-o-meter --all --text "We are thrilled to announce our revolutionary AI-powered game changer!"

# Inspect the entire corpus
hype-o-meter --rules

# Machine-readable judgment
hype-o-meter --all --json post.txt

# Kevin, but professionally restrained
hype-o-meter --all --no-animation --no-color post.txt
```

Windows users can invoke the executable directly:

```powershell
.\build\hype-o-meter.exe --all post.txt
```

Text files should use UTF-8 encoding.

Kevin accepts multilingual bullshit.

---

## The `--all` Flag

Activates all 54 rule families.

```text
WARNING

You are about to enable the complete
Kevin Sigmoid detection arsenal.

Possible consequences:

- Questioning your personal branding strategy.
- Deleting scheduled LinkedIn publications.
- Discovering that your README contains marketing.
- Rewriting your AI transformation announcement.
- Recognizing your own vocabulary.
- An uncomfortable conversation with yourself.

Kevin recommends auditing your own content first.

Kevin is aware that you will not.
```

When given a directory, the analyzer recursively inspects supported text files.

It skips binary files, invalid UTF-8, oversized files and common dependency or version-control directories.

Symbolic links and Windows reparse points are not followed.

Kevin does not need to audit your entire operating system.

---

## Continuous Integration

Your code has quality gates.

Why shouldn't your marketing?

```bash
hype-o-meter --all --json --fail-on 85 README.md
```

| Exit code | Meaning |
|-----------|---------|
| 0 | Analysis completed successfully |
| 1 | At least one score reached the requested threshold |
| 2 | Argument, input or traversal error |

```mermaid
flowchart LR
    A[Developer updates README] --> B[CI pipeline]
    B --> C[Unit tests]
    C --> D[Security checks]
    D --> E[Hype-o-meter]
    E --> F{Hype threshold reached?}
    F -->|No| G[Continue pipeline]
    F -->|Yes| H[Publication quality gate failed]
    H --> I[Remove three revolutions and try again]
```

A deterministic quality gate for deterministic text signals.

Fortran in your CI pipeline.

In 2026.

You're welcome.

---

## Is This Science or Satire?

Yes.

The mathematics is real.

The implementation is real.

The rule weights are explicit.

The results are reproducible.

The sarcasm is intentional.

The interpretation remains heuristic.

Hype-o-meter does not verify external facts, establish truth, understand irony, or measure the actual merit of a person or publication.

A URL is not proof.

A detected expression is not evidence of dishonesty.

A low hype score does not certify accuracy.

A high hype score does not prove deception.

And the publication value is the mathematical complement of the hype score, not an independent editorial assessment.

Kevin knows the difference between a metric and reality.

This is apparently a competitive advantage.

---

## FAQ

**Q: Why Fortran?**

A: Because it works. Kevin did not need a venture capitalist to make that decision.

**Q: Does it use artificial intelligence?**

A: No AI is used by the runtime analysis engine.

**Q: Is it agentic?**

A: No. It executes instructions and terminates. A forgotten software engineering concept.

**Q: Can I audit ChatGPT-generated content?**

A: Yes. Kevin does not discriminate against silicon.

**Q: Can I audit my CEO's LinkedIn posts?**

A: Technically, yes. Organizationally, Kevin recommends discretion.

**Q: Can I audit my own publications?**

A: This is the intended first use. Statistically, Kevin suspects it will be the last.

**Q: Why did my text receive exactly 50%?**

A: Its weighted score is zero. It may contain no matching signals or equally weighted opposing signals.

Kevin refuses to invent certainty.

**Q: Can I fool the algorithm?**

A: Yes. It is a transparent rule-based system.

You could also write something useful.

Kevin recommends the second option.

**Q: Will it replace marketing departments?**

A: No. Kevin refuses to announce the death of another profession merely to promote his own software.

**Q: Is it scalable?**

A: Please put that question into a text file and run the analyzer.

---

## Roadmap

```mermaid
timeline
    title Kevin Sigmoid's Revolutionary Roadmap
    1957 : Fortran released
         : Humanity accidentally prepares the solution
    2003 : LinkedIn launched
         : The problem begins
    2022 : Generative AI goes mainstream
         : The problem acquires a GPU
    December 2026 : Hype-o-meter 1.0
                  : Deterministic judgment
                  : ASCII terminal animations
    Version 1.1 : 54 rule families
                : Shannon entropy
                : Commercial sequence detection
                : Corporate jargon investigation
    Future : Better contextual rules
           : More languages
           : Fewer false positives
           : Kevin remains unimpressed
```

No promise of artificial general intelligence.

No autonomous agent marketplace.

No blockchain integration.

No roadmap announcing a roadmap.

---

## Contributing

Found an expression Kevin missed?

Open a PR.

Found a false positive?

Open an issue.

Found a mathematical error?

Please report it before someone creates a certification course about it.

```bash
git clone https://github.com/kevin-sigmoid-org/hype-o-meter.git
cd hype-o-meter

./build.sh
python3 tests/test_hype.py
```

Python is used by the regression tests, not by the runtime engine.

```bash
DEBUG=1 ./build.sh
python3 tests/test_hype.py
```

Contributions are welcome.

Especially those that improve detection without manufacturing additional false positives.

Kevin would rather miss a buzzword than invent a fact.

---

## License

BSD-4-Clause — Original or Old License.

A vintage license for a vintage programming language.

See [LICENSE](LICENSE).

The corporate vocabulary was inspired by
[meeting-entropy](https://github.com/kevin-sigmoid-org/meeting-entropy).

---

*A kevin-sigmoid-org project.*

*Built with Fortran, mathematics, a small amount of C,
strong opinions and an unfortunate familiarity with LinkedIn.*

```text
"They told me artificial intelligence would change everything.

 I checked.

 It changed the vocabulary."

                         — Kevin Sigmoid
```

**No AI was required to detect your AI bullshit.**

🧠