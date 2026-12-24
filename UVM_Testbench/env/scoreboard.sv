class scoreboard extends uvm_scoreboard;
  `uvm_component_utils(scoreboard)

  uvm_tlm_analysis_fifo#(read_item)  read_fifo;
  uvm_tlm_analysis_fifo#(write_item) write_fifo;
  virtual my_interface               vif;

  bit [7:0] exp_q[$];
  bit       valid_rd_d = 1'b0;

  function new(string name = "scoreboard", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    read_fifo  = new("read_fifo", this);
    write_fifo = new("write_fifo", this);
    if (!uvm_config_db#(virtual my_interface)::get(this, "", "vif", vif))
      `uvm_fatal("SCB", "Failed to get vif from config_db")
  endfunction

  virtual task run_phase(uvm_phase phase);
    fork
      // 1. Write capture
      forever begin
        write_item w_item;
        write_fifo.get(w_item);

        if (w_item.w_en && !w_item.full) begin
          exp_q.push_back(w_item.d_in);
          `uvm_info("SCB", $sformatf("Pushed data = 0x%0h, expected queue size = %0d",
                    w_item.d_in, exp_q.size()), UVM_MEDIUM)
        end
      end

      // 2. Read comparison (1-cycle synchronous read latency)
      forever begin
        read_item r_item;
        bit [7:0] exp_data;
        read_fifo.get(r_item);

        if (valid_rd_d) begin
          if (exp_q.size() == 0) begin
            `uvm_error("SCB UNDERFLOW", "Read occurred while expected queue is empty!")
          end else begin
            exp_data = exp_q.pop_front();
            if (r_item.d_out == exp_data)
              `uvm_info("SCB MATCH", $sformatf("MATCH! Expected: 0x%0h, Got: 0x%0h",
                        exp_data, r_item.d_out), UVM_MEDIUM)
            else
              `uvm_error("SCB MISMATCH", $sformatf("MISMATCH! Expected: 0x%0h, Got: 0x%0h",
                         exp_data, r_item.d_out))
          end
        end

        valid_rd_d = (r_item.r_en && !r_item.empty);
      end
          
      forever begin
        @(posedge vif.rst);
        #0;
        write_fifo.flush();
        read_fifo.flush();
        exp_q.delete();
        valid_rd_d = 1'b0;
        `uvm_info("SCB", "Mid-stream reset detected, cleared scoreboard queues", UVM_MEDIUM)
      end
    join
  endtask
endclass