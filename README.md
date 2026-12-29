# The Password Execution Wall
### MT220 — Probability &amp; Statistics · Project-Based Learning · Group #02

Do longer passwords really take longer to crack? This project analyses **500 of the most
common passwords** (Kaggle) and backs the statistics with a **live brute-force demo**: a
volunteer types a make-believe word, it is scrambled into an MD5 hash, and a GPU backend
recovers the exact same word in real time — then plots it on our regression line.

## Key findings
- Password **length vs offline crack time** is strongly linear on a log scale:
  Pearson **r = 0.909**, **R² = 0.827**.
- The regression slope is **1.4425**; `10^1.4425 ≈ 27.7`, which recovers the ~26-letter
  alphabet behind the dataset.
- The dataset's crack times are **computed, not measured**: every value fits
  `time = charset^length / 9.62×10¹⁰`, with **459 / 500** rows within ±5%.
- Mean password length **6.20 characters**; **68.6%** of the 500 are classed "weak".

## The live demo (`demo/`)
A self-contained dashboard that tells the story in three steps:
1. **Write a secret word** — typed hidden; nobody sees it.
2. **It is scrambled into a code** — shown as an MD5 hash; the word itself is thrown away.
3. **Brute force pulls the same word back** — the backend tries every combination and
   recovers the exact word, proving the scramble was reversed. Each result drops onto the
   length-vs-time chart built from the 500 passwords.

### Architecture
```
browser dashboard ──HTTP + SSE──► server.py (laptop bridge) ──SSH──► crack_remote.sh (GPU box, hashcat)
        ▲                                                                       │
        └──────────────── live progress + recovered word ◄──────────────────────┘
```
- `demo/dashboard.html` — the full-screen UI (embedded 500-point chart, no build step).
- `demo/server.py` — stdlib HTTP + Server-Sent-Events bridge; a `mock` mode runs with no GPU.
- `demo/crack_remote.sh` — runs on the GPU box; brute-forces an MD5 with hashcat.

### Run it
```bash
cd demo
cp config.example.json config.json      # then set "target" to your own SSH / Tailscale host
python server.py                         # open http://127.0.0.1:8777 full-screen
```
Set `"mode": "mock"` in `config.json` to demo the whole flow offline, with no GPU.
See [`demo/README_LIVE.md`](demo/README_LIVE.md) for the full presenter guide.

## Repository layout
| Path | What |
|---|---|
| `demo/` | the live brute-force dashboard + bridge + GPU script |
| `Group#02_MT220_PBL_Report.pdf` | the full written report |
| `MT220_PBL_Presentation.pptx` | the slide deck |
| `Cleaned_data.xlsx` | the 500-password dataset (cleaned) |
| `Hammad_Member2.zip` | raw Kaggle data + member deliverables |

## Data source
[Common passwords — `utkarshx27/passwords` on Kaggle](https://www.kaggle.com/datasets/utkarshx27/passwords).

## Ethics
The demo cracks only **make-believe words** on **our own hardware**, capped to short
letters-and-digits inputs. The point is educational: short passwords fall instantly, so use
**long, random passwords, a password manager, and 2FA**.

---
MT220 Probability &amp; Statistics · Group #02
