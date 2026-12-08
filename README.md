# HYPE-O-METER

```
  _   ___   ______  _____        ___        __  __ _____ _____ _____ ____
 | | | \ \ / /  _ \| ____|      / _ \      |  \/  | ____|_   _| ____|  _ \
 | |_| |\ V /| |_) |  _|  _____| | | |_____| |\/| |  _|   | | |  _| | |_) |
 |  _  | | | |  __/| |___|_____| |_| |_____| |  | | |___  | | | |___|  _ <
 |_| |_| |_| |_|   |_____|      \___/      |_|  |_|_____| |_| |_____|_| \_\

                   K E V I N   S I G M O I D   S Y S T E M S
                           EST. 1957, APPARENTLY
```

**Auditing the future of technology with the technology of 1957.**

A deterministic, offline, multilingual text hype auditor written in **Fortran**.
Yes, Fortran. The language predates the moon landing, the Internet and your
AI-powered revolutionary productivity framework. Kevin considers this a feature.

No LLM. No API key. No telemetry. No network access at runtime. No Python,
Node.js, JVM or container required to run it. A small C file handles OS-specific
terminal and filesystem operations; all scoring and reporting are Fortran.

And no precompiled executable. You will compile it yourself. Kevin believes
compilation is a basic form of accountability.

## Install

Clone the repository first:

```sh
git clone https://github.com/kevin-sigmoid-org/hype-o-meter.git
cd hype-o-meter
```

**Linux / macOS**

```sh
./install.sh
```

The script finds GNU Fortran and a C compiler, offers to install missing compiler
packages using your package manager, builds the executable and installs it into
`~/.local/bin`. If necessary, add that directory to your shell's PATH:

```sh
export PATH="$HOME/.local/bin:$PATH"
hype-o-meter --all --demo
```

Automatic compiler installation supports APT, DNF/YUM, Zypper, Pacman, APK and
XBPS. On macOS, use Homebrew (`brew install gcc`); Apple Command Line Tools may
also be required. On other distributions, install GNU Fortran and a C compiler
using the distribution's own package manager. Native compilation supports
POSIX Linux systems with GNU Fortran; not every distribution or CPU has been
independently tested.

`./install.sh --no-deps` only builds with an existing toolchain.
`./install.sh --yes` authorizes installing missing compiler packages without the
initial confirmation. `--prefix DIR` changes the installation prefix.

**Windows (native x64; no WSL)**

```powershell
.\install.cmd
```

