/************************************************************************
* Εργασία Ψηφιακά Συστήματα HW σε Χαμηλά Επίπεδα Λογικήσ I 
* Άσκηση 2
* Αρχείο calc_enc.v
* ΘΕΟΔΩΡΑ ΠΑΓΓΕΙΟΥ
* ΑΕΜ 11021
*************************************************************************/

module calc_enc(
    input wire btnl,
    input wire btnr,
    input wire btnd,
    output wire [3:0] alu_op
);
  
  //alu_op[0]
  wire not_btnl_0, not_btnd_0;
  wire and_out1_0, and_out2_0, and_out3_0;
  
  not g1_0 (not_btnl_0, btnl);
  not g2_0 (not_btnd_0, btnd);
  and g3_0 (and_out1_0, btnl, btnr);
  
  and g4_0 (and_out2_0, not_btnl_0, btnd);
  and g5_0 (and_out3_0, and_out1_0, not_btnd_0);
  
  or g6_0 (alu_op[0], and_out2_0, and_out3_0);
  
  //alu_op[1]
  wire not_btnr_1, not_btnd_1;
  wire or_out_1;
  
  not g1_1 (not_btnr_1, btnr);
  not g2_1 (not_btnd_1, btnd);
  
  or g3_1 (or_out_1, not_btnr_1, not_btnd_1);
  
  and g4_1 (alu_op[1], btnl, or_out_1);
  
  //alu_op[2]
  wire not_btnl_2;
  wire xor_out_2;
  
  wire and_out1_2;
  wire not_out_2;
  
  wire and_out2_2;
  
  not g1_2 (not_btnl_2, btnl);
  xor g2_2 (xor_out_2, btnr, btnd);
  
  and g3_2 (and_out1_2, not_btnl_2, btnr);
  not g4_2 (not_out_2, xor_out_2);
  
  and g5_2 (and_out2_2, btnl, not_out_2);
  
  or g6_2 (alu_op[2], and_out1_2, and_out2_2);
  
  //alu_op[3]
  wire and_out1_3, and_out2_3;
  
  and g1_3 (and_out1_3, btnl, btnr);
  and g2_3 (and_out2_3, btnl, btnd);
  
  or g3_3 (alu_op[3], and_out1_3, and_out2_3);
  
endmodule