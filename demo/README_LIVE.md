# Password Execution Wall — presenter run guide

A live brute-force demo for the MT220 PBL. A volunteer types a make-believe word; it is
scrambled to an MD5 hash; a GPU backend recovers the exact same word and drops it on our
length-vs-cracking-time chart.

## Files (this `demo/` folder)
- `dashboard.html` — the full-screen UI (embedded 500-point chart, no build step).
- `server.py` — laptop bridge: serves the dashboard and streams live progress over SSE.
- `crack_remote.sh` — runs on the GPU box; brute-forces the MD5 with hashcat.
- `config.example.json` — copy to `config.json` and set your own `target`.

## One-time setup
1. Copy the config and set your backend host:
   ```powershell
   cp config.example.json config.json
   ```
   Edit `config.json` → `"target": "<your-ssh-user@your-tailscale-host>"`.
   `crack_remote.sh` must sit on the box at `~/crack_remote.sh` (needs hashcat + a CUDA GPU).
2. Check the link (Tailscale up, key-based SSH, no password prompt):
   ```powershell
   ssh <your-ssh-user@your-tailscale-host> "nvidia-smi --query-gpu=name --format=csv,noheader"
   ```

## Run on demo day
1. Start the bridge from this folder:
   ```powershell
   python server.py
   ```
2. Open http://127.0.0.1:8777/ full-screen on the second monitor. The badge turns green
   **● BACKEND ONLINE** when connected.
3. Warm up: crack one throwaway word before class — the first crack after idle is slower.

## The show
- A volunteer types a **make-believe** word (hidden) and presses Enter.
- It is scrambled into an MD5 code; the backend brute-forces the **same word** back and
  shows `you wrote → backend found → ✓ same word`.
- Each result lands on the 500-password regression line → longer words sit higher.
- Type a long word (9+ characters) to hit **the wall** — it would run for years.

## Tuning
Measured on the backend: MD5 ≈ 226 GH/s. With lowercase + digits (charset 36) and the
length capped at 8, cracks land at roughly len 6 ≈ 0.8 s, len 7 ≈ 1.5 s, len 8 ≈ 6–15 s.
`crack_remote.sh` enforces a–z0–9 and the max length so a live crack always finishes.

## Offline / mock mode
Set `"mode": "mock"` in `config.json` to drive the whole dashboard from the formula with
**no GPU**. Or open `dashboard.html` directly (file://) for the same simulated fallback.
Keep a screen-recording of a good live run as a final backup.

## Safety
Make-believe words only, on your own hardware, capped length. The message is defensive:
long + random passwords, a password manager, and 2FA.
