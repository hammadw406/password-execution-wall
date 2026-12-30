# M. Hammad — Speaking Script (Roman Urdu + English, Easy)

*Technical terms English mein. [brackets] bolni nahi — ye sirf actions hain.*

---

## START SE PEHLE (demo checklist)
- Compute box ko wake karein, aur ek throwaway crack chala kar warm up karein (pehla crack hamesha slow hota hai).
- Demo **localhost:8777** se chalayein (real engine), full screen projector par.
- Public link backup ke taur par khula rakhein, agar connection drop ho jaye.
- Live crack ke liye: sirf made-up words, letters aur numbers, 8 characters tak.
- Ek 12–14 character ka word "wall" ke liye ready rakhein.

---

## SLIDE 3 — Descriptive Statistics

"Thank you. Main Hammad hun, main data ki shape cover karunga.

Humne 500 cleaned passwords liye, aur teen cheezein dekhi: length, offline cracking time seconds mein, aur us time ka log.

Pehli important baat **length** hai. Normal password sirf **6 characters** ka hai — mean takreeban 6.2 hai, aur data bohot tightly packed hai, yani length zyada vary nahi karti.

Doosri baat **cracking time** hai, aur yahan maza aata hai. Raw time bohot **right-skewed** hai — skewness takreeban **10** hai, jo bohot zyada hai. Kuch thode lambe passwords crack hone mein bohot zyada time lete hain, aur poora data right side kheench lete hain.

Problem ye hai ke time ek choti si fraction of a second se le kar takreeban **29 seconds** tak jaata hai. Is liye hum time ka **log base 10** lete hain. Iske baad skewness 10 se **minus 0.36** par aa jaati hai — yani almost symmetric.

Yehi ek step sab kuch ki key hai: isi ki wajah se hum length aur time ke beech ek clean straight line regression fit kar sakte hain."

> Agar koi pooche *log kyun?* — "Kyunke times bohot bade range mein hain; log unhe readable scale par le aata hai aur relationship ko straight kar deta hai."

---

## SLIDE 4 — Visualizations

"Ye do charts yehi kahani visually dikhate hain.

Left side, length ka histogram. Ek hi bar sab par haawi hai — 500 mein se **254 passwords, takreeban 51%, exactly 6 characters** ke hain. Aur poore data mein sirf **ek** password 9 characters tak pohonchta hai. Log chote passwords rakhte hain, aur same choti length rakhte hain.

Right side, har category ka average cracking time, log scale par. Sab se jaldi crack hone wale **simple alphanumeric** hain — jaise 123456 — takreeban minus 4 par. Sab se slow **nerdy-pop** category hai, minus 1.5 ke aas paas. To password ki **type** bhi matter karti hai, sirf length nahi.

Aur yahan se wo sawaal aata hai jo sab poochna chahte hain: ye actually kitni jaldi crack ho sakta hai? Chaliye, main aapko **live** dikhata hun."

[Laptop par switch karein / demo full screen karein.]

---

## LIVE DEMO (slides 10 & 11)

### Setup
"Ye ek live **brute-force engine** hai, ek compute backend se connected. Kaam aise karta hai: koi banda ek made-up word type karta hai, wo ek scrambled code — **hash** — ban jaata hai, aur backend sirf wo hash dekhta hai. Uska kaam hai ulta chalna — har possible combination try karna jab tak wahi word na mil jaye.

Ek rule: sirf **banaya hua** word, koi real password nahi — letters aur numbers, 8 characters tak."

### Volunteer se run karein
"Koi volunteer? Apna word yahan type karein, aur mujhe mat batayein. [wo type karte hain, Enter]

Beech wale panel mein wo green line **hash** hai, scrambled code. Aur ab engine fire ho raha hai — **do sau billion se zyada guesses per second**. Right side chart dekhein, marker upar climb kar raha hai…

[reveal] Lo ji — bilkul **wahi word** wapas nikaal liya, sirf scrambled code se. '[word parhein]', takreeban ek second mein crack. Aur dekhein, hamare model ne time **almost exactly** predict kiya tha."

### Thoda lamba karein
"Ab thoda lamba karte hain. [7–8 character word type karein] Wahi machine — lekin time climb kar raha hai. Har extra character kaam ko takreeban **36 guna** barha deta hai. [reveal] Phir bhi crack ho gaya, bas thoda slow, aur point line par upar chala gaya."

### The wall
"Ab important part. Main ek **lamba** word type karta hun. [12–14 character word] Engine start hota hai… aur ruk jaata hai. **'Out of reach' — 389 saal.** Jo machine chota word ek second mein crack kar rahi thi, wo ise **kabhi** crack nahi karegi."

### Stats se jorein (slide 11)
"Aur ye magic nahi hai — ye wahi regression hai jo humne banayi. Hamari slope thi **1.4425**, aur das ki power us par takreeban **27.7** banti hai — jo almost exactly utne characters hain jin mein se engine har position par guess karta hai. To live machine aur hamara dataset, dono agree karte hain: **length sab se bara factor hai, aur ye cracking time ko exponentially barhati hai.**

To is poore room ke liye takeaway: **lambe, random passwords use karein, password manager use karein, aur 2FA har jagah on rakhein.**

Yehi hai hamara data aur demo. Thank you."

[Agle presenter ko hand over karein.]

---

## QUICK ANSWERS (agar class sawaal kare)
- **"Ye times real hain ya estimate?"** — Dataset ke times formula se estimate hain, lekin jo abhi dekha wo ek **real** GPU tha jo ek real hash live crack kar raha tha.
- **"Sirf 8 characters kyun?"** — Taake screen par finish ho jaye. Symbols ya zyada length allow karo to ye uncrackable ho jaata hai — yehi to wall ka point hai.
- **"MD5 realistic hai?"** — Ye ek fast, common hash hai, idea dikhane ke liye perfect. Slow hash zyada time leta hai, lekin length phir bhi sab se bara lever hai.
- **"Kya aap password dekh sakte hain?"** — Nahi. Ye dots mein show hota hai, aur backend sirf hash leta hai.
