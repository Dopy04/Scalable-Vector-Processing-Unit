//El # indica una llista de parametres configurables
module adder #(
    //Declarem una variable int de 32 bits, que ens permetra 
    //parametritzar el nostre adder i posterior coses
    parameter int DATA_WIDTH = 8
)(
    input logic [DATA_WIDTH-1:0] a,
    input logic [DATA_WIDTH-1:0] b,
    output logic [DATA_WIDTH:0] y
);
//Defineix el asssign que el canvi d'una entrada
//ha de produir el canvi d'una sortida també

//1'b0 és un bit de valor 0, per tant la {}, exten
// la concatenació perque sigui de 9 bits,és una sumaa adaptada

assign y={1'b0,a}+{1'b0,b};
endmodule

