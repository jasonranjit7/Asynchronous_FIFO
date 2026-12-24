`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

covergroup wr_cg with function sample(bit w_en, bit full, bit [7:0] d_in);
  option.per_instance = 1;

  cp_w_en: coverpoint w_en {
    bins idle   = {1'b0};
    bins active = {1'b1};
  }

  cp_full: coverpoint full {
    bins not_full = {1'b0};
    bins full     = {1'b1};
  }

  cp_din: coverpoint d_in {
    bins zero     = {8'h00};
    bins low      = {[8'h01:8'h7F]};
    bins high     = {[8'h80:8'hFE]};
    bins all_ones = {8'hFF};
  }

  cross_wr_full: cross cp_w_en, cp_full;
endgroup

covergroup rd_cg with function sample(bit r_en, bit empty, bit [7:0] d_out);
  option.per_instance = 1;

  cp_r_en: coverpoint r_en {
    bins idle   = {1'b0};
    bins active = {1'b1};
  }

  cp_empty: coverpoint empty {
    bins not_empty = {1'b0};
    bins empty     = {1'b1};
  }

  cp_dout: coverpoint d_out {
    bins zero     = {8'h00};
    bins low      = {[8'h01:8'h7F]};
    bins high     = {[8'h80:8'hFE]};
    bins all_ones = {8'hFF};
  }

  cross_rd_empty: cross cp_r_en, cp_empty;
endgroup

class coverage extends uvm_component;
  `uvm_component_utils(coverage)

  uvm_analysis_imp_wr#(write_item, coverage) w_imp;
  uvm_analysis_imp_rd#(read_item, coverage)  r_imp;

  wr_cg w_cov;
  rd_cg r_cov;

  function new(string name = "coverage", uvm_component parent = null);
    super.new(name, parent);
    w_cov = new();
    r_cov = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    w_imp = new("w_imp", this);
    r_imp = new("r_imp", this);
  endfunction

  function void write_wr(write_item item);
    w_cov.sample(item.w_en, item.full, item.d_in);
  endfunction

  function void write_rd(read_item item);
    r_cov.sample(item.r_en, item.empty, item.d_out);
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV", $sformatf("Write Coverage = %.2f%%", w_cov.get_inst_coverage()), UVM_MEDIUM)
    `uvm_info("COV", $sformatf("Read Coverage = %.2f%%",  r_cov.get_inst_coverage()), UVM_MEDIUM)
  endfunction

endclass