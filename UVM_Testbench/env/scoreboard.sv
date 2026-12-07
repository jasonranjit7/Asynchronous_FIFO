class scoreboard extends uvm_scoreboard;
  `uvm_component_utils(scoreboard)

  uvm_tlm_analysis_fifo#(read_item) read_fifo;
  uvm_tlm_analysis_fifo#(write_item) write_fifo;

  bit [7:0] exp_q[$];

  function new(string name = "scoreboard", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    read_fifo  = new("read_fifo", this);
    write_fifo = new("write_fifo", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    fork
      forever begin
        write_item w_item;
        write_fifo.get(w_item);

        if (w_item.w_en && !w_item.full) begin
          exp_q.push_back(w_item.d_in);
          `uvm_info("SCB", $sformatf("Pushed data = 0x%0h, expected queue size = %0d", w_item.d_in, exp_q.size()), UVM_MEDIUM)
        end
      end
      forever begin
        read_item r_item;
        
        bit [7:0] exp_data;
        read_fifo.get(r_item);
        if (r_item.r_en && !r_item.empty) begin
          if (exp_q.size() == 0) begin
            `uvm_error("SCB UNDERFLOW", "Read occurred while expected queue is empty!")
          end 
          else begin
            exp_data = exp_q.pop_front();
            if (r_item.d_out == exp_data)
              `uvm_info("SCB MATCH", $sformatf("MATCH! Expected: 0x%0h, Got: 0x%0h", exp_data, r_item.d_out), UVM_MEDIUM)
            else
              `uvm_error("SCB MISMATCH", $sformatf("MISMATCH! Expected: 0x%0h, Got: 0x%0h", exp_data, r_item.d_out))
          end
        end
      end
    join
  endtask
endclass