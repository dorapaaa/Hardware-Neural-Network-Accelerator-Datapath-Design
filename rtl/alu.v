/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 1
* Αρχείο alu.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

module alu(output reg zero,
           output reg signed [31:0] result,
           output reg ovf, 
           input wire signed [31:0] op1, 
           input wire signed [31:0] op2, 
           input wire [3:0] alu_op);
  
  // 1. Ορισμός Κωδικών Πράξεων
  parameter[3:0] ALUOP_AND = 4'b1000;
  parameter[3:0] ALUOP_OR = 4'b1001;
  parameter[3:0] ALUOP_NOR = 4'b1010;
  parameter[3:0] ALUOP_NAND = 4'b1011;
  parameter[3:0] ALUOP_XOR = 4'b1100;
  parameter[3:0] ALUOP_ADD = 4'b0100;
  parameter[3:0] ALUOP_SUB = 4'b0101;
  parameter[3:0] ALUOP_MULT = 4'b0110;
  parameter[3:0] ALUOP_SRL = 4'b0000;
  parameter[3:0] ALUOP_SLL = 4'b0001;
  parameter[3:0] ALUOP_SRA = 4'b0010;
  parameter[3:0] ALUOP_SLA = 4'b0011;
  
  // Προσωρινή Μεταβλητή για τον Πολλαπλασιασμό
  // με διπλάσιο πλάτος για να χωρέσει το γινόμενο 32x32
  reg [63:0] temp_result;
  
  always @(*) begin
    
    // Αρχικοποίηση Τιμών
    result = 32'b0;
    ovf = 1'b0;
    temp_result = 64'b0;
  
    case(alu_op)
      
      // 2. Λογικές Πράξεις
      ALUOP_AND: begin
        result = op1 & op2;
      end
      
      ALUOP_OR: begin
        result = op1 | op2;
      end
      
      ALUOP_NOR: begin
        result = ~(op1 | op2);
      end
      
      ALUOP_NAND: begin
        result = ~(op1 & op2);
      end
      
      ALUOP_XOR: begin
        result = op1 ^ op2;
      end
      
      // 3. Αριθμητικές Πράξεις
      ALUOP_ADD: begin
        result = op1 + op2;
        
        // Έλεγχος Υπερχείλισης για Πρόσθεση
        if(op1[31] == op2[31] && result[31] != op1[31])
          ovf = 1'b1;
        else
          ovf = 1'b0;
        
      end
      
      ALUOP_SUB: begin
        result = op1 - op2;
        
        // Έλεγχος Υπερχείλισης για Αφαίρεση
        if(op1[31] != op2[31] && result[31] != op1[31])
          ovf = 1'b1;
        else
          ovf = 1'b0;
        
      end
      
      ALUOP_MULT: begin
        
        temp_result = op1 * op2;
        result = temp_result[31:0];
        
        // Έλεγχος Υπερχείλισης για Πολλαπλασιασμό
        if(temp_result[63:32] != {32{temp_result[31]}})  // συγκρίνω 32bit με 32bit, όχι 32bit με 1bit
          ovf=1'b1;
        else
          ovf=1'b0;
        
      end
      
      // 4. Πράξεις Ολίσθησης
      ALUOP_SRL: begin
        result = op1 >> op2;
      end
      
      ALUOP_SLL: begin
        result = op1 << op2;
      end
      
      ALUOP_SRA: begin
        result = op1 >>> op2;
      end
      
      ALUOP_SLA: begin
        result = op1 <<< op2;
      end
      
      default: begin
        result = 32'b0;
      end
      
    endcase
    
    if(result == 0)
      zero = 1'b1;
    else
      zero = 1'b0;
    
  end
  
endmodule