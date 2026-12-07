`ifndef WRITE_ITEM_SV
`define WRITE_ITEM_SV
class write_item extends uvm_sequence_item;
  rand  bit w_en;
  rand bit [7:0] d_in;
  bit full;
  
  `uvm_object_utils_begin(write_item)
  `uvm_field_int(w_en, UVM_DEFAULT|UVM_DEC)
  `uvm_field_int(d_in, UVM_HEX)
  `uvm_field_int(full, UVM_DEC)
  `uvm_object_utils_end
  
  function new(string name = "write_item");
    super.new(name);
  endfunction
  
  constraint c{
    d_in >5;
  }
  
  function void display();
    `uvm_info(get_type_name(), $sformatf("w_en = %b ,d_in = %d ", w_en, d_in), UVM_MEDIUM)
  endfunction
  
  function void display_all();
    `uvm_info(get_type_name(), $sformatf("w_en = %b ,d_in = %d, full = %b ", w_en, d_in, full), UVM_MEDIUM)
  endfunction
  
endclass
`endif