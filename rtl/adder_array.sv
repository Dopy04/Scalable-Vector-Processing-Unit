module adder_array #(
    parameter int DATA_WIDTH = 8,
    parameter int NUM_LANES = 4
)(

    //Definim la logica de entrada com una agrupació
    // del num lanes per el valors del data width
    input logic [NUM_LANES*DATA_WIDTH-1:0] a,
    input logic [NUM_LANES*DATA_WIDTH-1:0] b,

    output logic [NUM_LANES*(DATA_WIDTH+1)-1:0] y
);

//Variable que utilitzarem per generar estructuras de hardare durant
// la elaboració del disseny, no és un registre , ni consumeix flip-flops, ni memòria, ni res de res,
//només és una variable que ens permetra generar hardware 
genvar i;

//El generate inincialitza la regió de generació de hardware
//funciona de forma similar a un for , per la estructura
generate
    for(i=0; i<NUM_LANES; i++) begin: gen_lanes
        adder #(
            .DATA_WIDTH(DATA_WIDTH)
        // La definició de u_adder ens permetrea instanciar
        //cada una del numero de lanes que es equivalent al numero
        // de sumador que tenim, el index i indica en quin sumador
        // ens trobem
        ) u_adder (
            .a(a[i*DATA_WIDTH +: DATA_WIDTH]),
            .b(b[i*DATA_WIDTH +: DATA_WIDTH]),
            .y(y[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)])
        );
    end
endgenerate
endmodule
