class environment extends uvm_env;
  `uvm_component_utils(environment)
  
  scoreboard scb;
  coverage cov;
  read_agent r_agent;
  write_agent w_agent;
  
  function new(string name = "environment", uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cov = coverage::type_id::create("cov", this);
    scb = scoreboard::type_id::create("scb", this);
    r_agent = read_agent::type_id::create("r_agent", this);
    w_agent = write_agent::type_id::create("w_agent", this);
    
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    
    //monitor to scoreboard
    r_agent.r_mon.mon_exp.connect(scb.read_fifo.analysis_export);
    w_agent.w_mon.mon_exp.connect(scb.write_fifo.analysis_export);
    
    //monitor to coverage
    w_agent.w_mon.mon_exp.connect(cov.w_imp);
    r_agent.r_mon.mon_exp.connect(cov.r_imp);
  endfunction
  
endclass