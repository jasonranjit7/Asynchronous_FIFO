`ifndef READ_ITEM_SV
`define READ_ITEM_SV
class read_item extends uvm_sequence_item;
  rand  bit r_en;
  bit [7:0] d_out;
  bit empty;
  
  `uvm_object_utils_begin(read_item)
    `uvm_field_int(r_en, UVM_DEFAULT|UVM_DEC)
    `uvm_field_int(d_out, UVM_HEX)
  	`uvm_field_int(empty, UVM_DEC)
  `uvm_object_utils_end
  
  constraint c{
    r_en dist{
      1'b0 := 50,
      1'b1 := 50
    };
  }
  
  function new(string name = "read_item");
    super.new(name);
  endfunction
  
  function void display();
    `uvm_info(get_type_name(), $sformatf("r_en = %b ", r_en), UVM_MEDIUM)
  endfunction
  
  function void display_all();
    `uvm_info(get_type_name(), $sformatf("r_en = %b, d_out = %d, empty = %b ", r_en, d_out, empty), UVM_MEDIUM)
  endfunction
  
endclass
`endif