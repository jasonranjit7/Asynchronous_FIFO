`ifndef FIFO_PKG_SV
`define FIFO_PKG_SV

package fifo_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // 1. Data Items / Transactions
  `include "seq_item/write_item.sv"
  `include "seq_item/read_item.sv"

  // 2. Drivers & Monitors
  `include "agents/write_agent/write_driver.sv"
  `include "agents/read_agent/read_driver.sv"
  `include "agents/write_agent/write_monitor.sv"
  `include "agents/read_agent/read_monitor.sv"

  // 3. Agents
  `include "agents/write_agent/write_agent.sv"
  `include "agents/read_agent/read_agent.sv"

  // 4. Scoreboard
  `include "env/scoreboard.sv"

  // 5. Environment
  `include "env/environment.sv"

  // 6. Sequences & Virtual Sequences
  `include "seqs/write_seq.sv"
  `include "seqs/read_seq.sv"
  `include "seqs/virtual_seq.sv"

  // 7. Tests
  `include "tests/my_test.sv"
  `include "tests/rand_test.sv"

endpackage : fifo_pkg

`endif
