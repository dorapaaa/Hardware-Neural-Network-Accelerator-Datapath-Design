/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 4
* Αρχείο mac_unit.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

module mac_unit(output reg signed [31:0] total_result,
                output reg zero_mul,
                output reg zero_add,
                output reg ovf_mul,
                output reg ovf_add,
                input wire signed [31:0] op1,
                input wire signed [31:0] op2,
                input wire signed [31:0] op3);
  
  wire [31:0] mul_result;
  
  // 1. Πολλαπλασιαστής
  alu alu_multiplier(
    .op1(op1),
    .op2(op2),
    .alu_op(4'b0110), //ALU_MULT
    .result(mul_result),
    .zero(zero_mul),
    .ovf(ovf_mul)
  );
  
  // 2. Αθροιστής
  alu alu_adder(
    .op1(mul_result),
    .op2(op3),
    .alu_op(4'b0100), //ALU_ADD
    .result(total_result),
    .zero(zero_add),
    .ovf(ovf_add)
  );
    
endmodule