# M. Hammad — Speaking Script (Part 2 + Live Demo)

*Natural, spoken English. [brackets] are stage directions, not spoken. Aim: slides 3–4 ≈ 2 min; demo ≈ 3–4 min.*

---

## BEFORE YOU START (demo checklist)
- Wake the compute box and run ONE throwaway crack to warm it up — the first crack after idle is slow.
- Present from **localhost:8777** (real engine), full screen on the projector.
- Keep the public link open as a backup in case the connection drops.
- For live cracks: made-up words only, letters and numbers, up to 8 characters.
- Keep one 12–14 character word ready for the "wall".

---

## SEGMENT 1 — SLIDE 3: Descriptive Statistics
*(after Ali's part)*

"Thanks. I'm Hammad, and I'll cover the shape of our data.

We have 500 cleaned passwords, and we looked at three things: the length, the offline cracking time in seconds, and the log of that time.

The first headline is length. The typical password is just **6 characters** — the mean is about 6.2, and the data is packed tightly around that, so length barely varies.

The second headline is the cracking time, and this is where it gets interesting. The raw time is heavily **right-skewed** — the skewness is about **10**, which is enormous. A few slightly longer passwords take vastly longer to crack and drag the whole picture to the right.

That's a problem, because the times run from a tiny fraction of a second all the way up to about **29 seconds**. So we take the **log base 10** of the time. After that, the skewness drops from 10 to about **minus 0.36** — basically symmetric.

That one step is the key to everything later: it's what lets us fit a clean straight line between length and time."

> If asked *why log?* — "The times span many orders of magnitude; the log puts them on a readable scale and straightens the relationship."

---

## SEGMENT 2 — SLIDE 4: Visualizations

"These two charts show the same story visually.

On the left, the histogram of length. It's dominated by one bar: **254 of the 500 passwords, about 51%, are exactly 6 characters.** Almost everything sits at 6 and 7, and only a **single** password in the whole set reaches 9. People pick short passwords, and they pick the same short length.

On the right, the average cracking time by category, on the log scale. The quickest to crack are the simple, purely alphanumeric ones — things like 123456 — down around minus 4. The slowest are the 'nerdy-pop' category near minus 1.5. So the **type** of password matters too, not just the length.

And that leads to the question everyone's really asking: how fast can one of these actually be cracked? Let me show you — live."

[Switch to the laptop / full-screen the demo.]

---

## SEGMENT 3 — THE LIVE DEMO (slides 10 & 11)
*(your showcase, near the end)*

### Set it up
"This is a live brute-force engine connected to a compute backend. Here's how it works: someone types a made-up word, it gets turned into a scrambled code called a **hash**, and the only thing the backend ever sees is that hash. Its job is to work backwards — try every possible combination until it finds the word that makes the same hash.

One rule before anyone types: use a **completely made-up word**, never a real password — letters and numbers, up to 8 characters."

### Run it (volunteer)
"Can I get a volunteer? Type your word here, and don't tell me what it is. [they type, press Enter]

Watch the middle panel — that green line is the hash, the scrambled code. And now the engine is firing: it's guessing combinations at over **two hundred billion per second**. Watch the chart on the right — that marker is climbing as the time ticks up…

[reveal] And there it is — it pulled the **exact same word** back out, from nothing but the scrambled code. '[read the word]', cracked in about a second. And notice: our model predicted the time almost exactly."

### Make it climb
"Let's make it a little longer. [type a 7–8 character made-up word] Same machine — but watch the time climb. Each extra character multiplies the work by about **36 times**. [reveal] It still falls, just slower, and the point lands higher on our line."

### The wall
"Now the important part. Let me type a long one. [type a 12–14 character word] The engine starts… and it just stops. **'Out of reach' — 389 years** to finish. The same machine that cracked the short word in one second will **never** crack this one."

### Tie it back to the statistics (slide 11)
"And this isn't magic — it's exactly the regression we built. Our slope was **1.4425**, and ten to that power is about **27.7** — almost exactly the number of characters the engine guesses from at each position. So the live machine and our 500-password dataset agree: **length is the single biggest factor, and it grows the cracking time exponentially.**

So the takeaway for everyone in this room: use **long, random passwords, a password manager, and two-factor authentication.**

That's the data and the demo."

[Hand over to the next presenter.]

---

## QUICK ANSWERS (if the class pushes)
- **"Are those times real or estimated?"** — The dataset times are estimated from a formula, but what you just saw was a **real** GPU cracking a real hash, live.
- **"Why only 8 characters?"** — So it finishes on screen. Allowing symbols or more length is exactly what makes it uncrackable — that's the point of the wall.
- **"Is MD5 realistic?"** — It's a fast, common hash, perfect for showing the idea. Slower hashes buy more time, but length is still the biggest lever.
- **"Can you see the password?"** — No. It shows as dots, and the backend only ever gets the hash.
