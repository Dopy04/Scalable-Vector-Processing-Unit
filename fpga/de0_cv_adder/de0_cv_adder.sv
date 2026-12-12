module de0_cv_adder (
    input  logic [7:0] SW,
    output logic [4:0] LEDR
);

adder #(
    .DATA_WIDTH(4)
) u_adder (
    .a(SW[3:0]),
    .b(SW[7:4]),
    .y(LEDR[4:0])
);

endmodule