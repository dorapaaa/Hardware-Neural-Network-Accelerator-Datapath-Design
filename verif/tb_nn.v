/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 4
* Αρχείο tb_nn.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

`timescale 1ns / 1ps

module tb_nn;

  // 1. Δήλωση Σημάτων και Παραμέτρων
  reg clk;
  reg resetn;
  reg enable;
  reg signed [31:0] input_1;
  reg signed [31:0] input_2;

  // Έξοδοι από το μοντέλο αναφοράς
  wire signed [31:0] final_output;
  wire total_ovf;
  wire total_zero;
  wire [2:0] ovf_fsm_stage;
  wire [2:0] zero_fsm_stage;

  // Μετρητές testbench
  integer pass_count = 0;
  integer test_count = 0;
  integer i; 
  
  // Όρια για τους τα τεστ
  localparam signed [31:0] MAX_POS = 32'h7FFFFFFF; //  2147483647
  localparam signed [31:0] MAX_NEG = 32'h80000000; // -2147483648

  // Μεταβλητή για αποθήκευση του αποτελέσματος αναφοράς
  reg signed [31:0] ref_output;

  // 2. Σύνδεση με το κύκλωμα
  nn uut (
    .input_1(input_1),
    .input_2(input_2),
    .clk(clk),
    .resetn(resetn),
    .enable(enable),
    .final_output(final_output),
    .total_ovf(total_ovf),
    .total_zero(total_zero),
    .ovf_fsm_stage(ovf_fsm_stage),
    .zero_fsm_stage(zero_fsm_stage)
  );
  
  // 3. Ενσωμάτωση του Μοντέλου Αναφοράς
  `include "nn_model.v"
  
  // 4. Δημιουργία Ρολογιού
  always #5 clk = ~clk;
  
  // 5. Task για εκτέλεση ενός Test
  task run_test;
    begin
            @(negedge clk);
            enable = 1;
            @(negedge clk);
            enable = 0;
      
      ref_output = nn_model(input_1, input_2); // αναμενόμενο αποτέλεσμα

      // Περίμενει να τελειώσει το FSM
      wait (uut.current_state == uut.IDLE);
      @(posedge clk);
      
      test_count = test_count + 1;
      // Συγκριση
      if (final_output === ref_output) begin
        pass_count = pass_count + 1;
      end else begin
        // Εκτύπωση Λάθους 
        $display("ERROR at time %0t ns", $time);
        $display("Inputs: input_1 = %d, input_2 = %d", input_1, input_2);
        $display("Circuit Output: %d (0x%h)", final_output, final_output);
        $display("Reference Out : %d (0x%h)", ref_output, ref_output);
        $display("-------------------------------------------------------");
      end
    end
  endtask
  

  // 6. Κύρια Διαδικασία
  initial begin
    
    $dumpfile("dump.vcd"); 
    $dumpvars;             
    
    // Αρχικοποίηση
    clk = 0;
    resetn = 0;
    enable = 0;
    input_1 = 0;
    input_2 = 0;

    $display("--- Simulation Started! ---");

    // Reset
    #20;
    @(negedge clk); 
    resetn = 1;
    
    @(negedge clk);
        enable = 1;
        @(negedge clk);
        enable = 0;
        
    $display("Loading Weights...");
        
    // Περιμένει να τελειώσει το LOAD 
    repeat (20) @(posedge clk);
    
    $display("--- Loading Complete! Starting Tests... ---");

    // Loop για 300 τεστ συνολικά
    for (i = 0; i < 100; i = i + 1) begin
      
          @(negedge clk)
            // Πρώτο τέστ: τυχαίο ζευγος με εύρος [-4096, 4095]
          input_1 = $signed($urandom_range(0, 8191)) - 4096;
          input_2 = $signed($urandom_range(0, 8191)) - 4096;
          run_test();

          @(negedge clk)
            // Δευτερο τεστ: τυχαίο ζευγος για θετικούς
          input_1 = $urandom_range(MAX_POS/2, MAX_POS);
          input_2 = $urandom_range(MAX_POS/2, MAX_POS);
          run_test();

          @(negedge clk)
            // Τρίτο τεστ: τυχαίο ζευγος για αρνητικούς
          input_1 = $urandom_range(MAX_NEG, MAX_NEG/2); 
          input_2 = $urandom_range(MAX_NEG, MAX_NEG/2);
          run_test();
    end
    
    $display("Final Correct Results: %0d / %0d", pass_count, test_count);
    $display("-------------------------------------------------------");
    $finish;

  end
    
endmodule