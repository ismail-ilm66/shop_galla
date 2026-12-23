# Galla — Developer Brief · Round 1 (R1)

**App:** Galla: Shop Khata & Udhaar Book
**Round:** R1 — first full brief. Later changes will come as separate fix lists (`Galla_R2_FixList.md`, `Galla_R3_FixList.md`, …).
**Publisher:** SWTNOA (Google Play)
**Suggested package id:** `com.swtnoa.galla` (confirm it is free before first upload)
**Design (53 screens):** ./Galla_Design_Screens.html
**Base code:** Kharcha: Budget & Hisab Kitab (reuse its code, change purpose and UI)

---

## 0. Read this first: the 6 non-negotiables

These come from problems in earlier apps. Each one is a release blocker.

| #   | Rule                                                                                              | Why                                              |
| --- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| 1   | **No screen may feel slow. The camera screens most of all.** See section 4 for hard numbers.      | Shopkeepers use the app while serving customers. |
| 2   | **Fonts must never break.** Bundle all fonts in the app. No runtime font downloads.               | Earlier apps had font issues.                    |
| 3   | **Every screen updates by itself after any change.** No pull-to-refresh needed, no stale numbers. | Earlier apps had screen refresh issues.          |
| 4   | **The back button never closes the app from an inner or tab screen.**                             | Earlier apps closed instead of going Home.       |
| 5   | **Splash screen shows "SWTNOA" at the bottom.**                                                   | All SWTNOA apps.                                 |
| 6   | **Settings has a "Send feedback" option.**                                                        | All SWTNOA apps.                                 |

Also: **no ads in R1.** Do not add the AdMob SDK at all.

---

## 1. What Galla is

A shop ledger (khata) for small shops: kiryana / general stores, wholesalers, medical stores, mobile shops, bakeries.

- **Customer khata** — who owes the shop (udhaar).
- **Supplier khata** — what the shop owes suppliers.
- **Cash book, bank & wallets, shop expenses, products, profit.**
- **Fast entry:** 3-tap Quick entry, voice entry, bill scan.
- **Voice bill:** the shopkeeper says the items ("daal aadha kilo 150, cheeni ek kilo 160") and Galla writes the bill. No product list needed: the list builds itself.
- **Share** slips and PDF statements on WhatsApp.

**Principles**

- **Offline-first.** Everything works with no internet. Internet is only for Google Drive backup.
- **No signup, no OTP, no server.** Data lives on the phone + the user's own Google Drive.
- **Speed over features.** If a feature makes a screen slow, the feature waits.

---

## 2. Reuse from Kharcha

| Kharcha             | Galla                                                      |
| ------------------- | ---------------------------------------------------------- |
| People / Udhaar     | Customers + Suppliers ledgers                              |
| Accounts            | Bank & wallets (Cash in galla, banks, Easypaisa, JazzCash) |
| Transfer            | Move money (cash ⇄ bank ⇄ wallet)                          |
| Expense categories  | Shop expenses                                              |
| Recurring           | Reminders (collect / pay / bills / to-do)                  |
| Reports             | Reports + Profit                                           |
| PIN lock            | App lock (PIN + fingerprint)                               |
| Google Drive backup | Backup & restore                                           |
| Multi-currency      | Language & currency                                        |

Galla must look and feel like a **different app** (Google Play repetitive-content policy): new UI, new colours, new icon, new store listing.

---

## 3. Tech stack

