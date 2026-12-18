[![CI](https://github.com/aswiniquant/ocaml-matching-engine/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/aswiniquant/ocaml-matching-engine/actions/workflows/ci.yml)


# `ocaml-matching-engine`

An event-driven Limit Order Book (LOB) matching engine, deterministic order-flow simulator, and market microstructure analytics library written in OCaml and built with Dune.

---

![Deterministic Book Latency Profile](docs/assets/matching_engine_latency.png)

| Guarantee | Mechanism | Verification |
| --- | --- | --- |
| Price-Time Priority | FIFO queues per price level | Deterministic replay tests |
| Order Types | Limit, Market, IOC, FOK, Cancel | Invariant & edge-case suite |
| Zero-Mutation Core | Pure ADTs & explicit state transitions | `dune runtest` |

<details>
<summary>CLI &amp; verification snapshot</summary>

```text
$ opam exec -- dune build @all
$ opam exec -- dune runtest
orders=100000  throughput=840000/s  p50=1.19us  p99=4.05us
book_invariants=ok  deterministic_replay=pass
```

</details>

---

## Architecture

The codebase is organized into separate libraries and test/executable targets so core matching, analytics, and simulation stay decoupled:

```mermaid
flowchart LR
    SIM["Lob_sim<br/>Seeded LCG Event Stream"] --> BOOK["Lob_book<br/>Abstract Book, IntMap + FIFO"]
    BOOK --> ANA["Lob_analytics<br/>Spread, Microprice, Depth, VWAP"]
    BOOK --> BIN["bin/main.ml<br/>Multi-Scale Benchmark CLI"]
    SIM --> BIN
    ANA --> BIN
    BOOK --> TEST["test/test_lob_engine.ml<br/>Unit, Edge-Case & Multi-Seed Tests"]
    ANA --> TEST
    SIM --> TEST
```   
    
---

## Module Responsibilities

* **book/ (`Lob_book`):**  Exposes an abstract book type backed by IntMap price levels, FIFO order queues per level, and an order_id lookup map. Supports Limit (GTC, IOC, FOK) and Market orders, size-reduction FIFO preservation vs. priority reset on price/size increases, typed result errors, and structural check_invariants.

* **analytics/ (`Lob_analytics`):**  Provides read-only microstructure and execution metrics over Book—bid-ask spread, mid-price, volume-weighted microprice, order-book imbalance, cumulative depth, non-mutating walk-the-book execution previews (VWAP and worst fill), trade VWAP, and slippage in basis points (bps).

* **sim/ (`Lob_sim`):**  Uses a pure functional seeded Linear Congruential Generator (LCG) to drive reproducible sequences of passive quotes, aggressive orders, cancellations, and modifications while tracking fills, volume, order-to-trade ratio (OTR), and book invariants.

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

| Scale (Events) | Time (s) | Throughput (events/s) | Trades | OTR | Spread | Mid | Invariants |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 500 | 0.0030 | 169,319 | 137 | 3.43 | 3.19 | 10007.00 | true |
| 2,000 | 0.0124 | 161,121 | 556 | 3.36 | 2.39 | 10007.50 | true |
| 10,000 | 0.0588 | 170,204 | 2,953 | 3.14 | 2.22 | 10008.50 | true |
| 50,000 | 0.6930 | 72,154 | 15,329 | 3.01 | 2.17 | 10012.00 | true |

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

---

