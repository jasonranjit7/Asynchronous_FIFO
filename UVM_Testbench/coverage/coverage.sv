`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

class coverage extends uvm_component;
  `uvm_component_utils(coverage)

  uvm_analysis_imp_wr#(write_item, coverage) w_imp;
  uvm_analysis_imp_rd#(read_item, coverage)  r_imp;

  static bit       s_w_en;
  static bit       s_full;
  static bit [7:0] s_d_in;

  static bit       s_r_en;
  static bit       s_empty;
  static bit [7:0] s_d_out;

  covergroup wr_cg;
    option.per_instance = 1;

    cp_w_en: coverpoint s_w_en {
      bins idle   = {1'b0};
      bins active = {1'b1};
    }

    cp_full: coverpoint s_full {
      bins not_full = {1'b0};
      bins full     = {1'b1};
    }

    cp_din: coverpoint s_d_in {
      bins zero     = {8'h00};
      bins low      = {[8'h01:8'h7F]};
      bins high     = {[8'h80:8'hFE]};
      bins all_ones = {8'hFF};
    }

    cross_wr_full: cross cp_w_en, cp_full;
  endgroup

  covergroup rd_cg;
    option.per_instance = 1;

    cp_r_en: coverpoint s_r_en {
      bins idle   = {1'b0};
      bins active = {1'b1};
    }

    cp_empty: coverpoint s_empty {
      bins not_empty = {1'b0};
      bins empty     = {1'b1};
    }

    cp_dout: coverpoint s_d_out {
      bins zero     = {8'h00};
      bins low      = {[8'h01:8'h7F]};
      bins high     = {[8'h80:8'hFE]};
      bins all_ones = {8'hFF};
    }

    cross_rd_empty: cross cp_r_en, cp_empty;
  endgroup

  function new(string name = "coverage", uvm_component parent = null);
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
    s_w_en = item.w_en;
    s_full = item.full;
    s_d_in = item.d_in;
    wr_cg.sample();
  endfunction

  function void write_rd(read_item item);
    s_r_en  = item.r_en;
    s_empty = item.empty;
    s_d_out = item.d_out;
    rd_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV", $sformatf("Write Coverage = %.2f%%", wr_cg.get_inst_coverage()), UVM_MEDIUM)
    `uvm_info("COV", $sformatf("Read Coverage = %.2f%%",  rd_cg.get_inst_coverage()), UVM_MEDIUM)
  endfunction

endclass