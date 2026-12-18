module tb_alu;

//Definim en quina unitat de temps fiquem el retrasos 
// i en quina precisió, per tant que es pugui subdividir
timeunit 1ns;
timeprecision 1ps;

localparam int DATA_WIDTH =8 ;
//Definim els valors maxims i minims  amb els que podem
// jugar per la verificació
localparam int MIN_VALUE = -(2**(DATA_WIDTH-1));
localparam int MAX_VALUE = 2**(DATA_WIDTH-1)-1;

logic signed [DATA_WIDTH-1:0] a;
logic signed [DATA_WIDTH-1:0] b;

logic [1:0] opcode;

logic signed [2*DATA_WIDTH-1:0] y;

int tests_passed=0;

alu #(
    .DATA_WIDTH(DATA_WIDTH)
) dut(
    .a(a),
    .b(b),
    .opcode(opcode),
    .y(y)
);

// Tasca per comprovar el funcionament de l'ALU
task automatic check_alu(
    input logic signed [DATA_WIDTH-1:0] a_in,
    input logic signed [DATA_WIDTH-1:0] b_in,
    input logic [1:0] op,
    input logic signed [2*DATA_WIDTH-1:0] expected
);

a=a_in;
b=b_in;
opcode=op;

#10

if(y!==expected) begin
    $fatal(1,"FAIL: A=%0d B=%0d OP=%b Y=%0d EXPECTED=%0d",
    a,b,opcode,y,expected);
end

tests_passed++;

endtask

initial begin
// Proves de l'operació ADD
check_alu(5, 3, 2'b00, 8);
check_alu(-5, 3, 2'b00, -2);
check_alu(127, 127, 2'b00, 254);
check_alu(-128, -128, 2'b00, -256);

// Proves de l'operació SUB
check_alu(3, 8, 2'b01, -5);
check_alu(-5, 3, 2'b01, -8);
check_alu(127, -128, 2'b01, 255);
check_alu(-128, 127, 2'b01, -255);


// Proves de l'operació MUL
check_alu(4, 6, 2'b10, 24);
check_alu(-4, 6, 2'b10, -24);
check_alu(-4, -6, 2'b10, 24);
check_alu(-128, -128, 2'b10, 16384);
check_alu(-128, 127, 2'b10, -16256);
check_alu(0, -128, 2'b10, 0);
check_alu(-5, 3, 2'b11, 0);

//Fem un for que reccori tos els valors de a i b, fins que 
//arribi als seus limits
for (int i = MIN_VALUE; i <= MAX_VALUE; i++) begin
    for (int j = MIN_VALUE; j <= MAX_VALUE; j++) begin

        check_alu(i, j, 2'b00, i+j);
        check_alu(i, j, 2'b01, i-j);
        check_alu(i, j, 2'b10, i*j);
        check_alu(i, j, 2'b11, 0);

    end
end

// Mostrem els resultats de la verificació
$display("Tests passed: %0d", tests_passed);
$stop;
end


endmodule