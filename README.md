# ocaml-matching-engine

An event-driven Limit Order Book (LOB) matching engine, deterministic order-flow simulator, and market microstructure analytics library written in OCaml and built with Dune.

## Architecture

The codebase is organized into separate libraries and test/executable targets so core matching, analytics, and simulation stay decoupled:

ocaml-matching-engine/
├── book/           # Lob_book: integer-tick LOB state, IntMap + FIFO queues, matching, invariants
├── analytics/      # Lob_analytics: spread, mid, microprice, imbalance, depth, VWAP & slippage
├── sim/            # Lob_sim: seeded deterministic LCG event simulation & OTR/telemetry summary
├── test/           # Automated test suite executed via dune runtest
├── bin/            # lob_engine executable for simulation and throughput benchmarking
└── dune-project

### Module Responsibilities

* **`book/` (`Lob_book`)**: Maintains bids and asks keyed by integer ticks in balanced binary search trees (`IntMap`) with FIFO queues per price level and an `order_id` lookup index. Supports `Limit` (`GTC`, `IOC`, `FOK`) and `Market` orders, size-reduction FIFO preservation vs. priority reset on price/size increases, typed `result` errors, and structural `check_invariants`.
* **`analytics/` (`Lob_analytics`)**: Provides read-only microstructure and execution metrics over the book—bid-ask spread, mid-price, volume-weighted microprice, order-book imbalance, cumulative depth, non-mutating walk-the-book execution previews (VWAP and worst fill), trade VWAP, and slippage in basis points (`bps`).
* **`sim/` (`Lob_sim`)**: Uses a pure functional seeded Linear Congruential Generator (LCG) to drive reproducible sequences of passive quotes, aggressive orders, cancellations, and modifications while tracking fills, volume, order-to-trade ratio (`OTR`), and book invariants.
* **`test/`**: Verifies order matching semantics, error handling, analytics calculations, and deterministic simulation invariants under `dune runtest`.

## Build, Test, and Run

dune build
dune runtest
dune exec lob_engine

