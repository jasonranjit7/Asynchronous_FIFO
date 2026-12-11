`include "read_item.sv"
class read_monitor extends uvm_monitor;
  `uvm_component_utils(read_monitor)

  read_item req;
  virtual my_interface vif;
  uvm_analysis_port#(read_item) mon_exp;

  function new(string name = "read_monitor", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon_exp = new("mon_exp", this);
    if (!uvm_config_db#(virtual my_interface)::get(this, "", "vif", vif))
      `uvm_fatal("MON", "couldnt get vif")
  endfunction

  task run_phase(uvm_phase phase);
    //bit valid_rd_d = 0;
    `uvm_info("MON", "starting receiving results from dut", UVM_DEBUG)
    wait(vif.rst == 0);
    forever begin
      @(negedge vif.rclk);
      if (!vif.rst) begin
        req = read_item::type_id::create("req");
        req.r_en  = vif.r_en;
        req.empty = vif.empty;
        req.d_out = vif.d_out;
        //req.display_all();
        mon_exp.write(req);
      end
    end
  endtask
endclass