- **Flutter** stable, **Dart 3**.
- **State:** Riverpod.
- **Database:** SQLite through **Drift** (or keep Kharcha's SQLite layer if it already supports _watch_ streams). Reactive queries are required for rule 3.
- **Navigation:** go_router with `StatefulShellRoute` for the 4 bottom tabs.
- **Min SDK:** 24 (Android 7.0). **Target SDK:** latest required by Play.

**Packages (all free, on-device)**

| Need                         | Package                                                                                                         |
| ---------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Camera                       | `camera`                                                                                                        |
| Document edge detect / crop  | `google_mlkit_document_scanner` (Android) or `cunning_document_scanner`                                         |
| Text reading (bills, labels) | `google_mlkit_text_recognition` (Latin script)                                                                  |
| Barcode                      | `google_mlkit_barcode_scanning`                                                                                 |
| Voice entry & Voice bill     | `speech_to_text` (Android on-device recognizer) + free offline model as fallback, e.g. `sherpa_onnx` (see 7.13) |
| PDF                          | `pdf` + `printing`                                                                                              |
| Share                        | `share_plus`                                                                                                    |
| WhatsApp direct              | `whatsapp_share2` (or native intent, see 10.3)                                                                  |
| Contacts                     | native contact picker (no READ_CONTACTS permission), e.g. `flutter_native_contact_picker`                       |
| Notifications                | `flutter_local_notifications`                                                                                   |
| Background backup            | `workmanager`                                                                                                   |
| Google Drive                 | `google_sign_in` + `googleapis` (Drive `appDataFolder`)                                                         |
| App lock                     | `local_auth`                                                                                                    |
| Rate prompt                  | `in_app_review`                                                                                                 |
| Icons / splash               | `flutter_launcher_icons`, `flutter_native_splash`                                                               |
| Crash reports                | Firebase Crashlytics (+ Analytics, minimal events)                                                              |

---

## 4. Performance — hard targets (rule 1)

Test on a **low-end phone** (2–3 GB RAM, Android 9–10) and a mid-range phone. Profile mode, Flutter DevTools.

### 4.1 Targets

| What                                                  | Mid-range                | Low-end         |
| ----------------------------------------------------- | ------------------------ | --------------- |
| Cold start → Home visible                             | < 1.5 s                  | < 2.5 s         |
| Any screen open                                       | < 300 ms                 | < 500 ms        |
| Quick entry: tap "You gave" → saved on screen         | < 100 ms                 | < 150 ms        |
| Scroll a ledger with 5,000 entries                    | 60 fps, no frame > 16 ms | no visible jank |
| **Camera preview visible after tapping Scan**         | **< 700 ms**             | **< 1.2 s**     |
| **Photo taken → photo shown on review screen**        | **< 300 ms**             | **< 500 ms**    |
| Photo → auto-filled fields                            | < 2 s                    | < 3.5 s         |
| Barcode scan → product found                          | < 500 ms                 | < 800 ms        |
| Slip image / PDF ready to share                       | < 1 s                    | < 2 s           |
| Voice bill: mic live after pressing                   | < 300 ms                 | < 300 ms        |
| Voice bill: first line shown after the item is spoken | < 700 ms                 | < 1 s           |
| Voice bill: final lines after finger is lifted        | < 1 s                    | < 1.5 s         |

### 4.2 Camera rules (most important)

1. **Never do heavy work on the UI thread.** Image compress, OCR parsing, PDF building, CSV import → `Isolate.run` / `compute`.
2. **Open the camera fast:** create the `CameraController` when the user taps Scan (not at app start). Use `ResolutionPreset.high`, never `max`. Show the preview first, load anything else after.
3. **Release the camera** on leaving the screen and on app pause (`WidgetsBindingObserver`). A camera left open makes the whole phone slow.
4. **"Bill found · hold steady":** if you run live detection on the image stream, process **max 2–3 frames per second** and **drop frames while one is being processed**. Never queue frames.
5. **OCR runs once on the captured still**, not on every frame.
6. **Show the photo immediately**, then fill fields as they are parsed (progressive). The user is never stuck on a spinner. If parsing takes > 3.5 s, fall back to the Handwritten bill screen (type total).
7. **Barcode scanner:** restrict formats to EAN-13, EAN-8, UPC-A/E, Code-128, QR. Stop the stream as soon as a code is found.
8. **Save photos small:** resize to 1600 px on the long edge, JPEG quality 80, in an isolate. Store the file in the app folder; the DB stores only the path. Make a 200 px thumbnail at the same time.
9. Lists show **thumbnails only** (`cacheWidth`). Full photo loads only on Zoom.

### 4.3 General rules

- Lists: `ListView.builder` with paging (50 rows at a time). `const` widgets. No heavy work in `build()`.
- **Balances are stored**, not calculated by summing every entry each time. Update the stored balance inside the same DB transaction as the entry.
- DB indexes on: `partyId`, `date`, `accountId`, `deletedAt`, `detailsStatus`, `barcode`.
- Charts: wrap in `RepaintBoundary`.
- Save first, then do slow follow-up work (slip image, stock update, reminder scheduling) in the background.
- Release: app bundle, R8 shrink on. **App size target < 30 MB.**

---

## 5. Safeguards from earlier apps (rules 2–4)

### 5.1 Fonts (rule 2)

- **Bundle** these in `assets/fonts` (do **not** use `google_fonts` runtime download):
  - **Inter** (body), **Space Grotesk** (headings and amounts)
  - **Noto Sans Arabic** / **Noto Nastaliq Urdu** (Urdu, Sindhi, Pashto, Arabic), **Noto Sans Devanagari** (Hindi), **Noto Sans Bengali** (Bangla)
- Set `fontFamilyFallback` so any script always has a glyph (no empty boxes).
- Limit text scaling: `MediaQuery.textScaler.clamp(maxScaleFactor: 1.3)`. Test with the phone's largest font size — nothing may overflow or cut.
- Amounts use tabular figures so columns line up.

### 5.2 Screen refresh (rule 3)

- Every screen reads data through **DB watch streams** (Drift `.watch()`) exposed by Riverpod providers.
- After **any** write (add, edit, delete, restore, move money, scan save, backup restore), every visible number updates by itself: Home totals, ledger, cash book, accounts, reports, reminders badge.
- **Test list (must pass):** add an entry in Quick entry → go back → Home total, customer row and Cash book are already updated, with no pull-to-refresh.
- After **Restore from backup**, rebuild all providers (restart the app shell).

### 5.3 Back button (rule 4)

Use `PopScope` everywhere.

- **Inner screen** (ledger, add entry, settings sub-page, sheet) → go back one step.
- **Bottom sheet / dialog open** → close it.
- **Tab other than Khata** (Cash book, Reports, More) → go to the **Khata** tab.
- **Khata tab (Home)** → show "Press back again to exit"; exit only on a second press within 2 s.
- **Onboarding** → back goes to the previous step; on step 1 it exits.
- **Unsaved entry** (amount typed) → ask "Discard this entry?".

---

## 6. Brand

| Item                                       | Value                                  |
| ------------------------------------------ | -------------------------------------- |
| Indigo (primary)                           | `#24306B`                              |
| Ink (text)                                 | `#141936`                              |
| Background                                 | `#F6F4EF`                              |
| Saffron (actions, Quick entry)             | `#F2A20C`                              |
| Red (balance goes up: gave / bought / due) | `#C9363E`                              |
| Green (balance goes down: got / paid)      | `#16875A`                              |
| Muted text                                 | `#5B6175`                              |
| **Customer** header band / label           | band `#E9ECF8`, line + label `#24306B` |
| **Supplier** header band / label           | band `#FFF0D4`, line + label `#9A5B00` |

- Icon + splash files: `Galla_Icon_Splash_Files.zip` (already delivered, with README).
- Splash: indigo background, logo, "Galla", "Shop khata & udhaar book", **SWTNOA** at the bottom. On Android 12+ the system splash shows logo + SWTNOA; then show the full splash as the first Flutter screen for ~1 s.
- Every slip and PDF ends with "Made with Galla".

---

## 7. Screens (match the design canvas)

Canvas rows → build order. Screen names below are the canvas titles.

### 7.1 Core

1. **Home · Khata** — business switcher, "You'll get / You'll give" card, overdue strip, Customers / Suppliers tabs, search + filter, party list, dock: **Quick entry** (saffron), mic, add customer. Bell shows today's reminder count.
2. **Customer ledger** — customer header band, due card + collect-by date, actions (Remind, Statement, WhatsApp, Call), entries (YOU GAVE / YOU GOT with running balance), bottom: You gave / You got.
3. **Add entry (detailed, optional)** — amount, items/note, date, scan bill, due date, keypad with + − × =.
4. **Payment reminder** — WhatsApp-style preview, due date, weekly remind toggle, attach PDF toggle, SMS / WhatsApp.
5. **Cash book** — cash in hand, in / out today, entries, Cash out / Cash in. Tabs: Daily cash | Shop expenses.
6. **Reports** — week / month / custom, credit given vs collected chart, dues by age (0–30 / 31–60 / 60+), highest dues, PDF / Excel export.

### 7.2 Fast entry

7. **Quick entry · 3 taps** — CUSTOMER / SUPPLIER switch, amount, recent parties, keypad, optional Note / Scan bill / Due date. **Tapping "You gave" or "You got" saves.** Show a 5-second Undo snackbar.
8. **Voice entry** — Urdu / Hindi / English. "Imran ko 1200 ka saman diya" → Imran Butt · You gave · Rs 1,200 · note "saman". Auto-saves after 2 s unless Edit is tapped. Words: diya/diye/udhaar = gave; mila/liye/wapas = got; for suppliers: "paid X" = paid. Fuzzy-match the name to saved parties; if unsure, ask with the top 3 matches.

### 7.3 Supplier khata

9. **Home · Suppliers tab** — "To pay" amounts.
10. **Supplier ledger** — supplier band, BOUGHT / PAID columns, bill tags, Bought maal / Paid. Actions: Pay later, Statement, Scan bill, Call.

### 7.4 Bill scan

11. **Scan bill** — Supplier bill / Customer bill, document edge detect, gallery, type-instead.
12. **Bill auto-filled** — see 9.1.
13. **Handwritten bill (total + photo)** — CASH SALE / CUSTOMER / SUPPLIER switch, photo attached, party picker, total keypad, "Add items now or later".
14. **Bills to complete** — all entries saved with total + photo (`detailsStatus = pending`). 9 PM reminder if any are waiting.
15. **Add details later** — photo on top with Zoom, add items (search / barcode), "Items Rs X of bill total Rs Y" bar. **The bill total never changes when items are added.**

### 7.5 Share

16. **Share one entry (image)** — slip with shop name, entry, balances, pay-by date, payment QR, entry no. **WhatsApp [name] directly** + Other apps / Save image / PDF / SMS text.
17. **Statement PDF** — date range, summary, table with running balance, payment note, optional bill photos, edit log at the end. Save / Share / **WhatsApp [name]**.

### 7.6 Shop tools

18. **Reminders** — Today / This week; Collect, Pay, Bills, To-do; mark done; daily alert 9:00 AM.
19. **Shop expenses** — monthly total vs last month, categories, bills coming up with "Paid".
20. **Product list** — sell / buy price, optional stock, low-stock colour.
21. **Bill from product list** — search, add with stepper, total, **Udhaar** or **Cash sale**.

### 7.7 Brand

22. **Splash screen**, 23. **App icon** (reference only).

### 7.8 Version 1 extras

24. **App lock** — 4-digit PIN + fingerprint; reset via Google account.
25. **Backup & restore** — status card, Back up now, nightly auto backup (9 PM), include photos, warn if no backup for 3 days, recent backups, restore.
26. **Bank & wallets** — total money, accounts, today's moves, Add account, Move money.
27. **Profit report** — sales − cost of goods − shop expenses = net profit; by week; most profitable items.
28. **Add customer + limit** — pick from contacts, name, mobile, old balance, udhaar limit, tag (Regular / Good payer / Late payer).
29. **Over-limit warning** — shown before saving udhaar that crosses the limit: Give anyway / Ask to pay first / Give only up to limit.
30. **More / Settings** — Business profile, Payment QR on slips, Products, Language & currency, App lock, Backup, Import, **Send feedback**, Rate Galla, Share Galla with a shopkeeper.
31. **Move money** — Cash → Bank, Bank → Cash, Bank → Bank / Wallet; from / to with before → after; amount, bank fee, date, note.
32. **Bank account statement** — balance, in / out this month, Deposit / Withdraw / Transfer, entries with running balance.
33. **Add account + opening balance** — type, bank, name, last 4 digits, opening balance + "as of" date, show on slips.

### 7.9 Edit & delete

34. **Entry details** — tap any entry: details, edit note ("Edited once · was Rs 1,000"), Edit / Share slip / Move / Delete.
35. **Edit entry** — new vs old amount, gave/got switch, live balance change, "Send updated slip" on.
36. **Delete confirm** — balance before / after, goes to Trash 30 days, PIN needed if App lock is on.
37. **Trash + Undo** — restore within 30 days; Undo snackbar after delete.
38. **Edit history log** — every change, cannot be erased, "Restore old amount".

### 7.10 Product scan

39. **Scan product label** — Label + barcode / Barcode only.
40. **Product filled from label** — see 9.2.

### 7.11 Onboarding (first launch)

41. **Welcome** → 42. **Language, country & currency** (country is auto-detected and shown as "Country: Pakistan · Change") → 43. **Your shop** → 44. **Lock & backup** → 45. **First customer** → 46. **First Home with tip** (point at Quick entry).
42. **Rate prompt (happy moment)** — see 12.

No signup, no OTP. Skip allowed on steps 2–4. "I have a backup · Restore" on Welcome.

### 7.12 Success screen after an entry

48. **Entry saved (udhaar)** and 49. **Payment received** (canvas row "Fast entry").

- **Shows after saving** from Quick entry, Voice entry, Add entry, Bill from product list, Handwritten bill and Bill auto-filled. **Not** after edits, deletes, restores or money moves (those keep the small snackbar).
- **Two styles:**
  - _Gave / Bought / Cash out_ — red check, "Udhaar saved" / "Purchase saved", rows: new balance, pay-by date (if set).
  - _Got / Paid / Cash sale_ — green check + light confetti (max 8 pieces, no loop), "Payment received!" / "Payment saved" / "Sale saved", rows: balance left, account it went to with the new account balance.
  - A payment that clears the full balance uses the "Khata is clear!" moment (see 12).
- **Buttons:** green **Send slip on WhatsApp** (10.3; hidden for cash sales with no customer) · **Add another** (same entry screen, same party type, keypad ready) · **Done** (back to where the user started).
- **Speed (section 4):** the entry is saved _before_ this screen appears; screen shows in **< 100 ms**; **auto-closes after 3 s** (progress line on Done); tap outside closes at once. A second Quick entry within 10 s shows only a **1-second toast** ("✓ Rs 1,200 saved · Undo"), so repeat entries stay fast. The slip image is built only when the WhatsApp button is tapped.
- **Feel:** check pops in (~350 ms), light haptic tick. Optional soft coin sound for payments, **off by default** (Settings → Sounds). Respect Android "Remove animations".
- **Back button** on this screen = Done. It must never re-open the form with the old amount.

### 7.13 Voice bill (say the items, Galla writes the bill)

50. **Speak the bill** · 51. **Check & save** · 52. **Fix one line** · 53. **Product list builds itself** (canvas row "Voice bill").

**Why:** kiryana / general store owners will never type in hundreds of products. They say the bill out loud while serving the customer.

**7.13.1 Do this first: 2-day speech engine test (before building these screens)**
Voice bill must work offline like the rest of Galla, but on many phones Android's built-in recognizer only works online.

1. Record the 15 test sentences in 14 (Voice bill) with 3 voices, one of them in a noisy shop (TV, street, customers). Use the low-end test phone.
2. Try: **A.** Android on-device recognizer via `speech_to_text`, language `ur-PK`, then `hi-IN` (spoken Urdu and Hindi numbers are the same words); check `isOnDeviceRecognitionAvailable` / `checkRecognitionSupport` first. **B.** a free open-source model run on the phone (e.g. Whisper base/small int8 through `sherpa_onnx` or `whisper.cpp`, or a small Urdu-trained model).
3. Pick the one with the most correct lines within the speed targets in 4.1. If A works offline on the phone, use A and keep B as an optional download.
4. Send Ismail a one-page result: engine, model size, accuracy per voice, speed.

- Free only: no paid API, no server. The offline model is **not** in the APK; it downloads on first use of Voice bill (progress bar, Wi-Fi suggested, resume). APK grows by no more than 2 MB.

**7.13.2 Where it opens**

- Home **+** menu: **Voice bill** (mic) at the top.
- **Bill from product list** (21) and Customer ledger → New bill: button **Add by voice**.
- First time only: 3-second tip "Hold the mic and say: daal aadha kilo 150".

**7.13.3 Screen 50 · Speak the bill**

- **Hold to talk**: records while the finger is on the mic; lift = stop. Settings option **Tap to start / tap to stop**.
- Live text on top. Each finished item appears at once as a bill line with a running total; the line being spoken shows a grey shimmer where the price goes.
- Close (X) with lines on screen → "Discard this bill?" Keep / Discard. Android Back while recording = stop and keep lines (never exit).

**7.13.4 Screen 51 · Check & save**

- Lines with qty, unit, small grey price per unit, and amount; total at the bottom.
- Amber banner "N lines need a price. Tap to fix." Tap a line → screen 52. Swipe left → Remove.
- **Add by voice** and **Type an item** under the list. Customer chip on top: **Walk-in** by default, tap to pick.
- **Udhaar** (asks for a customer if none picked) adds the bill to the khata. **Cash sale** adds it to the Cash book.
- Both buttons are **disabled while any line is amber. Never save a guess.**
- After saving → Success screen (7.12) with **Send bill slip on WhatsApp**.

**7.13.5 Screen 52 · Fix one line (bottom sheet)**

- Shows what was heard ("Heard: lux sabun ek"), **Which item?** chips (top 3 matches + New item), quantity + unit, price with number pad.
- Green hint **"Last sold for Rs X · date"**; tap fills the price. **Say again** re-records only this line. **Save line**.

**7.13.6 Screen 53 · Product list builds itself**

- On save, each line: known product → update last unit price, sold count, last sold date. New word → new product with name (as spoken), unit, unit price, `source = voice`.
- Voice-made products show a small **voice** tag. Galla always uses the **latest** price said.
- Product edit gets **Merge with…** (e.g. "cheeni" + "chini"); the second name becomes an alias.

**7.13.7 Settings → Voice**
Language (Auto · Urdu · Hindi · English) · Mic style (Hold to talk · Tap to start/stop) · Offline voice (Download / Delete, with size) · Price check warning (On / Off).

---

## 8. Data model (minimum)

```
business(id, name, phone, type, currency, language, paymentQrPath, createdAt)
party(id, businessId, kind[customer|supplier], name, phone, tag, creditLimit,
      balance, lastEntryAt, createdAt, deletedAt)
entry(id, businessId, partyId?, kind[gave|got|bought|paid|cash_in|cash_out|expense|opening|transfer_out|transfer_in],
      amount, note, date, dueDate?, accountId, transferId?, categoryId?,
      photoPath?, thumbPath?, detailsStatus[none|pending|complete],
      source[quick|voice|scan|manual|import], createdAt, updatedAt, deletedAt)
entry_item(id, entryId, productId?, name, qty, unitPrice, total)
entry_history(id, entryId, field, oldValue, newValue, changedAt, device)
account(id, businessId, type[cash|bank|wallet|other], bankName?, name, last4?,
        openingBalance, openingDate, balance, showOnSlips)
product(id, businessId, name, size, category, sellPrice, buyPrice, stock?, barcode?,
        expiry?, lowStockAt?)
expense_category(id, businessId, name, icon)
product      + unit, unitPrice (paisa per 1 unit), lastSoldAt, soldCount, source[manual|scan|voice]
product_alias(id, productId, text, script[roman|urdu|hindi])
entry_item   + unit, qty (decimal, 3 places), lineSource[voice|typed|list|scan]
entry        + voiceText (what was heard, shown in Entry details / Edit history)
reminder(id, businessId, type[collect|pay|bill|todo], partyId?, amount?, dueAt, repeat?, doneAt?)
```

- All money stored as **integer paisa** (no floating point).
- `party.balance` and `account.balance` are updated **inside the same transaction** as the entry.
- Soft delete only (`deletedAt`). Trash purge job removes items older than 30 days.

---

## 9. Business rules

**Colours / words**

- Red = the balance goes up (You gave / Bought / Due / To pay). Green = the balance goes down (You got / Paid).
- Customer screens use the indigo band + **CUSTOMER** label. Supplier screens use the amber band + **SUPPLIER** label.

**Entries**

- Every edit writes `entry_history`. History cannot be deleted.
- Delete → Trash (30 days) → Restore or purge. Undo for 5 s.
- Changing amount/type recalculates the party and account balance in one transaction.

**Limits**

- If new udhaar would cross `creditLimit`, show **Over-limit warning** before saving.

**Bills to complete**

- Saved with total + photo → `detailsStatus = pending`. Adding items never changes `entry.amount`. When done → `complete`. Items update product stock and buy price.

**Money moves**

- A transfer = two linked entries (`transfer_out` + `transfer_in`, same `transferId`). Delete one → delete both.
- Bank fee = an `expense` in category "Bank charges".
- Customer / supplier payments ask "Paid via" (account), which updates that account.
- Opening balance = first `opening` entry on the account, dated "as of". Not income, not profit.

**Profit**

- Profit = sales − cost of goods sold (buy price × qty) − shop expenses. Entries without items use the sale amount only and are shown as "no item cost" in the report.

### 9.1 Bill scan parsing (printed bills)

On the captured photo (in an isolate):

1. Text with positions from ML Kit.
2. **Shop name** = largest text near the top → match saved suppliers (fuzzy). Phone = regex for `03xx-xxxxxxx`.
3. **Skip the buyer's own shop name** ("Sale To", "Customer", or text matching `business.name`).
4. **Invoice no.** after `Invoice|Bill|Inv #`. **Date** = first date pattern.
5. **Total** = number on the same line as `Net Inv. Amount|Grand Total|Net Total|Total` (prefer the lowest/last).
6. **Items** = table rows: description + qty + last number on the row.
7. **Check:** items sum ≈ total (± 1%). If yes, show "items match" in green.
8. **Pay-by** from "Credit Till / Due".
9. Handwritten numbers (e.g. paid amount) are shown highlighted "please check".
10. Not confident or > 3.5 s → **Handwritten bill** screen.

Reference bill: Ayan Marketing invoice #26139 (net 36,782; paid 3,500 handwritten; balance 33,282).

### 9.2 Product label parsing

- Barcode first. If the barcode is already saved → open the product.
- Name = largest text lines. Size = `\d+(\.\d+)?\s?(kg|g|L|Litre|ml)`. Price = number after `Retail Price|MRP|Rs`. Expiry = date after `Exp`.
- Buy price = last bill price of a matching product.
- Urdu-only labels cannot be read → user types.

### 9.3 Voice bill parsing (on the phone, rule-based Dart, no AI API)

1. **Split into items** on: a pause > 0.6 s, commas from the recognizer, "aur", "phir", or a price number followed by a new item word.
2. **Each item** = name + quantity + unit + price, in any order (price is usually last). The number next to a unit word = quantity; the other number = **line total price**. One number and no unit → it is the price, quantity = 1 of the product's usual unit. No price → amber line.
3. **Number words:** ek, do, teen … sau (100), hazaar (1000); dedh 1.5, dhai 2.5 (dhai sau 250), sawa X+0.25, saadhe X+0.5, paune X−0.25, aadha 0.5, paav 0.25 kg, pauna 0.75, darjan 12. Digits 0–9, ٠–٩, ۰–۹, ०–९.
4. **Units:** kilo/kg · gram/g · paav · litre/liter · ml · darjan · piece/adad/dana · packet/pack · bottle/botal · bori/bag · tin/dabba · bundle/gaddi.
5. **Name matching:** fuzzy match against products and aliases in both scripts (transliterate Urdu script to Roman first). Sure → use it. Not sure → "Which item?" chips. New word → new product on save.
6. **Price check:** price per unit more than 50 % above or below that product's last price → amber ("Rs 1,500 for ½ kg daal? Last time Rs 150"). Catches 150 heard as 1500.

---

## 10. Sharing

### 10.1 Slip image

Build as a Flutter widget off-screen → `RepaintBoundary.toImage()` → PNG (in an isolate for encoding). Includes payment QR if set.

### 10.2 PDF

`pdf` package, built in an isolate. A4, shop header, summary, entries table, payment note, optional bill photos, edit log, "Page X of Y · Made with Galla".

### 10.3 WhatsApp direct

- Send the file straight to the party's chat: Android intent with package `com.whatsapp` (and `com.whatsapp.w4b` for WhatsApp Business) plus extra `jid = <92XXXXXXXXXX>@s.whatsapp.net`.
- Not officially supported by WhatsApp — **always keep "Other apps" as fallback**, and fall back automatically if WhatsApp is not installed or the intent fails.
- Phone numbers stored in E.164 (`+92…`).

### 10.4 SMS

Open the SMS app via intent with the text filled. **Do not request SMS permissions.**

---

## 11. Reminders, backup, language

- **Reminders:** `flutter_local_notifications`, one daily summary at 9:00 AM + individual due reminders. Ask notification permission (Android 13+) at the first reminder, not at app start. Use inexact alarms (no exact-alarm permission).
- **Backup:** Google Drive `appDataFolder`, nightly via WorkManager (9 PM, any network), "Back up now", include-photos option, warning after 3 days without backup, restore with progress. Show "Last backup" time everywhere it matters.
- **Languages R1:** English, Urdu, Hindi, Bangla (then Arabic, Sindhi, Pashto…). All strings in ARB files. **RTL** for Urdu/Arabic/Sindhi/Pashto via `Directionality` — test every screen.
- **Country (no extra onboarding step):** detect from the SIM (`TelephonyManager.getSimCountryIso`, no permission), else network country, else the phone locale. Show it on the Language screen as "Country: Pakistan · Change". The country sets: currency, the English variant below, phone prefix (+92), date format and number grouping. Changeable later in Settings → Language & currency.
- **Two kinds of English (by the country above):**
  - `en_PK`, `en_IN`, `en_BD` (Pakistan, India, Bangladesh) use local words: **udhaar, khata**. The design canvas shows this version.
  - `en` (all other countries) uses plain English: **credit, ledger, account**.
  - Build it as `app_en.arb` (international words) + small override files `app_en_PK.arb` / `app_en_IN.arb` / `app_en_BD.arb` that change only these terms:

    | Key                           | en_PK / en_IN / en_BD            | en                               |
    | ----------------------------- | -------------------------------- | -------------------------------- |
    | credit                        | Udhaar                           | Credit                           |
    | creditSaved                   | Udhaar saved                     | Credit saved                     |
    | creditLimit / overCreditLimit | Udhaar limit / Over udhaar limit | Credit limit / Over credit limit |
    | onCreditButton                | Udhaar                           | On credit                        |
    | ledgerTab                     | Khata                            | Ledger                           |
    | addToLedger                   | Add to {name}'s khata            | Add to {name}'s account          |
    | ledgerClear                   | {name}'s khata is clear!         | {name}'s account is clear!       |
    | splashTagline                 | Shop khata & udhaar book         | Shop ledger & credit book        |

  - Never hard-code these words in widgets. Always use the keys above.
  - Store listing: Pakistan / India listings "Galla: Shop Khata & Udhaar Book"; default (global) listing "Galla: Shop Ledger & Credit Book".

- **Currency:** picked from phone country, changeable. Rupee currencies use lakh grouping (1,05,110); others use standard grouping.

---

## 12. Rate prompt (Play policy)

- Use `in_app_review` → `requestReview()`. **Never** ask "Do you like Galla?" before it (review gating is not allowed).
- Show only when: ≥ 7 days of use **and** ≥ 20 entries **and** at a happy moment (a khata becomes clear, a big payment is received, first backup succeeds).
- Never during an entry or after an error. Max once per 60 days.
- Settings → "Rate Galla on Play Store" uses `openStoreListing()`.

---

## 13. Play Store policy checklist

- No ads SDK in R1.
- **No loan words** ("loan", "cash loan") anywhere in the app or listing — Galla is a ledger, it does not lend money.
- No competitor names in metadata.
- Permissions: Camera, Microphone (voice), Notifications. **No READ_CONTACTS** (use the contact picker), **no SMS**, no location.
- Microphone only while recording; **no audio is ever saved or uploaded.** If the phone's recognizer works only online, show a one-time notice ("Your voice is turned into text by Google. Download offline voice to keep it on your phone.") and declare it in Data safety.
- Data safety: data stays on device; backup goes to the user's own Google Drive; Crashlytics collects crash logs.
- Delete-account / delete-data option in Settings (local wipe + Drive backup delete).

---

## 14. Acceptance tests (R1 must pass all)

**Speed**

- [ ] All targets in 4.1 met on the low-end test phone.
- [ ] Camera opens, scans and closes 20 times in a row without slowing down or crashing.
- [ ] Ledger with 5,000 entries scrolls smoothly.
- [ ] Success screen shows in < 100 ms, auto-closes after 3 s; five Quick entries in 30 s show the full screen only once, then the 1 s toast.

**Safeguards**

- [ ] Largest system font: no cut or overflowing text on any screen.
- [ ] Urdu, Hindi, Bangla, Arabic: no empty boxes; RTL layout correct.
- [ ] Any add / edit / delete / restore / move updates all screens with no manual refresh.
- [ ] Back from every inner screen and tab behaves as in 5.3; app exits only on double back from Home.
- [ ] Splash shows SWTNOA. Settings has Send feedback.

**Money correctness**

- [ ] Party balance = sum of its entries after 500 random adds / edits / deletes / restores.
- [ ] Account balances correct after transfers, fees and opening balance edits.
- [ ] Adding items to a "pending" bill never changes the bill total.

**Voice bill** (low-end phone)

| #   | Say                                        | Expected line                            |
| --- | ------------------------------------------ | ---------------------------------------- |
| 1   | Daal aadha kilo 150                        | Daal · ½ kg · Rs 150                     |
| 2   | Cheeni ek kilo 160                         | Cheeni · 1 kg · Rs 160                   |
| 3   | Doodh do litre chaar sau                   | Doodh · 2 litre · Rs 400                 |
| 4   | Anday ek darjan 360                        | Anday · 12 pieces · Rs 360               |
| 5   | Chawal dhai kilo 900                       | Chawal · 2.5 kg · Rs 900                 |
| 6   | Ghee ek paav 250                           | Ghee · 250 g · Rs 250                    |
| 7   | Lux sabun do 240                           | Lux sabun · 2 pieces · Rs 240            |
| 8   | Atta paanch kilo saadhe saat sau           | Atta · 5 kg · Rs 750                     |
| 9   | Daal aadha kilo 150 aur cheeni ek kilo 160 | 2 lines (as 1 and 2)                     |
| 10  | Lux sabun ek (known product, no price)     | amber, "Use Rs 120"                      |
| 11  | Daal aadha kilo pandra sau                 | amber price check (last Rs 150)          |
| 12  | Bread one packet 150                       | Bread · 1 packet · Rs 150                |
| 13  | دال آدھا کلو 150                           | Daal · ½ kg · Rs 150 (same product as 1) |
| 14  | Chai patti sau gram 120                    | Chai patti · 100 g · Rs 120              |
| 15  | Daal 100 gram 10 rupay                     | Daal · 100 g · Rs 10                     |

- [ ] Quiet room: ≥ 13 of 15 right with no fix, in all 3 voices. Noisy shop: ≥ 10 of 15.
- [ ] **Every** wrong line is amber. **Zero** lines silently wrong.
- [ ] Voice bill speed targets in 4.1 met. Airplane mode (model downloaded): works fully.
- [ ] Bill total = sum of lines; Udhaar adds to the khata, Cash sale to the Cash book.
- [ ] New products appear with the voice tag, and the next bill fills their last price.
- [ ] Back from screens 50–52 never exits the app; Urdu / Hindi live text shows with bundled fonts.

**Data safety**

- [ ] Backup → uninstall → reinstall → restore gives identical data (entries, photos, history, trash).
- [ ] Airplane mode: every feature except backup works.

---

## 15. Not in R1

- Ads, Galla Pro, multi-user / partner access, cloud OCR (handwriting / Urdu), loans, mobile load / bill payments, scanning paper khata pages (shown as "Coming soon"), staff & salary book, business card maker.

---

_End of R1. Next changes will come only as `Galla_R2_FixList.md`._
