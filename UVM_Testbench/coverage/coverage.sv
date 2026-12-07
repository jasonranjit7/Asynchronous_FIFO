`uvm_analysis_imp_decl(_wr) 
`uvm_analysis_imp_decl(_rd)
`include "write_item.sv"
`include "read_item.sv"
class coverage extends uvm_component;
  `uvm_component_utils(coverage)
  
  uvm_analysis_imp_wr#(write_item, coverage) w_imp;
  uvm_analysis_imp_rd#(read_item, coverage) r_imp;
  
  write_item w_item;
  read_item r_item;
  
  covergroup wr_cg;
    option.per_instance = 1;
    cp_w_en: coverpoint w_item.w_en{
      bins idle = {1'b0};
      bins active = {1'b1};
    }
    
    cp_full: coverpoint w_item.full{
      bins not_full = {1'b0};
      bins full = {1'b1};
    }
    
    cp_din: coverpoint w_item.d_in{
      bins zero = {'0};
      bins low = {['h01:'h7F]};
      bins high = {['h80: 'hFE]};
      bins all_ones = {'hFF};
    } 
    cross_wr_full: cross cp_w_en, cp_full;
  endgroup
  
  covergroup rd_cg;
    option.per_instance = 1;
    cp_r_en: coverpoint r_item.r_en{
      bins idle = {1'b0};
      bins active = {1'b1};
    }
    
    cp_empty: coverpoint r_item.empty{
      bins not_empty = {1'b0};
      bins empty = {1'b1};
    }
    
    cp_dout: coverpoint r_item.d_out{
      bins zero = {'0};
      bins low = {['h01:'h7F]};
      bins high = {['h80: 'hFE]};
      bins all_ones = {'hFF};
    } 
    cross_rd_full: cross cp_r_en, cp_empty;
  endgroup
  
  function new(string name = "coverage", uvm_component parent);
    super.new(name, parent);
    wr_cg = new();
    rd_cg = new();
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    w_imp = new("w_imp", this);
    r_imp = new("r_imp", this);
  endfunction
  
  function void write_wr(write_item item);
    w_item = item;
    wr_cg.sample();
  endfunction
  
  function void write_rd(read_item item);
    r_item = item;
    rd_cg.sample();
  endfunction
  
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
//     `uvm_info("COV", $sformatf("d_in Coverage = %.2f%%", wr_cg.cp_din.get_inst_coverage()), UVM_MEDIUM)
//     `uvm_info("COV", $sformatf("Write w_en Coverage = %.2f%%", wr_cg.cp_w_en.get_inst_coverage()), UVM_MEDIUM)

    `uvm_info("COV", $sformatf("Write Coverage = %.2f%%", wr_cg.get_inst_coverage()), UVM_MEDIUM)
    `uvm_info("COV", $sformatf("Read Coverage = %.2f%%", rd_cg.get_inst_coverage()), UVM_MEDIUM)
  endfunction
  
endclass
  
  
