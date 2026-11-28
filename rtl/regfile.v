/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 3
* Αρχείο regfile.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

module regfile#(parameter DATAWIDTH = 32)
  (output wire [DATAWIDTH-1:0] readData1, // wire για χρήση assign
   output wire [DATAWIDTH-1:0] readData2,
   output wire [DATAWIDTH-1:0] readData3,
   output wire [DATAWIDTH-1:0] readData4,
   input wire clk,
   input wire resetn,
   input wire [3:0] readReg1,
   input wire [3:0] readReg2,            
   input wire [3:0] readReg3,
   input wire [3:0] readReg4,
   input wire [3:0] writeReg1,
   input wire [3:0] writeReg2,
   input wire [DATAWIDTH-1:0] writeData1,
   input wire [DATAWIDTH-1:0] writeData2,
   input wire write
  );
  
  // 1. Δήλωση Μνήμης
  reg [DATAWIDTH-1:0] registers [15:0];
  
  always @(posedge clk or negedge resetn) begin
    
    integer i;
    
    // 2. Ασύγχρονο Reset
    if(!resetn) begin
      
      for(i = 0; i < 16; i = i+1) begin
        registers[i] <= {DATAWIDTH{1'b0}};
      end
      
    end
    
    // 3. Σύγχρονη Εγγραφή
    else begin
      
      if(write) begin
        registers[writeReg1] <= writeData1;
        registers[writeReg2] <= writeData2;
      end
      
    end
        
  end
  
  // 4. Συνδυαστική Ανάγνωση
  // Tα δεδομένα εξάγονται μόλις αλλάξει η διεύθυνση, χωρίς να περιμένουν το ρολόι
  assign readData1 = registers[readReg1];
  assign readData2 = registers[readReg2];
  assign readData3 = registers[readReg3];
  assign readData4 = registers[readReg4];
  
endmodule