# ocaml-matching-engine

An event-driven Limit Order Book (LOB) matching engine, deterministic order-flow simulator, and market microstructure analytics library written in OCaml and built with Dune.

## Architecture

The codebase is organized into separate libraries and test/executable targets so core matching, analytics, and simulation stay decoupled:

```text
ocaml-matching-engine/
├── book/           # Lob_book: abstract book, integer-tick IntMap + FIFO queues, matching, invariants
├── analytics/      # Lob_analytics: spread, mid, microprice, imbalance, depth, VWAP & slippage
├── sim/            # Lob_sim: seeded deterministic LCG event simulation & OTR/telemetry summary
├── test/           # Automated test suite executed via `dune runtest`
├── bin/            # `lob_engine` executable for simulation and throughput benchmarking
└── dune-project
```
---

## Module Responsibilities

* **book/ (Lob_book):**  Exposes an abstract book type backed by IntMap price levels, FIFO order queues per level, and an order_id lookup map. Supports Limit (GTC, IOC, FOK) and Market orders, size-reduction FIFO preservation vs. priority reset on price/size increases, typed result errors, and structural check_invariants.

* **analytics/ (Lob_analytics):**  Provides read-only microstructure and execution metrics over Book—bid-ask spread, mid-price, volume-weighted microprice, order-book imbalance, cumulative depth, non-mutating walk-the-book execution previews (VWAP and worst fill), trade VWAP, and slippage in basis points (bps).

* **sim/ (Lob_sim):**  Uses a pure functional seeded Linear Congruential Generator (LCG) to drive reproducible sequences of passive quotes, aggressive orders, cancellations, and modifications while tracking fills, volume, order-to-trade ratio (OTR), and book invariants.

* **test/:**  Verifies order matching semantics, error handling, analytics calculations, and deterministic simulation invariants under dune runtest.

---

## Build, Test, and Run

``` bash 
dune build
dune runtest
dune exec lob_engine
```

---

## Sample Benchmark Output

``` bash 
### === OCaml-LOB-Engine (Price-Indexed IntMap + FIFO Queues): Multi-Scale Benchmark ===

Scale=   500 | Time=0.0030s | Throughput= 169319 events/s | Trades=   137 | OTR=3.43 | Spread=3.19 | Mid=10007.00 | Invariants=true
Scale=  2000 | Time=0.0124s | Throughput= 161121 events/s | Trades=   556 | OTR=3.36 | Spread=2.39 | Mid=10007.50 | Invariants=true
Scale= 10000 | Time=0.0588s | Throughput= 170204 events/s | Trades=  2953 | OTR=3.14 | Spread=2.22 | Mid=10008.50 | Invariants=true
Scale= 50000 | Time=0.6930s | Throughput=  72154 events/s | Trades=15329 | OTR=3.01 | Spread=2.17 | Mid=10012.00 | Invariants=true
```

---

## Key Mechanisms & Verification

* **Data Structures & Complexity:**
               Balanced binary search trees (IntMap) for price levels and order IDs paired with FIFO queues per level yield O(log P) price-level operations, O(log M) order lookup/cancellation/modification, and O(1) top-of-book depth and microprice queries.

* **Order & Cancel/Replace Semantics:** 
               Enforces GTC, IOC, and FOK rules plus Market fills with typed result errors; reducing quantity in place preserves FIFO priority, whereas changing price or increasing quantity resets priority.

* **Invariants & Determinism:** 
              check_invariants checks structural book consistency, while a pure functional LCG PRNG in Lob_sim guarantees bit-for-bit deterministic replay from any seed.

---

## Scope & Status

This repository is a self-contained reference implementation of an event-driven Limit Order Book engine, microstructure analytics library, and deterministic order-flow simulator in OCaml. It is intentionally scoped to core matching correctness, read-only market analytics, and reproducible simulation rather than live exchange connectivity or external persistence.
