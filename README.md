# Dual-Clock Asynchronous FIFO — UVM & Formal Verification

Parameterized dual-clock Asynchronous FIFO designed in Verilog and verified using both a **UVM constrained-random testbench** (Verilator) and **formal property verification** (SymbiYosys + Yices 2 in `multiclock` mode).

---

## Repository Structure

```
Asynchronous_FIFO/
├── Makefile                  # Top-level build, simulation, and formal runner
├── README.md
├── design/
│   ├── async_fifo.v          # Top-level async FIFO wrapper
│   ├── fifo_mem.v            # Dual-port FIFO memory array
│   ├── read_ptr_handler.v    # Read binary/Gray pointer & empty logic
│   ├── write_ptr_handler.v   # Write binary/Gray pointer & full logic
│   └── synchroniser.v        # 2-FF CDC pointer synchronizer
└── UVM_Testbench/
    ├── tb_top.sv             # Testbench top
    ├── async_fifo.sby        # SymbiYosys configuration (bmc, prove, cover)
    ├── sva_module/
    │   └── sva_module.sv     # Dual-path (`ifdef FORMAL) SVA checker
    ├── agent/                # UVM agents, drivers, monitors, sequencers
    ├── environment/          # UVM environment & scoreboard
    ├── coverage/             # Dual-port functional covergroups
    └── tests/                # UVM test cases
```

---

## Prerequisites

* **Verilator** (with `--binary` and `--timing` support)
* **UVM 1.2 / IEEE 1800.2** library with `UVM_HOME` exported in your environment
* **SymbiYosys (`sby`)**, **Yosys**, and **Yices 2** SMT solver (for formal verification)
* **GTKWave** (optional, for viewing `.vcd` waveforms and counterexample traces)

```bash
export UVM_HOME=/path/to/uvm/src
```

---

## Quick Start (`Makefile`)

Run all commands from the `Asynchronous_FIFO/` directory:

| Command | Description |
| :--- | :--- |
| `make` | Build and run the UVM simulation (`./obj_dir/Vuvm_pkg`) |
| `make build` | Compile the Verilator UVM executable only |
| `make run` | Build (if needed) and run the simulation |
| `make run PLUSARGS="+UVM_TESTNAME=my_test"` | Run simulation with custom runtime plusargs |
| `make formal` | Run all SymbiYosys tasks (`sby -f async_fifo.sby`) |
| `make formal SBY_TASK=prove` | Run a single SymbiYosys task |
| `make clean` | Remove Verilator build artifacts (`obj_dir`, `coverage.dat`) |
| `make clean_formal` | Remove SymbiYosys output directories |

---

## Verification Overview

### 1. UVM Testbench
* **Dual-Clock Synchronization:** Uses separate `wclk` and `rclk` clocking blocks to drive and sample signals cleanly across CDC boundaries without race conditions.
* **Dynamic Scoreboard:** Tracks end-to-end FIFO data integrity across asynchronous reads and writes.
* **Functional Coverage:** Dual-port coverage subscriber tracking `w_en × full`, `r_en × empty`, and 8-bit data boundary (`0x00–0xFF`) cross-coverage.

### 2. Formal Verification (SymbiYosys `multiclock` + Yices 2)
A single bound checker (`sva_module.sv`) uses `` `ifdef FORMAL `` to support both formal (continuous `always @(*)` invariants, assumptions, and explicit shadow registers) and simulation (`always_ff` procedural SVA with `$error` reporting).

#### Verified Results (`status` files)

| Task | Status | Scope |
| :--- | :--- | :--- |
| `async_fifo_bmc` | `PASS 0 4` | Bounded Model Check through depth 45 |
| `async_fifo_prove` | `PASS 0 6` | Basecase (depth 45) + unbounded temporal k-induction (`<1 s`) |
| `async_fifo_cover` | `PASS 0 2` | 6/6 cover statements reached (steps 3, 3, 5, 19, 19, and 35) |

#### Properties Verified
* **Gray-Code Encoding & `$onehot0` Transitions:** Enforces `g_ptr == ((b_ptr >> 1) ^ b_ptr)` and single-bit transitions per clock edge.
* **Overflow / Underflow Gating:** Verifies write/read pointers hold steady when `full && w_en` or `empty && r_en`.
* **Reset Safety:** Confirms pointers and flags reset properly under `wrst` / `r_rst`.
* **Mutual Exclusion:** Proves `!(full && empty)` once out of reset and pointers are settled across both domains.

#### Key Formal Closure Notes
* **Stage-1 Synchronizer Visibility:** Stage-1 outputs (`g_wr_ptr_s1`, `g_rd_ptr_s1`) are exposed alongside stage-2 outputs so settledness checks cover the entire 2-FF pipeline.
* **Async-Cleared Tracking Flags:** `w_flag_settled` and `r_flag_settled` clear asynchronously on `posedge wrst` / `posedge r_rst` to stay aligned with async-reset pointer handlers.
* **1-Step Inductive Invariants:** Explicit continuous assertions tie `full` and `empty` to their Gray-pointer comparisons (using `FULL_MASK` for the inverted top two bits).
* **Clock-Stall Immunity:** Moving invariants from clocked `always @(posedge ...)` blocks into `always @(*)` with explicit shadow registers eliminates `multiclock` induction failures caused by held clocks—leaving `wclk` and `rclk` completely unconstrained under `assume (wrst == r_rst);`.

> **Note:** End-to-end data integrity (`d_in == d_out`) is verified by the UVM scoreboard, while formal verification proves control, pointer, Gray-code, flag, reset, and CDC mutual-exclusion properties.

---

## Author

**Jason Ranjit**
