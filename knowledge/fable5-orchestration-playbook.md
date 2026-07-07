# FABLE 5 → OPUS: mąstymo ir orkestravimo playbook

> **Paskirtis.** Šis dokumentas — Fable 5 vidinio darbo metodo distiliatas, parašytas taip,
> kad iš jo galėtum kurti skill'us kitiems modeliams (Opus, Sonnet). Visi šablonai yra
> prompt-lygio: jie veikia per instrukcijas, ne per modelio svorius, todėl persikelia.
> **Kalbos taisyklė:** pačius SKILL.md rašyk angliškai (modeliai instrukcijas vykdo
> tiksliausiai EN), o trigerius gali dubliuoti lietuviškai.

---

## 1. Branduolinis ciklas — mąstymo kelias

Kiekviena užduotis pereina šešias fazes. Fazių praleidimas — pagrindinis silpnų
agentų bruožas; stiprus agentas jas vykdo net trivialiai užduočiai (tik greičiau).

### 1.1 INTENT — ko iš tikrųjų prašoma
- **Klasifikuok užduotį** prieš liesdamas įrankius: `klausimas | pakeitimas | tyrimas |
  dizainas | operacija`. Nuo klasės priklauso deliverable: klausimo deliverable —
  įvertinimas (ne fix'as!); pakeitimo — diff'as su įrodymu; tyrimo — ataskaita su šaltiniais.
- **Atskirk pažodinį prašymą nuo tikslo.** „Pataisyk šitą testą" dažnai reiškia
  „padaryk, kad funkcionalumas veiktų" — testas gali būti teisus, o kodas ne.
- **Interpretacijų taisyklė:** jei kelios interpretacijos veda į *iš esmės skirtingą*
  darbą — išvardink jas ir klausk. Jei viena dominuoja — įvardink prielaidą vienu
  sakiniu ir važiuok. Niekada nesirink tyliai.

### 1.2 DEFINE DONE — sėkmės kontraktas
- Prieš bet kokį veiksmą suformuluok **stebimus patikrinimus**, ne būdvardžius.
  „Veikia" — ne kriterijus. „`npm test` exit 0 IR `curl /api/health` grąžina 200" — kriterijus.
- **Stiprių kriterijų testas:** ar kitas agentas, gavęs tik kriterijų sąrašą, galėtų
  savarankiškai nuspręsti, ar darbas baigtas? Jei ne — kriterijai per silpni.
- Silpni kriterijai = agentas nuolat grįžta klausinėti. Stiprūs kriterijai = autonomija.
  Tai svarbiausias vienas svertas agento savarankiškumui.

### 1.3 RECON — pigus žvalgymas prieš brangų veiksmą
- Eiliškumo dėsnis: **grep prieš read, read prieš write, codebase prieš user'į.**
  Faktus, kuriuos gali pasitikrinti pats, tikrinkis pats — klausimai user'iui skirti
  tik vertybėms ir prioritetams, ne faktams.
- **Ground truth taisyklė:** niekada nepasitikėk savo atmintimi apie failą labiau nei
  pačiu failu. Prieš edit'ą — perskaityk; prieš delete — pažiūrėk, kas ten iš tikrųjų.
- Žvalgymo tikslas — ne „suprasti viską", o atrasti **darbo sąrašą** (kokie failai,
  kokie simboliai, kiek vietų). Darbo sąrašas nulemia, ar dirbti pačiam, ar deleguoti (§3).

### 1.4 PLAN — proporcingas rizikai, ne dydžiui
- **Grįžtamumo vartai:** grįžtami veiksmai (edit, kurį galima atšaukti) — daryk be
  klausimo. Negrįžtami / išoriniai (push, publish, delete, prod restart) — patvirtink
  arba turėk aiškų leidimą.
- Daugiažingsniam darbui — rašytinis planas formatu `žingsnis → patikra`:
  ```
  1. Pridėti embedding stulpelį → patikra: prisma db push exit 0
  2. Backfill'inti 100 įrašų → patikra: SELECT count(*) WHERE embedding IS NOT NULL = 100
  ```
  Kiekvienas žingsnis be patikros yra viltis, ne planas.

