# Perepischiki (Переписчики)

**A virtual scriptorium: generations of scribes corrupt a text, and an algorithm reconstructs the archetype — sometimes confidently wrong.**

![Confidence stays near 90% while accuracy falls to 70%; markers show the first lost reading in generation IV and the first confident error in generation VI.](docs/chart.png)

> [!NOTE]
> One `index.html`. No build step, no dependencies, no network requests. Runs from disk, from a static server, or on GitHub Pages. The interface is in Russian; this README is in English.

*Perepischiki* (The Copyists) is a toy about textual criticism for anyone curious about how manuscripts accumulate errors and how scholars try to reconstruct the original from them. It shows not only a successful reconstruction but its failure: the moment the algorithm still sounds convincing while the truth has already been lost or a wrong reading has been chosen.

It is not a scholarly tool and not a replacement for stemmatology. It is a controllable model in which the illusion of certainty becomes visible.

## Quick start

### From disk — verified

Open `index.html` directly:

```bash
xdg-open index.html   # Linux
open index.html       # macOS
```

Verified in Chromium 158 (headless) via `file://`.

### Local server — verified

```bash
python3 -m http.server 8000
```

Then open <http://localhost:8000/>. Verified with Python 3.14.9.

### GitHub Pages

After publishing: **Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: `main` / (root) → Save**. `index.html` is already in the repository root; no build is required.

> [!NOTE]
> This path has not been verified here: the repository is not published yet.

## The default failure

Seed `33`, 9 generations, 14 manuscripts in circulation. The run is deterministic.

| Generation | Confidence | Accuracy | What happens |
|---|---:|---:|---|
| IV | 88% | 77% | the reading «небесе» is irreversibly lost: no living manuscript preserves it |
| VI | 87% | 70% | the reconstruction first becomes confidently wrong: a 17 pp gap |
| IX | 90% | 70% | 98% of the original readings still survive in at least one manuscript |

The point: **98%** of readings survive somewhere in the corpus, yet the reconstruction matches the original only **70%** of the time. The true word may survive in a minority of manuscripts; the algorithm still chooses another reading because the tree and the majority support it better.

## What to look at

1. Open the page: only the reconstruction and its confidence are visible. This is what a scribe or a scholar would see.
2. Enable **«Показать истину»** (*Show the truth*). Accuracy, the surviving-readings curve, and the markers appear.
3. Move through time with the slider or **«Идти сквозь поколения»** (*Walk through generations*). Clicking the chart also jumps to a generation.

![The reconstructed archetype (left) and the hidden original (right). Red marks replaced words; the dark mark is a reading that no manuscript preserves any more.](docs/text.png)

Useful experiments:

- raise **«Сверка с чужим списком»** (*consulting another copy*): horizontal transfer creates false kinship, and UPGMA starts grouping unrelated branches;
- remove **«Обаналичивание»** (*banalization*): accuracy jumps because the main source of agreed-upon error disappears;
- lower **«Списков в обороте»** (*manuscripts in circulation*) to 6–8: drift and loss become sharper;
- change the **seed** to find another moment of loss.

## How it works

### Text

The pseudo-Church-Slavonic archetype is assembled from formulaic lines. It contains rare or "unclear" words (`срачицею`, `вѣжды`, `лѣствица`, `аще`, `зело`, `паки`, …) that a scribe is tempted to replace with familiar ones.

### Copying

Every new manuscript is a copy of a living one, with independent errors:

- line skipping, amplified when the edges of adjacent lines match (homeoteleuton);
- word skipping;
- letter-level slips (`о/а`, `ѣ/е`, `ъ/ь`, …);
- banalization: a rare word is replaced by a deterministic "familiar" one;
- transposition of adjacent words;
- consulting another manuscript: one divergent word is borrowed from a random neighbour (contamination);
- loss of a manuscript with some probability per generation.

The scriptorium copies from a few authoritative exemplars rather than from every manuscript equally. That is what fixes variants in the tradition and creates the illusion of a common ancestor.

### Reconstruction

1. Word-level Needleman–Wunsch alignment to a medoid manuscript, then multiple alignment against the reference text.
2. Distance matrix: normalized Levenshtein distance.
3. Tree: UPGMA.
4. Archetype: Fitch parsimony per column; if the root set is ambiguous, the state with the highest witness support is chosen.

### Metrics

| Metric | Meaning | Visibility |
|---|---|---|
| **Confidence** | Average share of manuscripts supporting the chosen reading | Always |
| **Accuracy** | `1 − Levenshtein(reconstruction, original) / max(lengths)` | Only after *Show the truth* |
| **Surviving readings** | Share of original positions preserved in at least one manuscript of the selected generation | Only after *Show the truth* |
| **Loss** | First generation in which no living manuscript preserves a reading | Only after *Show the truth* |
| **Blind spot** | First generation where confidence exceeds accuracy by at least 15 pp | Only after *Show the truth* |

