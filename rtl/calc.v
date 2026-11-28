/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 2
* Αρχείο calc.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

`include "alu.v"
`include "calc_enc.v"

module calc(output reg [15:0] led,
            input wire clk,
            input wire btnc,
            input wire btnac,
            input wire btnl,
            input wire btnr,
            input wire btnd,
            input wire [15:0] sw);
  
  reg [15:0] accumulator;
  
  wire [31:0] op1;
  wire [31:0] op2;
  
  // 1. Επέκταση Προσήμου
  assign op1 = {{16{accumulator[15]}}, accumulator};
  assign op2 = {{16{sw[15]}}, sw};
  
  wire [31:0] result;
  wire [3:0] alu_op;
  
  // 2. Σύνδεση Υπομονάδων
  alu alu_connection(
    .op1(op1),
    .op2(op2),
    .alu_op(alu_op),
    .result(result),
    .zero(), 
    .ovf() 
  );
  
  calc_enc enc_connection (
        .btnl(btnl),
        .btnr(btnr),
        .btnd(btnd),
        .alu_op(alu_op)
    );
  
  // 3. Σύγχρονη Λογική Ελέγχου
  always @(posedge clk) begin
    
    if(btnac) begin
      accumulator <= 16'b0;
    end
    
    else if(btnc) begin
      accumulator <= result[15:0];
    end
    
    assign led = accumulator;
    
  end
  
endmodule          