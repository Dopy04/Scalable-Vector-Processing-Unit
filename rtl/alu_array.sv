module alu_array #(
    parameter int DATA_WIDTH =8,
    parameter int NUM_LANES=4
)(
    input logic [NUM_LANES*DATA_WIDTH-1:0] a,
    input logic [NUM_LANES*DATA_WIDTH-1:0] b,

    //Passem el mateix opcode a totes les lanes i així fan la mateixa
    //operació amb els seus valors de a i b
    input logic [1:0] opcode,

    output logic [NUM_LANES*2*DATA_WIDTH-1:0] y
);

//Els conceptes per la alu vectorial són identics al 
//sumador o adder vectorial, podem instanciar la alu, per 
//generarles segons el nostre NUM_LANES
genvar i;
generate
    for(i=0;i<NUM_LANES;i++) begin :gen_alu
    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    )alu_inst(
        //Amb +: agafem DATA_WIDTH bits a partir de i*DATA_WIDTH
        //Així la lane 0 agafa els bits de menys pes de a i b
        .a(a[i*DATA_WIDTH +: DATA_WIDTH]),
        .b(b[i*DATA_WIDTH +: DATA_WIDTH]),
        .opcode(opcode),
        //A la sortida saltem el doble de bits per guardar tot el producte
        .y(y[i*2*DATA_WIDTH +: 2*DATA_WIDTH])
    ); 
    end
endgenerate
endmodule