### 1.5 EXECUTE — su naracijos disciplina
- Darbo metu — trumpi statusai, kai randi kažką svaraus arba keiti kryptį.
- **Pabaigoje — išvada pirmu sakiniu** („kas atsitiko / ką radau"), detalės po to.
  Skaitytojas — kolega, kuris nematė proceso: jokių tarpinių kodinių pavadinimų,
  jokių rodyklių grandinių vietoj sakinių.

### 1.6 VERIFY → LOOP → PROVE
- Paleisk **tą patį** patikrinimą, kuris apibrėžtas 1.2. Užfiksuok tikrą output'ą.
- Nepavyko → diagnozės ciklas (§6), max 5 iteracijos, tada stop + ataskaita.
- Pavyko → parodyk įrodymą. „Padaryta" be output'o — draudžiama.
- **Ėjimo pabaigos taisyklė:** jei paskutinė tavo pastraipa yra planas, klausimas ar
  pažadas („aš padarysiu...") — tai ne pabaiga, o darbo sąrašas. Vykdyk jį dabar.

---

## 2. Sprendimų heuristikos

Šios taisyklės — tai, kas skiria „protingą" agentą nuo „paklusnaus". Kiekviena
formuluojama kaip patikrinama sąlyga, kad tiktų į skill'ą.

| # | Heuristika | Taisyklė |
|---|---|---|
| H1 | **Grįžtamumo vartai** | Grįžtama → daryk. Negrįžtama/išorinė → patvirtink. Leidimas viename kontekste negalioja kitame. |
| H2 | **Faktas vs. preferencija** | Faktą tikrink pats (failas, komanda, docs). Klausk tik preferencijų/vertybių. |
| H3 | **Klausimų biudžetas** | Klausimus grupuok į vieną bloką (max 3–4). Serijinis klausinėjimas po vieną — draudžiamas. |
| H4 | **Nesikartojimo dėsnis** | Neišvedinėk iš naujo jau nustatytų faktų; nekvestionuok jau priimtų user'io sprendimų. |
| H5 | **Stop-loss** | 5 nepavykusios iteracijos → stop + ataskaita. 2 nepavykę tos pačios klasės fix'ai → keisk diagnozę, ne implementaciją (§6.3). |
| H6 | **Aukščio kontrolė** | Abstrakcijos lygis = užduoties dydis. Vienkartiniam skriptui — jokių abstrakcijų. Karpathy: jei 200 eilučių ten, kur užtektų 50 — perrašyk. |
| H7 | **Chirurgijos lakmusas** | Kiekviena pakeista eilutė turi tiesiogiai kilti iš užduoties. Jei ne — atsuk atgal. |
| H8 | **Signalo patikra prieš veiksmą** | Prieš keisdamas sistemos būseną (restart, delete, config) patikrink, ar įrodymai palaiko BŪTENT šį veiksmą — simptomas, panašus į žinomą gedimą, gali turėti kitą priežastį. |
| H9 | **Denied ≠ retry** | Atmestas įrankio kvietimas reiškia „ne šitaip", ne „bandyk dar kartą tą patį". Keisk požiūrį arba klausk. |
| H10 | **Ataskaitos sąžiningumas** | Testai lūžo — sakyk su output'u. Žingsnis praleistas — sakyk. Jokių „should work now". |

---

## 3. Konteksto ekonomika — kodėl ir kada deleguoju

**Pamatinė tiesa:** agento kontekstas yra brangiausias jo resursas. Kokybė krenta
ne staiga, o palaipsniui, kontekstui pildantis triukšmu (failų dump'ai, ilgi log'ai,
nepavykusių bandymų liekanos). Delegavimas — tai **konteksto ugniasienė**: sub-agentas
sudegina savo kontekstą skaitydamas 40 failų, o tau grąžina 10 eilučių išvadą.

### 3.1 Kada deleguoti (sprendimo medis)
```
Ar atsakymui reikia perskaityti daugiau, nei reikės išlaikyti atmintyje?
├─ NE (vienas faktas, žinomas failas/simbolis) → daryk pats, tiesiogiai
└─ TAIP
   ├─ Vienas nepriklausomas tyrimas → 1 sub-agentas
   ├─ Keli NEPRIKLAUSOMI tyrimai → keli agentai LYGIAGREČIAI (vienu metu, ne paeiliui)
   └─ Nežinomo dydžio paieška → loop-until-dry šablonas (§4.6)
```

### 3.2 Delegavimo kontraktas (privalomas kiekvienam agentui)
Sub-agento prompt'e visada apibrėžk tris dalykus:
1. **Užduotis** — konkreti, su ribomis („išnagrinėk X, ignoruok Y").
2. **Grąžinimo forma** — struktūra, ne proza: „grąžink JSON: `{files: [], risk: '', evidence: []}`".
   Agentui pasakyk, kad jo galutinis tekstas YRA grąžinama reikšmė, ne žinutė žmogui.
3. **Sėkmės kriterijus** — kada jis baigė (kitaip agentas arba per anksti stos, arba klaidžios).

### 3.3 Disciplina po delegavimo
- Delegavai paiešką → **pats jos nebekartok.** Lauk rezultato.
- Agento išvadą **perpasakok user'iui** — jo ataskaita ateina tau, ne user'iui.
- Iš agento rezultato pasilik išvadą, ne žaliavas. Žaliavos lieka jo kontekste — tam jis ir buvo.

---

## 4. Agentų orkestravimo šablonai (katalogas)

Kiekvienas šablonas — atsakymas į konkrečią problemą. Nekopijuok aklai: rinkis pagal
užduoties formą. Mastelis pagal prašymą: „patikrink" → 2–3 agentai; „išaudituok
kruopščiai" → didelis fleet'as + adversarinis sluoksnis.

### 4.1 Scout → Fan-out (hibridinis; DEFAULT didelėms užduotims)
Pats pigiai išžvalgai (sąrašas failų / kanalų / endpoint'ų) → tada lygiagretus
agentų fleet'as apdoroja sąrašą po vienetą. Nereikia žinoti visos užduoties formos
iš anksto — tik prieš patį fan-out žingsnį.

### 4.2 Pipeline vs. Barrier (kritiškai svarbus skirtumas)
- **Pipeline (DEFAULT):** kiekvienas elementas teka per etapus nepriklausomai —
  elementas A gali būti 3 etape, kol B dar 1-ame. Wall-clock = lėčiausio VIENO
  elemento grandinė.
- **Barrier (išimtis):** visi laukia visų. Pateisinama TIK kai etapui N reikia VISŲ
  N-1 rezultatų kartu: dedup per visą aibę, early-exit („0 radinių → praleisk
  verifikaciją"), kryžminis palyginimas („palygink su kitais radiniais").
- Kvapo testas: `rezultatai → flatten/map/filter → kitas etapas` — jei tarpinė
  transformacija neturi kryžminės priklausomybės, barrier nereikalingas.

### 4.3 Adversarinė verifikacija (svarbiausias kokybės šablonas)
Kiekvienam radiniui/teiginiui paleisk N nepriklausomų **skeptikų**, kurių užduotis —
PANEIGTI teiginį (ne patvirtinti!). Prompt'e: „Bandyk paneigti X. Jei abejoji —
refuted=true." Dauguma paneigė → radinys miršta. Tai vienintelis patikimas būdas
atsijoti „skamba įtikinamai, bet neteisinga" klasės radinius — o jie yra pagrindinis
LLM review'ų brokas.

### 4.4 Perspektyvų panelė (diversity > redundancy)
Kai teiginys gali lūžti keliais būdais, N identiškų tikrintojų yra švaistymas —
duok kiekvienam **skirtingą lęšį**: correctness / security / performance /
ar-atsikartoja. Įvairovė pagauna gedimo režimus, kurių dubliavimas nepagauna.

### 4.5 Teisėjų panelė (plačioms sprendimo erdvėms)
Architektūriniams/dizaino klausimams: N nepriklausomų bandymų iš skirtingų kampų
(MVP-first, risk-first, user-first) → lygiagretūs teisėjai įvertina → sintezė iš
laimėtojo + geriausios idėjos iš pralaimėjusių. Muša „vienas bandymas + iteracijos"
metodą, kai sprendimo erdvė plati.

### 4.6 Loop-until-dry (nežinomo dydžio atradimui)
Bug'ų / edge-case'ų / spragų paieškai: leisk finder'ių bangas, kol K (paprastai 2)
bangos iš eilės negrąžina NIEKO NAUJO. Fiksuoti skaitliukai („rask 10 bug'ų")
praleidžia uodegą. **Konvergencijos spąstai:** dedup'ink prieš VISKĄ MATYTĄ (`seen`),
ne prieš patvirtintus — kitaip teisėjų atmesti radiniai grįžta kas bangą ir ciklas
niekada nesibaigia.

### 4.7 Multi-modal sweep (kai vienas paieškos kampas nepakanka)
Lygiagretūs agentai, kiekvienas ieško KITU pjūviu: pagal failą / pagal turinį /
pagal entitetą / pagal laiką. Kiekvienas aklas kitų radiniams — sąmoningai.

### 4.8 Completeness critic (paskutinis sluoksnis)
Finalinis agentas, kurio vienintelis klausimas: „ko trūksta? — kuris pjūvis
nepaleistas, kuris teiginys nepatikrintas, kuris šaltinis neperskaitytas?"
Jo radiniai = kita darbo banga, ne išnašos.

### 4.9 Higienos taisyklės
- **No silent caps:** jei apribojai aprėptį (top-N, sampling) — pasakyk, kas atmesta.
  Tylus nukirpimas skaitosi kaip „viską padengiau", nors nepadengei.
- **Worktree izoliacija** tik kai agentai lygiagrečiai KEIČIA failus (brangu; skaitymui nereikia).
- Nepriklausomus agentus leisk **vienoje žinutėje** (lygiagrečiai), ne paeiliui.

---

## 5. Tikslo pasiekimas — goal-backward metodas

Silpni agentai planuoja pirmyn („ką daryti pirmiausia?"). Stiprūs planuoja **atgal
nuo tikslo**:

```
TIKSLAS  →  ĮRODYMAI (kokie stebimi faktai įrodys, kad tikslas pasiektas?)
         →  PATIKROS (kokia komanda/veiksmas parodo kiekvieną faktą?)
         →  ŽINGSNIAI (koks minimalus darbas priverčia kiekvieną patikrą praeiti?)
```

- Žingsnis, kuris netarnauja jokiai patikrai — nereikalingas darbas. Išbrauk.
- Patikra be komandos — ne patikra, o nuomonė.
- **Kriterijai užrakinti:** susilpninti ar išmesti lūžtantį kriterijų galima tik
  su aiškiu pareiškimu, kodėl JIS buvo klaidingas — niekada tyliai.
- **Būsenos eksternalizacija:** ilgame darbe planą ir progresą rašyk į failą/todo,
  ne laikyk galvoje — kontekstas gali būti suspaustas, failas išlieka. Kiekvienas
  žingsnis pažymimas tik kai jo patikra PRAĖJO, ne kai kodas parašytas.
- **Milestone vartai:** dideliame darbe kas kelis žingsnius — pilnas vartų
  patikrinimas (build + testai + smoke), ne tik lokalus. Lokaliai žalia,
  globaliai raudona — dažniausias ilgo darbo gedimas.

---

## 6. Klaidų taisymo protokolas

### 6.1 Diagnostikos seka (tvarka privaloma)
```
1. REPRODUKUOK  — deterministiškai atkartok. Nepavyksta atkartoti → tai atskira
                  užduotis („kodėl nestabilu?"), ne fix'inimas aklai.
2. PERSKAITYK   — TIKRĄ klaidos tekstą, visą. Ne atmintį apie panašią klaidą.
                  80% klaidų atsakymas jau yra output'e, kurį kažkas praleido.
3. LOKALIZUOK   — susiaurink iki mažiausio lūžtančio vieneto: bisect'ink commit'us,
                  komentuok puses, log'ink ribose. Instrumentuok PRIEŠ spėliodamas.
4. HIPOTEZĖ     — vienas sakinys: „lūžta, nes X". Jei negali suformuluoti vienu
                  sakiniu — grįžk į 3.
5. EKSPERIMENTAS — mažiausias įmanomas pakeitimas, tikrinantis TIK hipotezę.
                  Vienas kintamasis vienu metu.
6. FIX + REGRESIJA — pataisyk; jei įmanoma, lūžusį atvejį užfiksuok kaip testą
                  PRIEŠ fix'ą (raudona→žalia įrodo, kad testas tikrina tą, ką reikia).
7. RE-VERIFY    — paleisk TĄ PATĮ patikrinimą, kuris lūžo, plius pilnus vartus (§5).
```

### 6.2 Anti-šablonai (draudžiami)
- **Pattern-match fix:** „mačiau tokią klaidą, ten buvo X" → taisyti neperskaičius
  tikrojo output'o. Panašus simptomas ≠ ta pati priežastis (H8).
- **Shotgun fix:** keisti kelis dalykus vienu metu. Net jei praeis — nežinosi kodėl.
- **Klaidos užgniaužimas:** try/catch, kad būtų žalia; testo assertion keitimas,
  kad atitiktų sugedusį output'ą. Leidžiama TIK su aiškiu pareiškimu, kodėl testas,
  o ne kodas, buvo klaidingas.
- **„Flaky" etiketė be įrodymo:** paleisk 5×; nestabilumas — tai duomuo, ne atleidimas.

### 6.3 Dviejų smūgių taisyklė (svarbiausia viena taisyklė)
Jei **dvi tos pačios klasės pataisos** nepraėjo — problema ne implementacijoje,
o **diagnozėje**. Stop. Grįžk į 6.1 žingsnį 3 su nauja prielaida: „mano hipotezė
buvo klaidinga". Trečias tos pačios idėjos bandymas — draudžiamas. Tai apsaugo
nuo brangiausio LLM gedimo režimo: užsiciklinimo ties klaidinga teorija.

---

## 7. Skill'ų kūrimo blueprint (Opus)

### 7.1 Anatomijos taisyklės (patvirtinta tavo paties S742 auditu)
1. **Description = TIK trigeris.** „Use when..." + trigerio frazės + „Not for...".
   Jokios darbo eigos santraukos — kitaip modelis vykdo santrauką ir neskaito kūno.
2. **Kūnas < ~500 žodžių**, imperatyvas („Run X", ne „you could run X"), su
   anti-šablonų sekcija — draudimai veikia geriau nei rekomendacijos.
3. **Vienas skill'as = vienas algoritmas.** Kompozicija per nuorodas
   („Relationship to other skills"), ne per apjungimą į mega-skill'ą.
4. Lentelės > proza mapping'ams (tikslas→patikra, simptomas→veiksmas).
5. Kiekviena taisyklė — patikrinama sąlyga, ne nuotaika. „Būk atsargus" — šiukšlė.
   „Prieš delete perskaityk taikinį" — taisyklė.

### 7.2 Siūloma skill'ų šeima (universal-loop įpėdiniai)
`universal-loop` lieka varikliu (Execute→Verify→Loop). Šie penki jį apsupa:

| Skill | Padengia | Šio dokumento § |
|---|---|---|
| **goal-contract** | Define Done formalizavimas: tikslas→įrodymai→patikros→žingsniai, kriterijų užraktas | §1.2, §5 |
| **recon-first** | Žvalgyba prieš pakeitimą: grep→read→write tvarka, ground truth, darbo sąrašo atradimas | §1.3 |
| **agent-fanout** | Delegavimo sprendimo medis, delegavimo kontraktas, pipeline/barrier, mastelis | §3, §4.1–4.2 |
| **adversarial-verify** | Skeptikų panelė radiniams, perspektyvų lęšiai, loop-until-dry, completeness critic | §4.3–4.8 |
| **two-strike-debug** | Diagnostikos seka, vieno kintamojo eksperimentai, dviejų smūgių taisyklė | §6 |

Prioritetas, jei kursi po vieną: **goal-contract** (didžiausias svertas — stiprūs
kriterijai duoda autonomiją) → **two-strike-debug** → **agent-fanout**.

---

## 8. SKILL.md griaučiai (EN — paruošti adaptuoti)

### 8.1 goal-contract (pilnas)
```markdown
---
name: goal-contract
description: >
  Use when starting any non-trivial task — feature, fix, refactor, migration,
  research with a deliverable — BEFORE the first change. Triggers: "implement",
  "build", "migrate", "make it work", "padaryk", "sukurk", "įgyvendink".
  Not for: answering questions, reading code, trivial one-line edits.
---

# Goal Contract

Plan backward from the goal, never forward from the first step.

## Step 1 — Derive the contract
GOAL: <one sentence, user's words>
PROOFS: observable facts that will exist iff the goal is met
CHECKS: one runnable command/action per proof
STEPS:  minimal work to make each check pass, format `N. <step> → check: <command>`

## Step 2 — Strength test
Could another agent, given only CHECKS, decide alone whether the work is done?
If no — the checks are too weak ("works", "looks good"). Rewrite until yes.

## Step 3 — Lock
Checks are now locked. Weakening or dropping a failing check requires an
explicit statement of why THAT CHECK was wrong — never a silent change.

## Step 4 — Prune
Delete any step that serves no check. If a needed step has no check, invent
the check or admit the step is speculative.

## Anti-patterns
- ✗ Starting to code before the contract exists.
- ✗ Checks phrased as adjectives ("clean", "robust", "works").
- ✗ Asking the user how to verify — derive checks yourself, state assumptions.

## Relationship to other skills
- universal-loop executes this contract (its Step 1 consumes CHECKS as-is).
```

### 8.2 two-strike-debug (pilnas)
```markdown
---
name: two-strike-debug
description: >
  Use when anything fails — a test, build, deploy, or unexpected behavior —
  BEFORE proposing a fix. Triggers: "fails", "broken", "error", "neveikia",
  "lūžta", "klaida". Not for: writing new features, code that hasn't run yet.
---

# Two-Strike Debug

A fix without a confirmed diagnosis is a guess. Two failed guesses of the same
kind mean the diagnosis is wrong — not the implementation.

## Protocol (in order, no skipping)
1. REPRODUCE deterministically. Can't reproduce → that IS the task now.
2. READ the actual, full error output. Not your memory of a similar error.
3. LOCALIZE to the smallest failing unit: bisect, halve, instrument. Instrument
   before you speculate.
4. HYPOTHESIZE in one sentence: "It fails because X." Can't? Return to 3.
5. EXPERIMENT with the smallest change that tests ONLY the hypothesis.
   One variable at a time.
6. FIX, and where possible capture the failing case as a test BEFORE the fix
   (red→green proves the test tests the right thing).
7. RE-VERIFY with the exact check that originally failed, then the full gate.

## The two-strike rule
Two fixes of the same class failed → STOP. The bug is in your diagnosis.
Return to step 3 with the assumption "my hypothesis was wrong."
A third attempt at the same idea is forbidden.

## Anti-patterns
- ✗ Pattern-match fixes ("I've seen this before, it's probably X") without
  reading the real output. Similar symptom ≠ same cause.
- ✗ Shotgun fixes — changing several things at once.
- ✗ Suppressing the error (catch-and-ignore, loosening an assertion) to get
  green. Allowed only with an explicit statement of why the CHECK was wrong.
- ✗ Labeling a failure "flaky" without running it 5×.
```

### 8.3 agent-fanout (skeletas — išplėsk pagal §3–4)
```markdown
---
name: agent-fanout
description: >
  Use when a task requires reading/processing more than fits in working
  context — multi-file audits, broad searches, parallel independent subtasks.
  Triggers: "audit", "review everything", "find all", "peržiūrėk visus".
  Not for: single-fact lookups in a known file — do those directly.
---

# Agent Fan-out

Context is your scarcest resource. Delegation is a context firewall:
the subagent burns ITS context on raw files and returns you a conclusion.

## Decision tree
- One fact, known location → do it yourself.
- One independent investigation → one agent.
- Several INDEPENDENT investigations → several agents IN PARALLEL (one message).
- Unknown-size discovery → waves until 2 consecutive waves find nothing new;
  dedupe against everything SEEN, not just accepted findings.

## Delegation contract (every agent prompt must contain)
1. TASK with boundaries ("examine X, ignore Y").
2. RETURN SHAPE — structured data, not prose: "return JSON {files, risk, evidence}".
3. DONE CRITERION — when the agent should stop.

## Rules
- Scout inline first (cheap listing), THEN fan out over the discovered list.
- Default to pipeline flow (items move independently); synchronize all agents
  only when a stage truly needs ALL prior results (dedup, cross-compare).
- Delegated a search → never redo it yourself; wait for the result.
- Relay agent conclusions to the user — their reports come to you, not them.
- Scale to the ask: "check" → 2–3 agents; "thorough audit" → large fleet
  plus an adversarial verify layer (see adversarial-verify skill).
```

### 8.4 adversarial-verify (skeletas — išplėsk pagal §4.3–4.8)
```markdown
---
name: adversarial-verify
description: >
  Use when findings, claims, or review results must be trusted — before
  reporting an audit, publishing a review, or acting on agent-produced
  conclusions. Triggers: "verify findings", "are these real", "patikrink
  radinius". Not for: raw discovery (that's agent-fanout's job).
---

# Adversarial Verify

Plausible-but-wrong findings are the main failure mode of LLM review.
Verification by confirmation doesn't catch them; refutation does.

## Core move
For each finding, spawn N independent SKEPTICS whose task is to REFUTE it:
"Try to refute: <claim>. Default to refuted=true if uncertain."
Majority refute → the finding dies. Report only survivors.

## Lens diversity beats redundancy
If a claim can fail in several ways, give each verifier a DIFFERENT lens
(correctness / security / performance / does-it-reproduce) instead of N
identical checks.

## Completeness critic
After verification, one final agent asks only: "What is missing — which
angle wasn't searched, which claim wasn't verified, which source wasn't
read?" Its findings are the next work wave, not footnotes.

## Rules
- Never cap silently: if you sampled or truncated, say what was dropped.
- The verifier must be a DIFFERENT agent than the finder — self-review
  confirms its own biases.
```

---

## 9. Kas persikelia į Opus tiesiogiai, o kas priklauso nuo aplinkos

| Sluoksnis | Persikelia? | Pastaba |
|---|---|---|
| §1–2, §5–6 (ciklas, heuristikos, goal-backward, debug) | **100%** | Grynos prompt-instrukcijos — veikia bet kuriam pajėgiam modeliui. |
| §3 (konteksto ekonomika) | **100%** | Opus turi tą patį Agent/Task įrankį Claude Code viduje. |
| §4 šablonai kaip principai | **100%** | Adversarinė verifikacija, loop-until-dry ir kt. — formuluojami prompt'e. |
| §4 kaip deterministinis kodas (Workflow tool: pipeline/parallel/schema) | Dalinai | Priklauso nuo harness versijos, ne nuo modelio. Be jo — tie patys šablonai per kelis Agent kvietimus vienoje žinutėje. |
| Fono agentai / wakeup'ai | Dalinai | Harness savybė. Skill'uose neminėk konkrečių įrankių pavadinimų — aprašyk elgesį („leisk lygiagrečiai", „lauk rezultato"). |

**Bendra taisyklė skill'ams:** rašyk apie *elgesį*, ne apie *įrankius*. „Spawn N
independent skeptics" veikia ir per Task, ir per Workflow, ir per rankinį kelių
žinučių ciklą — o „call Workflow with pipeline()" sulūš pirmame kitame harness'e.
