/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 2
* Αρχείο calc_tb.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

module calc_tb;
  
  reg clk;
  reg btnc;
  reg btnac;
  reg btnl;
  reg btnr;
  reg btnd;
  reg [15:0] sw;
  wire [15:0] led;
  
  calc calc_connection(
    .clk(clk),
    .btnc(btnc),
    .btnac(btnac),
    .btnl(btnl),
    .btnr(btnr),
    .btnd(btnd),
    .sw(sw),
    .led(led)
  );
  
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end
  
  initial begin
    
    $dumpfile("dump.vcd");
    $dumpvars;
    
   // Αρχικοποίηση
    btnc = 0; 
    btnl = 0; 
    btnr = 0; 
    btnd = 0; 
    btnac = 0; 
    sw = 0;
    #10;
    
   // Reset
    btnac = 1; 
    #10; 
    btnac = 0; 
    #10;
    
   // ADD 0x285a
    btnl = 0; 
    btnr = 1; 
    btnd = 0; 
    sw = 16'h285a;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // XOR 0x04c8
    btnl = 1; 
    btnr = 1; 
    btnd = 1; 
    sw = 16'h04c8;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // SRL 0x0005
    btnl = 0; 
    btnr = 0; 
    btnd = 0; 
    sw = 16'h0005;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // NOR 0xa085
    btnl = 1; 
    btnr = 0; 
    btnd = 1; 
    sw = 16'ha085;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // MULT 0x07fe
    btnl = 1;
    btnr = 0; 
    btnd = 0; 
    sw = 16'h07fe;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // SLL 0x0004
    btnl = 0; 
    btnr = 0; 
    btnd = 1; 
    sw = 16'h0004;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // NAND 0xa085
    btnl = 1; 
    btnr = 1; 
    btnd = 0; 
    sw = 16'hfa65;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    // SUB 0xb2e4
    btnl = 0; 
    btnr = 1; 
    btnd = 1; 
    sw = 16'hb2e4;
    #10;
    btnc = 1; 
    #10; 
    btnc = 0; 
    #20;
    
    $finish;
    
  end
  
endmodule