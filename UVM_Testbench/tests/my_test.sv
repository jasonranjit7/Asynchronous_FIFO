class my_test extends uvm_test;
  `uvm_component_utils(my_test)

  read_sequence r_seq;
  write_sequence w_seq;
  environment env;

  function new(string name = "my_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    w_seq = write_sequence::type_id::create("w_seq");
    r_seq = read_sequence::type_id::create("r_seq");
    env   = environment::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    print();
    this.set_report_verbosity_level_hier(UVM_HIGH);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    fork
      r_seq.start(env.r_agent.r_seqr);
      w_seq.start(env.w_agent.w_seqr);
    join
    #100;
    phase.drop_objection(this);
  endtask
endclass