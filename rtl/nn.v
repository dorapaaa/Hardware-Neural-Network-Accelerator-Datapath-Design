/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 4
* Αρχείο nn.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

`include "alu.v"
`include "regfile.v"
`include "mac_unit.v"
`include "rom.v"

module nn(output reg signed [31:0] final_output,
          output reg total_ovf,
          output reg total_zero,
          output reg [2:0] ovf_fsm_stage,
          output reg [2:0] zero_fsm_stage,
          input wire signed [31:0] input_1,
          input wire signed [31:0] input_2,
          input wire clk,
          input wire resetn,
          input wire enable);
  
  // 1. Καταστάσεις FSM
  parameter[2:0] DEACT = 3'd0;
  parameter[2:0] LOAD = 3'd1;
  parameter[2:0] PRE = 3'd2;
  parameter[2:0] INPUT = 3'd3;
  parameter[2:0] OUTPUT = 3'd4;
  parameter[2:0] POST = 3'd5;
  parameter[2:0] IDLE = 3'd6;
  
  reg [2:0] current_state, next_state;
  
  // 2. Εσωτερικά Σήματα
  
  // Μετρητής
  reg [5:0] load_counter; //6 bit για να φτάσει μέχρι το 17 (0x11)
  
  //Ενδιάμεσα Αποτελέσματα
  reg [31:0] inter_1, inter_2;
  reg [31:0] inter_3, inter_4;
  reg [31:0] inter_5;
  
  // Σήματα για Register File
  reg [3:0] rf_rr1, rf_rr2, rf_rr3, rf_rr4;
  reg [3:0] rf_wr1, rf_wr2;             
  reg [31:0] rf_wd1, rf_wd2;                                     
  wire [31:0] rf_rd1, rf_rd2, rf_rd3, rf_rd4;
  reg rf_write; 
  
  // Σήματα για ALU
  reg [31:0] alu1_op1, alu1_op2, alu2_op1, alu2_op2;
  reg [3:0] alu1_cmnd, alu2_cmnd;
  wire [31:0] alu1_res, alu2_res;
  wire alu1_ovf, alu2_ovf, alu1_zero, alu2_zero;
  
  // Σήματα για MAC
  reg [31:0] mac1_op1, mac1_op2, mac1_op3;
  reg [31:0] mac2_op1, mac2_op2, mac2_op3;
  wire [31:0] mac1_res, mac2_res;
  wire m1_zero_mul, m1_zero_add, m1_ovf_mul, m1_ovf_add;
  wire m2_zero_mul, m2_zero_add, m2_ovf_mul, m2_ovf_add;
  
  // Σήματα για ROM
  wire [31:0] rom_dout1, rom_dout2;
  reg [7:0] rom_addr1, rom_addr2;
  
  // 3. Συνδέσεις Υπομονάδων
 
  WEIGHT_BIAS_MEMORY rom_inst (
    .clk(clk),
    .addr1(rom_addr1), // διεύθυνση για φόρτωση
    .addr2(rom_addr2),     
    .dout1(rom_dout1), // εδώ βγαίνουν τα δεδομένα από τη μνήμη
    .dout2(rom_dout2)
  );
  
  regfile #(.DATAWIDTH(32)) my_regfile (
    .clk(clk), .resetn(resetn), .write(rf_write),
    .readReg1(rf_rr1), .readReg2(rf_rr2), .readReg3(rf_rr3), .readReg4(rf_rr4),
    .writeReg1(rf_wr1), .writeReg2(rf_wr2),
    .writeData1(rf_wd1), .writeData2(rf_wd2),
    .readData1(rf_rd1), .readData2(rf_rd2), .readData3(rf_rd3), .readData4(rf_rd4)
  );
    
  alu alu_inst1 ( 
    .op1(alu1_op1), .op2(alu1_op2), 
    .alu_op(alu1_cmnd), 
    .result(alu1_res), 
    .zero(alu1_zero), 
    .ovf(alu1_ovf) 
  );
  
  alu alu_inst2 ( 
    .op1(alu2_op1), 
    .op2(alu2_op2), 
    .alu_op(alu2_cmnd), 
    .result(alu2_res), 
    .zero(alu2_zero), 
    .ovf(alu2_ovf) 
  );
    
  mac_unit mac1 (
    .op1(mac1_op1), .op2(mac1_op2), .op3(mac1_op3),
    .total_result(mac1_res),
    .zero_mul(m1_zero_mul), .zero_add(m1_zero_add), 
    .ovf_mul(m1_ovf_mul), .ovf_add(m1_ovf_add)
  );
  
  mac_unit mac2 (
    .op1(mac2_op1), .op2(mac2_op2), .op3(mac2_op3),
    .total_result(mac2_res),
    .zero_mul(m2_zero_mul), .zero_add(m2_zero_add), 
    .ovf_mul(m2_ovf_mul), .ovf_add(m2_ovf_add)
  );
  
  // 4. Ακολουθιακή Λογική
  wire current_stage_ovf;
  assign current_stage_ovf = alu1_ovf | alu2_ovf | m1_ovf_mul | m1_ovf_add | m2_ovf_mul | m2_ovf_add; //ελέγχει όλες τις μονάδες ταυτόχρονα
  
  always @(posedge clk or negedge resetn) begin
    
    if (!resetn) begin
      current_state <= DEACT;
      load_counter <= 0;
      total_ovf <= 0;
      total_zero <= 0;
      ovf_fsm_stage <= 3'b111;
      zero_fsm_stage <= 3'b111;
      inter_1 <= 0; inter_2 <= 0; inter_3 <= 0; inter_4 <= 0; inter_5 <= 0;
      final_output <= 0;
    end 
    
    else begin
      
      current_state <= next_state; 
      
      if (current_state == LOAD) begin
        load_counter <= load_counter + 1; //για να διαβάσουμε την επόμενη διεύθυνση της ROM στον επόμενο κύκλο
      end
      else if (current_state == DEACT) begin
        load_counter <= 0;
      end
      
      // Μηδενισμός flags στην Εκκίνηση
      if (current_state == IDLE && enable) begin
        total_ovf <= 0;
        total_zero <= 0;
        ovf_fsm_stage <= 3'b111;
      end
      
      if (current_state == PRE) begin
        inter_1 <= alu1_res;
        inter_2 <= alu2_res; //αν δεν αποθηκεύσουμε τώρα το αποτέλεσμα των ALU θα χαθει
      end
      
      if (current_state == INPUT) begin
        inter_3 <= mac1_res;
        inter_4 <= mac2_res; 
      end
      
      if (current_state == OUTPUT) begin
        inter_5 <= mac2_res; 
      end
      
      if (current_state == POST) begin
        final_output <= alu1_res;
      end
      
      if (current_stage_ovf && !total_ovf && current_state != LOAD && current_state != IDLE && current_state != DEACT) begin
        total_ovf <= 1; //εδω δεν χρησιμοποιούμε assign γιατι θέλουμε να μείνει ενεργοποιημένο μεχρι να πατήσουμε reset
      end
      
    end
    
  end
  
  // 5. Συνδιαστική Λογική
  always @(*) begin
    next_state = current_state;
      
    rf_write = 0; 
    rf_rr1 = 0; rf_rr2 = 0; rf_rr3 = 0; rf_rr4 = 0;
    rf_wr1 = 0; rf_wr2 = 0; 
    rf_wd1 = 0; rf_wd2 = 0;
    rom_addr1 = 0; rom_addr2 = 0;
    alu1_op1 = 0; alu1_op2 = 0; alu1_cmnd = 0;
    alu2_op1 = 0; alu2_op2 = 0; alu2_cmnd = 0;
    mac1_op1 = 0; mac1_op2 = 0; mac1_op3 = 0;
    mac2_op1 = 0; mac2_op2 = 0; mac2_op3 = 0;
    

    if (total_ovf) begin
      final_output = 32'hFFFFFFFF; // 32 bit τιμή που αντιστοιχεί στο -1
      next_state = IDLE;
    end 
      
    else begin
        
      case (current_state)
        DEACT: begin
          if (enable) 
            next_state = LOAD;
          end

        LOAD: begin
          // Φόρτωση βαρών από ROM σε Register File
          // Κάθε κύκλος φορτώνει 2 τιμές (λόγω 2 θυρών ROM και 2 θυρών write RegFile)
          rom_addr1 = 8 + (load_counter * 8);     
          rom_addr2 = 8 + (load_counter * 8) + 4; // η ROM δέχεται byte address
          
          if (load_counter > 0) begin
              rf_write = 1;
            
            case (load_counter - 1)
              0: begin rf_wr1 = 4'h2; rf_wr2 = 4'h3; end // shift_bias_1, shift_bias_2
              1: begin rf_wr1 = 4'h4; rf_wr2 = 4'h5; end // weight_1, bias_1
              2: begin rf_wr1 = 4'h6; rf_wr2 = 4'h7; end // weight_2, bias_2
              3: begin rf_wr1 = 4'h8; rf_wr2 = 4'h9; end // weight_3, weight_4
              4: begin rf_wr1 = 4'hA; rf_wr2 = 4'hB; end // bias_3, shift_bias_3
              default: rf_write = 0;
            endcase
            
          end
          else begin
              rf_write = 0; // στον κύκλο 0 δεν γράφουμε, μόνο ζητάμε
          end
                  
                rf_wd1 = rom_dout1;
                rf_wd2 = rom_dout2;

          if (load_counter == 6) 
            next_state = IDLE;
          else 
            next_state = LOAD;
        end
        
        IDLE: begin 
          rf_rr1 = 4'h2; //διευθυνση που φορτώσαμε το shift_bias_1
          rf_rr2 = 4'h3; //διευθυνση που φορτώσαμε το shift_bias_2
          
          if (enable) 
            next_state = PRE;
        end

        PRE: begin
          alu1_op1 = input_1; 
          alu1_op2 = rf_rd1;  //δηλαδή alu1_op2 = shift_bias_1
          alu1_cmnd = 4'b0010; //αριθμητική ολίσθηση δεξιά
          alu2_op1 = input_2; 
          alu2_op2 = rf_rd2;  
          alu2_cmnd = 4'b0010; 
          
          rf_rr1 = 4'h4; //διευθυνση που φορτώσαμε το weight_1
          rf_rr2 = 4'h5; //διευθυνση που φορτώσαμε το bias_1
          rf_rr3 = 4'h6; 
          rf_rr4 = 4'h7; 
           
          // Η current_stage_ovf επηρεάζει μόνο την επόμενη κατάσταση, όχι τις εξόδους
          if (current_stage_ovf) 
            next_state = IDLE;
          else
          next_state = INPUT;
        end
            
        INPUT: begin

          mac1_op1 = inter_1; mac1_op2 = rf_rd1; mac1_op3 = rf_rd2; //inter1*w1 + b1
          mac2_op1 = inter_2; mac2_op2 = rf_rd3; mac2_op3 = rf_rd4; //inter2*w2 + b2

          rf_rr1 = 4'h8; //διευθυνση που φορτώσαμε το weight_3
          rf_rr2 = 4'h9; 
          rf_rr3 = 4'hA; 
          
          if (current_stage_ovf) 
            next_state = IDLE;
          else
          next_state = OUTPUT;
        end

        OUTPUT: begin

          mac1_op1 = inter_3; mac1_op2 = rf_rd1; mac1_op3 = rf_rd3; // inter3*w3 + b3
          mac2_op1 = inter_4; mac2_op2 = rf_rd2; mac2_op3 = mac1_res; // inter4*w4 + mac1
          
          rf_rr1 = 4'hB; //διευθυνση που φορτώσαμε το shift_bias_3

          if (current_stage_ovf) 
            next_state = IDLE;
          else
          next_state = POST;
        end

        POST: begin
                
          alu1_op1 = inter_5; alu1_op2 = rf_rd1; alu1_cmnd = 4'b0011; //αριθμητική ολίσθηση αριστερά

          if (current_stage_ovf) 
            next_state = IDLE;
          else
            next_state = IDLE;
        end
        
        
        default: next_state = DEACT; // default για ασφάλεια
        
      endcase
          
    end
          
  end
  
endmodule