**Why confidence lies.** Banalization is deterministic: independent scribes "correct" the same rare word in the same way. To the algorithm this is indistinguishable from a common ancestor carrying that reading. In addition, the scriptorium copies from a few authoritative exemplars, so variants become fixed and the majority can be unanimously wrong.

**The timeline** is a snapshot of the historical corpus: in generation `g` the algorithm sees the manuscripts that existed in `g`, not only those that survived to the end. Therefore *loss* is irreversible: if no living manuscript preserves a reading, its descendants cannot inherit it.

### Genealogy

![The true stemma (left) and the UPGMA reconstruction (right). Filled nodes are manuscripts alive at the selected generation; hollow nodes are lost. Dead-end branches are hidden.](docs/trees.png)

The true tree is the observer's view and includes lost manuscripts. The reconstructed tree uses only surviving manuscripts and no access to the truth; contamination is what makes its branches lie.

## Controls

| Control | Meaning | Range |
|---|---|---|
| Посев (*seed*) | Deterministic seed; ↻ generates a random one | 1 … 999 999 |
| Поколений (*generations*) | Depth of the tradition | 2 … 12 |
| Списков в обороте (*manuscripts in circulation*) | Maximum simultaneously living manuscripts | 6 … 30 |
| Плодовитость (*fertility*) | Share of the corpus rewritten per generation | 20 … 100% |
| Утрата списков (*manuscript loss*) | Probability that a manuscript dies per generation | 0 … 30% |
| Пропуск строки (*line skip*) | Homeoteleuton and ordinary lacunae | 0 … 20% |
| Пропуск слова (*word skip*) | Small lacunae | 0 … 15% |
| Описка (*slip*) | Letter-level corruption | 0 … 20% |
| Обаналичивание (*banalization*) | Replacing a rare word with a familiar one | 0 … 50% |
| Перестановка (*transposition*) | Swapping adjacent words | 0 … 10% |
| Сверка с чужим списком (*contamination*) | Share of copies borrowing a reading from a neighbour | 0 … 60% |
| Строк в протографе (*lines in the archetype*) | Text length | 4 … 14 |

## Stack

- HTML5, CSS, vanilla JavaScript (ES2020), SVG and DOM. No frameworks, build step, or runtime dependencies.
- Verified in Chromium 158 (headless) on Linux; targets modern Chrome, Firefox, and Safari.
- Development only: Node.js 18+ (tested with 26.13.0) for `scripts/check.sh`; Python 3 (optional) for a local server. The app itself needs neither.
- The app loads no external fonts, images, or analytics. Its favicon is an inline SVG data URI; the README screenshots are generated from the app.

## Testing

There are no automated behavioral tests — a deliberate limitation of the prototype. There is a syntax check for the inline script:

```bash
bash scripts/check.sh
# OK: inline script parses
```

Manual smoke test performed:

- loading via `file://` and via `python3 -m http.server`;
- toggling *Show the truth* on and off;
- scrubbing generations including 0 (no reconstruction), IV, VI, and IX;
- the play button reaching the end and stopping;
- changing the seed and a set of parameters (generations, manuscripts, corruption, contamination) and observing a recomputation;
- no browser console errors;
- axe-core: 0 WCAG 2 A/AA violations, 1 incomplete contrast check on the gradient background (manual review).

## Limitations

- This is a toy, not a textual-criticism tool.
- The alignment and multiple-alignment assembly are heuristic; inserted words may land in the wrong column.
- UPGMA assumes a clean tree history, so contamination breaks it by design, not by accident.
- "Confidence" is manuscript consensus, not statistical certainty; it is not calibrated.
- Fitch parsimony is implemented without bootstrapping or error weights.
- The text is synthetic and its grammar is conventional.
- The mobile layout is readable, but the trees are small on narrow screens.
- Some small labels still need a manual contrast check.

A detailed list of risks and deferred improvements is in [IMPROVEMENTS.md](IMPROVEMENTS.md).

## Layout

```text
.
├── index.html          # the whole app
├── docs/
│   ├── chart.png       # confidence vs accuracy, loss and blind-spot markers
│   ├── text.png        # reconstruction vs the hidden original
│   └── trees.png       # true vs reconstructed stemmata
├── scripts/check.sh    # syntax check for the inline JS
├── README.md
├── LICENSE
├── IMPROVEMENTS.md     # decisions, risks, deferred work
├── AGENTS.md           # local project rules
├── .gitignore
└── .editorconfig
```

## License

MIT. Copyright (c) 2026 [dimassaa](https://github.com/dimassaa). See [LICENSE](LICENSE).

No third-party code, fonts, or images are used in the app.
