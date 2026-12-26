module alu_array_pipeline #(
    parameter int DATA_WIDTH=8,
    parameter int NUM_LANES=4
)(
    //El primer cop que introduim una senyal clk, rst i in_valid,
    //la senyal in_valid ens deixa saber si són valids els operands,
    // i la out valid es lo mateix pero per la sortida, aqueste
    //senyals donen un cicle de rellotge per validar les dades

    input logic clk,
    input logic rst,
    input logic in_valid,

    //Aquests són inputs que ja vam declarar a la ALU-array
    input logic [NUM_LANES*DATA_WIDTH-1:0] a,
    input logic [NUM_LANES*DATA_WIDTH-1:0] b,
    input logic [1:0] opcode,
    output logic [NUM_LANES*2*DATA_WIDTH-1:0] y,

    output logic out_valid
);

    //Definim els registres per a que es puguin utilizar, per
    //generar el sistema sequencial
    logic [NUM_LANES*DATA_WIDTH-1:0] a_reg;
    logic [NUM_LANES*DATA_WIDTH-1:0] b_reg;
    logic [1:0] opcode_reg;
    logic valid_reg;

    //Aquest resultat transporta el resultat de la alu combinacional
    // als registres de sortida 
    logic [NUM_LANES*2*DATA_WIDTH-1:0] y_comb;

    //Definim que la logica sera sequencia i per tant es 
    // moura amb cada cicle de rellotge
    always_ff @( posedge clk ) begin 

        //Definim la execució del RST, per flanc alt, omple
        // els valors del registre amb 0 (neteja)
        if (rst) begin
            a_reg <= '0;
            b_reg <='0;
            opcode_reg <='0;
            valid_reg<='0;
        end

        else begin
            //Definim la senyal de validessa
            valid_reg <= in_valid;

            if(in_valid) begin
                a_reg <=a;
                b_reg<=b;
                opcode_reg<=opcode;
            end

        end
        
    end

//Aqui  basicament instaciem la alu, per aque operi combinacionalment
//amb les dades sequencias qeu li donene els registres de entrada
alu_array #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_LANES(NUM_LANES)
) u_alu_array (
    .a(a_reg),
    .b(b_reg),
    .opcode(opcode_reg),
    .y(y_comb)
);

//A continuació haurem de definir el treball dels registres de sortida
always_ff @(posedge clk) begin

    if (rst) begin
        y         <= '0;
        out_valid <= 1'b0;
    end

    else begin
        out_valid <= valid_reg;

        if (valid_reg) begin
            y <= y_comb;
        end
    end

end

endmodule