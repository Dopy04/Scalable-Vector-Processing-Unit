module de0_cv_alu (
    input  logic [9:0] SW,
    output logic [7:0] LEDR
);
logic signed [3:0] a;
logic signed [3:0] b;

logic [1:0] opcode;

logic signed [7:0] y;

assign a = SW[3:0];
assign b = SW[7:4];
assign opcode = SW[9:8];

alu #(
    .DATA_WIDTH(4)
) alu_inst (
    .a(a),
    .b(b),
    .opcode(opcode),
    .y(y)
);

assign LEDR = y;
endmodule