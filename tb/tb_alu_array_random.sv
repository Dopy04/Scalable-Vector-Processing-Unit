module tb_alu_array_random #(
    parameter int DATA_WIDTH = 8,
    parameter int NUM_LANES = 4,
    parameter int NUM_TESTS = 100
);

timeunit 1ns;
timeprecision 1ps;

localparam int RESULT_WIDTH = 2*DATA_WIDTH;

logic [NUM_LANES*DATA_WIDTH-1:0] a;
logic [NUM_LANES*DATA_WIDTH-1:0] b;

logic [1:0] opcode;

logic [NUM_LANES*RESULT_WIDTH-1:0] y;

int tests_passed = 0;

// Instancia de l'ALU vectorial
alu_array #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_LANES(NUM_LANES)
) dut (
    .a(a),
    .b(b),
    .opcode(opcode),
    .y(y)
);

// Tasca de verificacio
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
        $fatal(1, "FAIL: OP=%b A=%h B=%h Y=%h EXPECTED=%h",
               opcode, a, b, y, expected);
    end

    tests_passed++;

endtask

// Generacio de vectors aleatoris
initial begin

    logic [NUM_LANES*DATA_WIDTH-1:0] a_random;
    logic [NUM_LANES*DATA_WIDTH-1:0] b_random;
    logic [NUM_LANES*RESULT_WIDTH-1:0] expected;
    logic [1:0] op_test;

    //Fem els càlculs amb longint perquè amb operands de 32 bits
    //la multiplicació pot necessitar els 64 bits
    longint signed a_ref;
    longint signed b_ref;
    longint signed y_ref;

    //Marquem les condicions per les quals no podem avaluar
    // el test_bench
    if (DATA_WIDTH < 1 || DATA_WIDTH > 32 ||
        NUM_LANES < 1 || NUM_TESTS < 1)
        $fatal(1, "Invalid testbench parameters");

    for (int t = 0; t < NUM_TESTS; t++) begin
        //La divisió entre multiples de 4 i tornant el residu
        // ens permet reccore tot una linea de 100 tests aleatoris
        //sense haver de escollir ho nosaltres personalment
        op_test = t % 4;

        for (int i = 0; i < NUM_LANES; i++) begin

            // Generem els operands aleatoris
            //De cada $urandom ens quedem amb els bits que caben a la lane
            a_random[i*DATA_WIDTH +: DATA_WIDTH] = $urandom;
            b_random[i*DATA_WIDTH +: DATA_WIDTH] = $urandom;

            // Interpretem els operands amb signe
            //Amb $signed el bit de més pes del tros torna a fer de signe
            a_ref = $signed(a_random[i*DATA_WIDTH +: DATA_WIDTH]);
            b_ref = $signed(b_random[i*DATA_WIDTH +: DATA_WIDTH]);

            // Model matematic de referencia
            case (op_test)
                2'b00: y_ref = a_ref + b_ref;
                2'b01: y_ref = a_ref - b_ref;
                2'b10: y_ref = a_ref * b_ref;
                default: y_ref = 0;
            endcase

            // Guardem el resultat esperat de cada lane
            expected[i*RESULT_WIDTH +: RESULT_WIDTH] =
                y_ref[RESULT_WIDTH-1:0];

        end

        //Quan ja tenim totes les lanes plenes comprovem el vector sencer
        check_vector(a_random, b_random, op_test, expected);

    end

    $display("DATA_WIDTH = %0d", DATA_WIDTH);
    $display("NUM_LANES = %0d", NUM_LANES);
    $display("Vector tests passed: %0d", tests_passed);
    $display("Lane operations checked: %0d",
             tests_passed*NUM_LANES);

    $stop;

end

endmodule