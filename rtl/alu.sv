//Declarem el modul com els anteriors casos
module alu #(
    parameter int DATA_WIDTH=8
)(
    input logic signed  [DATA_WIDTH-1:0] a,
    input logic signed  [DATA_WIDTH-1:0] b,
    
    input logic [1:0] opcode,

    output logic signed [2*DATA_WIDTH-1:0] y
);

//Definim els codis de la operació per opcode

localparam logic [1:0] OP_ADD=2'b00;
localparam logic [1:0] OP_SUB=2'b01;
localparam logic [1:0] OP_MUL=2'b10;

//Per fer les operacions volem afegir una quantitat de bits
//per arribar al numero de bits del bus de sortida, en el unsigned
//només els afegiem pero com tenim signed hem de replicar el bit de
//més importancia 

logic signed [2*DATA_WIDTH-1:0] a_ext;
logic signed [2*DATA_WIDTH-1:0] b_ext;

//Definim el resultat de les operacions logaritmiques

logic signed [2*DATA_WIDTH-1:0] add_result;
logic signed [2*DATA_WIDTH-1:0] sub_result;
logic signed [2*DATA_WIDTH-1:0] mul_result;

//Verilog fa la acció de afegir els bits necessaris encara que la
//nostra senyal no ho indiqui així.
assign a_ext=a;
assign b_ext=b;

//Assignem les operacions aritmetiques

assign add_result=a_ext+b_ext;
assign sub_result=a_ext-b_ext;
assign mul_result=a*b;

always_comb begin
    case(opcode)

    OP_ADD: y=add_result;
    OP_SUB: y=sub_result;
    OP_MUL: y=mul_result;
    default : y='0;
    endcase
end



endmodule