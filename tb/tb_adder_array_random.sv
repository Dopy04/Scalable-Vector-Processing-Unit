`timescale 1ns/1ps

module tb_adder_array_random;
//Parametritzem el mateix test bench per poder fer diverses
//comprovacions.
    parameter int DATA_WIDTH = 8;
    parameter int NUM_LANES = 4;
    parameter int NUM_TESTS = 100;

//Definim els cables virtuals que arribaran als sumadors
logic [NUM_LANES*DATA_WIDTH-1:0] a;
logic [NUM_LANES*DATA_WIDTH-1:0] b;

logic [NUM_LANES*(DATA_WIDTH+1)-1:0] y;

//Com utilitzarem el metode del golden model, definim un bus 
// on estaran els valors esperats per la comprovació del testbench
logic [NUM_LANES*(DATA_WIDTH+1)-1:0] expected;

//deFINIM aquestes variables que ens permetran, verficar el final el test
//bench
int unsigned vectors_passed = 0;
int unsigned operations_passed = 0;

//La instancia és més sencilla que en el parametritzat, pero
//ens permet fer la instancia directe dels cables virtuals amb el
//nostre modul en RTL.(Propagació jerarquica de parametres)
adder_array#(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_LANES(NUM_LANES)
)dut(
    .a(a),
    .b(b), 
    .y(y)
);

initial begin
    //Amb t seleccionem el test que estem realizant o sigui el numero de la
    //operació que estem fent
    for(int t=0; t<NUM_TESTS; t++) begin;
        //Amb i podem determinar en quina lane s'esta fent aquesta operació
        for(int i=0; i<NUM_LANES; i++) begin
            a[i*DATA_WIDTH+:DATA_WIDTH]= DATA_WIDTH'($urandom());
            b[i*DATA_WIDTH+:DATA_WIDTH]= DATA_WIDTH'($urandom());
    end

    #10

    //Golden model en su explendor
    for (int i = 0; i < NUM_LANES; i++) begin
    
    //Treballem amb int unsigned perque en el cas límit el valor salta per
    //sobre dels 33 bits i així podem guardar el carry
    longint unsigned ref_a;
    longint unsigned ref_b;
    longint unsigned ref_sum;

    //És una descirpció similar al modul on definim una suma directament
    ref_a = a[i*DATA_WIDTH +: DATA_WIDTH];
    ref_b = b[i*DATA_WIDTH +: DATA_WIDTH];

    ref_sum = ref_a + ref_b;

    expected[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)]
        = ref_sum[DATA_WIDTH:0];


   //Marquem la condició perque és vegui quan no coincideixen

    if (y[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)] !==
    expected[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)]) begin

    $fatal(1,"FAIL: Test=%0d Lane=%0d A=%0d B=%0d Y=%0d Expected=%0d",
        t, i, ref_a, ref_b,
        y[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)],
        ref_sum
    );

end

        operations_passed++;
    end  // for de lanes
    vectors_passed++;
end      // for de tests

// Aquí van los $display y $stop;

//El display aquest bonic m'ho ha donat la IA, perque tampoc
//sabia ben bé quins valors utilitzar i com aquests valors funcionen
$display("--------------------------------");
$display("DATA_WIDTH: %0d", DATA_WIDTH);
$display("NUM_LANES: %0d", NUM_LANES);
$display("Vectors passed: %0d", vectors_passed);
$display("Operations passed: %0d", operations_passed);
$display("ALL RANDOM TESTS PASSED");
$display("--------------------------------");
$stop;
end




endmodule