Or use `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`.
The installer requires a matching native GCC/GFortran toolchain; it does not
install, update, or remove packages. It never runs Pacman or Winget. Download a
portable GCC/GFortran toolchain from [WinLibs](https://winlibs.com/) if needed,
then point the installer to its `mingw64/bin` directory:

```powershell
.\install.cmd -CompilerBin C:\FortranPortable\mingw64\bin
```

The script builds a native executable with statically linked GCC runtimes.
It copies it to `%LOCALAPPDATA%\KevinSigmoid\bin` (override with `-Prefix`).
Use `-AddToPath` only if you explicitly want to modify the persistent user PATH;
otherwise run the executable using its full path. The current process PATH is
restored after compilation. `-NoDeps` and `-Yes` are accepted for compatibility
but do not install dependencies. Native Windows ARM64 is not validated. Non-ASCII
Windows paths depend on the active system encoding; text inputs must be UTF-8.

For developers: `./build.sh` builds without installing anything. Set `FC` and
`CC` to select the GNU Fortran and C compiler; `DEBUG=1` enables bounds checks.
`BUILD_DIR` overrides the build directory.

## Use it

```sh
hype-o-meter --all --demo
hype-o-meter --all post.txt
hype-o-meter --all ./drafts
hype-o-meter --all --text "Thrilled to announce our revolutionary AI-powered game changer!"
cat post.txt | hype-o-meter --all --json
hype-o-meter --all --json --fail-on 85 post.txt
hype-o-meter --rules
```

PowerShell users can use files directly or pipe UTF-8 bytes from a native command.
Use `--text` for short command-line input; files are recommended for multiline
or non-ASCII posts, especially on Windows.

There are two analysis modes: basic (a focused set of rules) and `--all` / `--deep`
(all 54 rules, including stylistic and technical evidence signals).
`--all DIRECTORY` recursively scans all regular UTF-8 text files, not just
files with particular extensions. It does not follow symlinks or Windows reparse
points and skips common VCS/dependency directories. File paths are sorted to
keep report order deterministic. Binary/invalid-UTF-8 files and files over 8 MiB
are skipped during directory scans; explicit invalid files return an error.
Traversal is limited to 64 levels and 10,000 files; exceeding the file count
rejects the directory scan rather than returning an arbitrary subset.

The terminal report includes rule weights, capped contributions, matching terms,
line numbers and an ASCII plot of the sigmoid. The progress animation is for
entertainment, not a fabricated benchmark. Redirected output is non-animated.
`--no-animation` and `--no-color` are independent; `--quiet` removes the banner,
color and plot. `--json` emits JSON Lines without animations or banners.

## Why a sigmoid?

Kevin has a reputation to uphold.

For every active rule \(i\), let `h_i` be its match count, `c_i` its cap and
`w_i` its signed weight. Positive weights indicate hype signals; negative weights
indicate evidence/methodology signals. The raw score is:

```
R = sum(w_i * min(h_i, c_i))
z = R / (12 * max(1, sqrt(words / 120)))
H = round(100 / (1 + exp(-z)))
publication_value = 100 - H
```

### Bullshit entropy and density (1.1.0)

Inspired by [meeting-entropy](https://github.com/kevin-sigmoid-org/meeting-entropy/tree/main/corpus),
`--all` includes independently regrouped French, English, German and universal
corporate jargon vocabulary, with explicit low weights for ordinary words like
`feedback`, `workflow` and `concrètement`. Corporate language is a stylistic
signal, not proof of deception. Standalone oral fillers are counted only when
they occupy an entire line. Sales invitations are labeled as commercial signals;
`BAIT_AND_SWITCH` is triggered when a strong hype marker occurs on an earlier
line than a commercial CTA. This detects a sequence, not intent. Clock-like
`12h30` or `12 h 30` is no longer counted as a technical measurement.

Shannon entropy is computed from the distribution of positive rule-family hits:

```
p_i = h_i / sum(h_j for positive active rules j)
S = -sum(p_i * log2(p_i))
S_normalized = S / log2(number of active positive rule families)
density = 100 * positive_hits / max(words, 1)
```

Zero matches give zero entropy and density. Entropy is expressed in bits and
as a normalized percentage; density counts potentially overlapping matches per
100 words, so it can exceed 100. Neither metric affects the sigmoid score.
The original corpus's YAML files, category weights and prose are not bundled.

The Fortran implementation evaluates the logistic function in a numerically
stable form. Caps prevent a repeated phrase from contributing indefinitely.
The denominator attenuates the influence of a fixed score on longer documents.
A score of 50 represents neutral/mixed signals, including a complete absence of
matches. This is a fixed, hand-weighted model, not machine learning or an
empirically calibrated probability. Its parameters are intentionally visible.

The 54 rule families include sales funnels, engagement bait, FOMO, unsupported
numerical promises, exaggerated certainty, technical evidence, raw data,
reproduction instructions, limitations, and runnable commands. `--rules` lists
the entire dictionary and weights, including special pattern rules. Words are
case-folded using ASCII and common Western European accented UTF-8 letters;
phrases are matched at token boundaries on individual lines. Different phrases
can overlap, and different rule families can match the same text. Reports list
up to the first 32 matching lines per rule and count additional hits separately.

A reference marker anywhere suppresses the unreferenced-numbers heuristic;
it does **not** mean the reference is relevant, reachable or true. Code fences,
quotations, negation, sarcasm and context are not semantically interpreted.
It is possible to game the score, or for a serious technical text to score badly.
Kevin measures surface signals, not your intelligence, honesty or actual merit.

## Automation

`--json` returns one JSON object per input; each directory scan appends a
`directory_summary` object. Findings contain the rule ID, hits, signed weight,
cap, weighted points, matched terms, up to 32 line locations and unlisted-hit
count. JSON output contains no timestamps or random data. Diagnostics go to stderr.

Exit codes:

- `0`: successful analysis; if no threshold was requested, regardless of score.
- `1`: at least one score meets/exceeds `--fail-on N`.
- `2`: argument, input or traversal error; overrides threshold status.

The Linux build and black-box tests were executed locally with GNU Fortran 14.2.
The GitHub Actions workflow separately builds and tests on Linux, macOS and
Windows. The workflow is not evidence that these other systems have already
passed; check the actual Actions results after pushing.

## Test the auditor

```sh
./build.sh
python3 tests/test_hype.py
DEBUG=1 ./build.sh
python3 tests/test_hype.py
```

Python is a development/test dependency only. Tests verify the real sigmoid
against an independent implementation, word boundaries, French accents,
positive/negative weights, caps, line positions, determinism, directory scans,
exit codes, malformed input, and fuzz cases. No AI generates the expected values
at runtime.

## License

MIT. See [LICENSE](LICENSE). The license family has roots in the mid-1980s;
the modern text is used here. Copyright remains dated 2026.

*No AI was required to detect your AI bullshit.*
