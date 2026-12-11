`include "read_item.sv"
class read_driver extends uvm_driver#(read_item);
  `uvm_component_utils(read_driver)

  virtual my_interface vif;

  function new(string name = "read_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual my_interface)::get(this, "", "vif", vif))
      `uvm_error("DRV", "error getting vif")
  endfunction

  virtual task run_phase(uvm_phase phase);
    `uvm_info("DRV", "starting driving to dut", UVM_DEBUG)
    vif.r_en <= 1'b0;
    wait(vif.rst == 0);
    forever begin
      seq_item_port.get_next_item(req);
      @(posedge vif.rclk);
      if(vif.rst) begin
        vif.r_en <= 0;
      end
      else
        vif.r_en <= req.r_en;
      seq_item_port.item_done();
    end
  endtask
endclass