class write_driver extends uvm_driver#(write_item);
  `uvm_component_utils(write_driver)

  virtual my_interface vif;

  function new(string name = "write_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual my_interface)::get(this, "", "vif", vif))
      `uvm_error("DRV", "error getting vif")
  endfunction

  task run_phase(uvm_phase phase);
    `uvm_info("DRV", "starting driving to dut", UVM_DEBUG)
    vif.w_en <= 1'b0;
    vif.d_in <= '0;
    wait(vif.rst == 0);
    forever begin
      seq_item_port.get_next_item(req);
      if (req.w_en) begin
        // Wait on wclk edges until space opens up in the FIFO
        do @(posedge vif.wclk); while (vif.full);
        vif.w_en <= 1'b1;
        vif.d_in <= req.d_in;
        @(posedge vif.wclk);
        vif.w_en <= 1'b0;
      end
      seq_item_port.item_done();
    end
  endtask
endclass