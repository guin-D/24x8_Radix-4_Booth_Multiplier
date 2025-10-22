module add_sub_unit (A, B, SnA, S);
    parameter WIDTH = 25;
    input     [WIDTH-1:0] A, B;
    input     SnA;
    output    [WIDTH:0] S;
  
    assign S = (~SnA) ? (A + B) : (A - B);
  
endmodule 
