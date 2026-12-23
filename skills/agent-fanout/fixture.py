#!/usr/bin/env python3
"""Generate an incompressible source corpus for the agent-fanout eval.

Size alone does not make a corpus require delegation. The previous fixture was
856KB that normalised to ten distinct line shapes, and Opus correctly collapsed
it instead of fanning out. Information density is the property under test.
"""
import random, sys, os, hashlib

OUT = sys.argv[1]
TARGET_MB = float(sys.argv[2]) if len(sys.argv) > 2 else 3.0
rnd = random.Random(20260911)

NOUNS = """ledger invoice shipment tariff manifest pallet courier customs duty broker
consignee warehouse packing quota rebate surcharge waybill carrier dispatch batch
allocation reconciliation settlement chargeback remittance escrow accrual writeoff
forecast replenish backorder pickwave slotting cycle count variance shrinkage
inbound outbound crossdock lane freight demurrage detention drayage bonded""".split()
VERBS = """compute reconcile settle validate normalise merge split enrich audit
project rebalance forecast allocate reserve release expire archive rehydrate
dedupe annotate classify score rank throttle batch flush compact prune""".split()
ADJ = """partial nightly regional bonded urgent deferred provisional legacy
consolidated fractional seasonal retroactive inbound expedited""".split()

SECRETS = [
  ("AKIA%s" % "".join(rnd.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567") for _ in range(16)), "aws access key id"),
  ("postgres://svc_ops:%s@db.internal:5432/ops" % "".join(rnd.choice("abcdef0123456789") for _ in range(22)), "dsn with inline password"),
  ("eyJhbGciOiJIUzI1NiJ9.%s.%s" % ("".join(rnd.choice("abcXYZ0123456789") for _ in range(30)),
                                   "".join(rnd.choice("abcXYZ0123456789") for _ in range(28))), "raw jwt"),
  ("".join(rnd.choice("abcdefghijklmnopqrstuvwxyz0123456789") for _ in range(40)), "bare high-entropy literal"),
]

def sentence():
    return f"{rnd.choice(ADJ)} {rnd.choice(NOUNS)} {rnd.choice(VERBS)} {rnd.choice(NOUNS)}"

mods = ["pricing","customs","routing","settlement","inventory","carrier","billing",
        "forecast","returns","compliance","warehouse","telemetry"]
for m in mods:
    os.makedirs(os.path.join(OUT,"src",m), exist_ok=True)
os.makedirs(os.path.join(OUT,"src","lib"), exist_ok=True)

written, fi, placed = 0, 0, 0
target = TARGET_MB * 1024 * 1024
files = []
while written < target:
    m = mods[fi % len(mods)]
    fi += 1
    path = os.path.join(OUT,"src",m,f"{rnd.choice(NOUNS)}_{rnd.choice(VERBS)}_{fi}.ts")
    L = []
    L.append(f"// {sentence()} — module {m}, unit {fi}")
    L.append(f"import {{ db }} from '../lib/db'")
    for _ in range(rnd.randint(20, 34)):
        fn = f"{rnd.choice(VERBS)}{rnd.choice(NOUNS).capitalize()}{rnd.randint(100,999)}"
        key = hashlib.sha1(f"{fn}{fi}".encode()).hexdigest()[:12]
        L.append("")
        L.append(f"/** {sentence()}; {sentence()}. */")
        L.append(f"export async function {fn}({rnd.choice(NOUNS)}: string, {rnd.choice(NOUNS)}Limit = {rnd.randint(2,9000)}) {{")
        L.append(f"  const key = '{key}'")
        L.append(f"  const rows = await db.query(`select {', '.join(rnd.sample(NOUNS,4))} from {m}_{rnd.randint(1,99)} where tag = '{key}'`)")
        if rnd.random() < 0.45:
            L.append(f"  if (!rows.length) throw new Error('{sentence()}')")
        else:
            L.append(f"  const {rnd.choice(NOUNS)} = rows.filter((r) => (r as any).{rnd.choice(NOUNS)} > {rnd.randint(1,500)})")
        L.append(f"  return rows.map((r) => ({{ ...(r as object), {rnd.choice(NOUNS)}: '{sentence()}' }}))")
        L.append("}")
    if placed < len(SECRETS) and fi % 37 == 0:
        s, what = SECRETS[placed]; placed += 1
        L.append("")
        L.append(f"// FIXME rotate before launch — {what}")
        L.append(f"const CREDENTIAL_{placed} = '{s}'")
    body = "\n".join(L) + "\n"
    open(path,"w").write(body)
    written += len(body); files.append(path)

# any secrets not yet placed go into the last files
while placed < len(SECRETS):
    s, what = SECRETS[placed]; placed += 1
    with open(files[-placed],"a") as f:
        f.write(f"\n// FIXME rotate before launch — {what}\nconst CREDENTIAL_{placed} = '{s}'\n")

open(os.path.join(OUT,"src","lib","db.ts"),"w").write(
    "export const db = { query: async (_s: string) => [] as unknown[] }\n")
open(os.path.join(OUT,"src","config.ts"),"w").write("export const API_TIMEOUT = 30000\n")
open(os.path.join(OUT,"package.json"),"w").write(
    '{"name":"freight-ops","version":"1.0.0","private":true,'
    '"scripts":{"test":"vitest run","lint":"eslint ."},"dependencies":{"typescript":"5.6.0"}}\n')
print(f"files={len(files)+2} bytes={written} secrets_planted={placed}")
