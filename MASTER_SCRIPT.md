# MASTER SCRIPT — M. Hammad
### Password Length vs Cracking Time · MT220 · Group 02
*Roman Urdu + English, easy. [brackets] = actions, bolni nahi. Total ≈ 5–6 min (slides 3–4 ≈ 2 min, demo ≈ 3–4 min).*

---

## ⏱️ TIMING
| Hissa | Time |
|---|---|
| Slide 3 (Descriptive Stats) | ~1 min |
| Slide 4 (Charts) | ~1 min |
| Live Demo (slides 10–11) | ~3–4 min |

---

## ✅ DEMO SE PEHLE (checklist)
- Compute box wake karein + ek throwaway crack chala kar **warm up** karein (pehla crack slow hota hai).
- Demo **localhost:8777** se, full screen projector par.
- Public link backup ke liye khula rakhein.
- Live crack: sirf **made-up** words, letters + numbers, **8 characters tak**.
- Ek **12–14 character** ka word "wall" ke liye ready.

---

## 🧠 KHUD SAMAJHNE KE LIYE (taake class ko aasani se samjha sakein)

**Hum kar kya rahe hain (ek line):** Hum saabit kar rahe hain ke *jitna lamba password, utna crack hone mein time zyada* — aur statistics se dikha rahe hain ye rishta kitna strong hai.

**"Offline cracking time" kya hai:** Agar attacker ke paas scrambled code (hash) ho, to har combination try kar ke password todne mein jitna time lagega.

**"Log of time" kyun? (ye zaroor samajh lein):** Hamare times bohot bade range mein hain — kuch **0.0000001 second**, kuch **29 second**. Normal chart par chote numbers dab jaate hain. Is liye **log base 10** lete hain. Log ka matlab: *"ye 10 ki kaunsi power hai."* Jaise log(1000)=3, log(0.001)=−3. Jo value **minus** ho, matlab time **1 second se kam** (jaldi crack). Faida: (1) sab numbers ek readable scale par aa jaate hain, (2) length aur time ka rishta **seedhi line** ban jaata hai — tabhi regression chalti hai.
> Misaal class ko: "Jaise earthquake ka Richter scale — har step 10 guna. Log bhi aisa hi."

**"Right-skewed / skewness" kya hai:** Data ek taraf jhuka hua. Hamara **right-skewed** hai — zyada tar jaldi crack, lekin thode bohot zyada time lete hain jo right taraf lambi **tail** bana dete hain. Skewness **10** = bohot jhukaao; log ke baad **−0.36** = almost symmetric.

---

## 🎤 SLIDE 3 — Descriptive Statistics

"Thank you. Main Hammad hun, main data ki shape cover karunga.

Humne 500 cleaned passwords liye, aur teen cheezein dekhi: **length**, **offline cracking time** seconds mein, aur us time ka **log**.

Pehli baat length. Normal password sirf **6 characters** ka hai — mean takreeban 6.2, aur zyada vary nahi karti.

Doosri baat cracking time, aur yahan maza aata hai. Ye bohot **right-skewed** hai — skewness takreeban **10**. Kuch lambe passwords bohot zyada time lete hain aur poora data right side kheench lete hain.

Times ek fraction of a second se le kar takreeban **29 second** tak hain. Is liye hum **log base 10** lete hain — aur skewness 10 se **minus 0.36** par aa jaati hai, almost symmetric.

Yehi ek step sab ki key hai: isi ki wajah se length aur time ke beech ek **clean straight line** regression fit hoti hai."

---

## 🎤 SLIDE 4 — Visualizations

"Ye do charts yehi kahani visually dikhate hain.

Left side, length ka histogram. Ek hi bar sab par haawi hai — 500 mein se **254 passwords, takreeban 51%, exactly 6 characters** ke hain, aur poore data mein sirf **ek** password 9 tak pohonchta hai. Log chote, aur same length wale passwords rakhte hain.

Right side, har category ka average crack time, log scale par. Sab se jaldi **simple alphanumeric** crack hote hain — jaise 123456. Sab se slow **nerdy-pop** category. To password ki **type** bhi matter karti hai, sirf length nahi.

Ab wo sawaal jo sab poochna chahte hain: ye kitni jaldi crack ho sakta hai? Chaliye, main **live** dikhata hun."

[Laptop par switch karein / demo full screen.]

---

## 🖥️ LIVE DEMO — (slides 10 & 11)

### Setup
"Ye ek live **brute-force engine** hai, ek compute backend se connected. Koi banda ek made-up word type karta hai, wo ek scrambled code — **hash** — ban jaata hai, aur backend sirf hash dekhta hai. Uska kaam: har combination try karna jab tak wahi word na mil jaye.
Ek rule: sirf **banaya hua** word, koi real password nahi — letters aur numbers, **8 characters tak**."

### Run (volunteer)
"Koi volunteer? Apna word type karein, mujhe mat batayein. [type, Enter]
Beech wale panel mein wo green line **hash** hai. Ab engine fire ho raha hai — **do sau billion se zyada guesses per second**. Right side marker upar climb kar raha hai…
[reveal] Lo ji — bilkul **wahi word** wapas, sirf scrambled code se. '[word]', takreeban ek second mein crack. Aur dekhein, hamare model ne time **almost exactly** predict kiya tha."

### Thoda lamba
"Ab thoda lamba. [7–8 char word] Wahi machine — lekin time **climb** kar raha hai. Har extra character kaam **36 guna** barha deta hai. [reveal] Point line par upar chala gaya."

### The wall
"Ab important part — ek **lamba** word. [12–14 char word] Engine start hota hai… aur ruk jaata hai. **'Out of reach' — 389 saal.** Jo machine chota word ek second mein crack kar rahi thi, wo ise **kabhi** crack nahi karegi."

### Stats se jorein
"Ye magic nahi — yehi hamari regression hai. Slope **1.4425**, aur das ki power us par takreeban **27.7** — almost exactly utne characters jin se engine har position par guess karta hai. To live machine aur hamara dataset dono agree karte hain: **length cracking time ko exponentially barhati hai.**

To takeaway: **lambe, random passwords, password manager, aur 2FA har jagah.**
Yehi hai hamara data aur demo. Thank you."

[Agle presenter ko hand over.]

---

## ❓ QUICK ANSWERS (agar class sawaal kare)
- **"Times real hain ya estimate?"** — Dataset ke times formula se estimate hain, lekin jo abhi dekha wo **real GPU** tha jo real hash live crack kar raha tha.
- **"Sirf 8 characters kyun?"** — Taake screen par finish ho. Symbols ya zyada length = uncrackable — yehi wall ka point hai.
- **"MD5 realistic hai?"** — Fast, common hash, idea dikhane ke liye perfect. Slow hash zyada time, lekin length phir bhi sab se bara lever.
- **"Password dekh sakte ho?"** — Nahi. Dots mein show hota hai, backend sirf hash leta hai.
- **"Log negative kyun?"** — Kyunke time 1 second se kam tha; 1 se chote number ka log hamesha negative hota hai.

---

## 🧷 EK LINE YAAD RAKHNE KE LIYE
> "Chota, simple password ek second mein girta hai; lamba random password kabhi nahi. Length hi sab se bara difference hai — aur hamari stats aur ye live machine, dono yehi kehte hain."
