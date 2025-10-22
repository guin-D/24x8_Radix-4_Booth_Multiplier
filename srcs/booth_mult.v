module booth_mult (clk, rst_n, load, A, B, P);
    parameter A_WIDTH = 24;
    parameter B_WIDTH = 8;
    parameter P_WIDTH = A_WIDTH + B_WIDTH;
  
    input clk, rst_n;
    input load;
    input [A_WIDTH-1:0] A;
    input [B_WIDTH-1:0] B;
    output [P_WIDTH-1:0] P;
  
    //Declare internal signal
    wire [2:0] booth_enc_in;
    wire booth_enc_neg;
    wire booth_enc_A;
    wire booth_enc_2A;
  
    reg [A_WIDTH-1:0] A_out;
    reg [P_WIDTH:0] PB_out;
    
    wire [A_WIDTH:0] A_in, B_in;
    wire [A_WIDTH+1:0] P_out;
    wire [P_WIDTH:0] PB_as, PB_aa, PB_aa_as;
  
    //A_WIDTH-bit Register for Multiplicand A
    always @(posedge clk, negedge rst_n, posedge load)
    begin
        if (~rst_n)
            A_out <= 0;
        else if (load)
            A_out <= A;
//        else 
//            A_out <= A_out;
    end
            
    //(A_WIDTH + B_WIDTH + 1)-bit Register for Product (P) and Multiplier (B)
    always @(posedge clk, negedge rst_n, posedge load)
    begin
        if (~rst_n)
            PB_out <= 0;
        else if (load)
        begin
            PB_out[0] <= 0;
            PB_out[B_WIDTH:1] <= B;
            PB_out[P_WIDTH:B_WIDTH+1] <= 0;
        end
        else
            PB_out <= (PB_aa_as);
    end
  
    //Booth encoder
    booth_encoder be_module (
        .booth_enc_in(booth_enc_in),
        .booth_enc_neg(booth_enc_neg),
        .booth_enc_A(booth_enc_A),
        .booth_enc_2A(booth_enc_2A)
    );
  
    //Shift Right Arithmetic
    assign PB_as = {PB_out[P_WIDTH], PB_out[P_WIDTH:1]};
    assign PB_aa_as = {PB_aa[P_WIDTH], PB_aa[P_WIDTH:1]};
    
    //Add_sub_unit
    add_sub_unit asu_module (
        .A(B_in),
        .B(A_in),
        .SnA(booth_enc_neg),
        .S(P_out)
    );
  
    //Determine output P
    assign booth_enc_in = PB_out[2:0];
    assign A_in = booth_enc_A ? A_out : 
                  booth_enc_2A ? (A_out << 1) : 0;
    assign B_in = PB_as[P_WIDTH:B_WIDTH];
    assign PB_aa = {P_out, PB_as[B_WIDTH-1:0]};
    assign P = PB_out[P_WIDTH:1];
endmodule
