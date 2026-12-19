module tb_alu_array;

timeunit 1ns;
timeprecision 1ps;

localparam int DATA_WIDTH = 8;
localparam int NUM_LANES = 4;
//Aquest parametre ens permetra simploficcar calcúls
//a la sortida
localparam int RESULT_WIDTH = 2*DATA_WIDTH;
logic [NUM_LANES*DATA_WIDTH-1:0] a;
logic [NUM_LANES*DATA_WIDTH-1:0] b;

logic [1:0] opcode;

logic [NUM_LANES*RESULT_WIDTH-1:0] y;

int tests_passed = 0;

alu_array #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_LANES(NUM_LANES)
) dut (
    .a(a),
    .b(b),
    .opcode(opcode),
    .y(y)
);

//Generem una tasca que ens permetrà validar diversors valors
// per la nostra alu vectorial
task automatic check_vector(
    input logic [NUM_LANES*DATA_WIDTH-1:0] a_in,
    input logic [NUM_LANES*DATA_WIDTH-1:0] b_in,
    input logic [1:0] op,
    input logic [NUM_LANES*RESULT_WIDTH-1:0] expected
);

    a = a_in;
    b = b_in;
    opcode = op;

    #10;
if (y !== expected) begin
    $fatal(1, "FAIL: OP=%b Y=%h EXPECTED=%h",
           opcode, y, expected);
end

tests_passed++;

endtask

initial begin

    // ADD
    check_vector(
        {8'sd6, -8'sd3, 8'sd4, 8'sd2},
        {-8'sd2, 8'sd5, 8'sd2, 8'sd3},
        2'b00,
        {16'sd4, 16'sd2, 16'sd6, 16'sd5}
    );

    // SUB
    check_vector(
        {8'sd6, -8'sd3, 8'sd4, 8'sd2},
        {-8'sd2, 8'sd5, 8'sd2, 8'sd3},
        2'b01,
        {16'sd8, -16'sd8, 16'sd2, -16'sd1}
    );

    // MUL
    check_vector(
        {8'sd6, -8'sd3, 8'sd4, 8'sd2},
        {-8'sd2, 8'sd5, 8'sd2, 8'sd3},
        2'b10,
        {-16'sd12, -16'sd15, 16'sd8, 16'sd6}
    );

    // Reserved opcode
    check_vector(
        {8'sd6, -8'sd3, 8'sd4, 8'sd2},
        {-8'sd2, 8'sd5, 8'sd2, 8'sd3},
        2'b11,
        64'd0
    );

    // ADD - Boundary values
    check_vector(
        {8'sh80, 8'sd127, 8'sh80, 8'sd127},
        {8'sh80, 8'sh80, 8'sd127, 8'sd127},
        2'b00,
        {-16'sd256, -16'sd1, -16'sd1, 16'sd254}
    );

    // SUB - Boundary values
    check_vector(
        {8'sh80, 8'sd127, 8'sh80, 8'sd127},
        {8'sh80, 8'sh80, 8'sd127, 8'sd127},
        2'b01,
        {16'sd0, 16'sd255, -16'sd255, 16'sd0}
    );

    // MUL - Boundary values
    check_vector(
        {8'sh80, 8'sd127, 8'sh80, 8'sd127},
        {8'sh80, 8'sh80, 8'sd127, 8'sd127},
        2'b10,
        {16'sd16384, -16'sd16256,
         -16'sd16256, 16'sd16129}
    );

    $display("Vector tests passed: %0d", tests_passed);

    $stop;

end

endmodule