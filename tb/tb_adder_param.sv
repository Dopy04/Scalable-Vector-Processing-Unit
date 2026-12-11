`timescale 1ns/1ps

module tb_adder_param;

//Definim un els cables virtuals de un sumador
// de 8 bits
logic [7:0] a8;
logic [7:0] b8;
logic [8:0] y8;

//Definim un els cables virtuals de un sumador
// de 16 bits

logic [15:0] a16;
logic [15:0] b16;
logic [16:0] y16;


//A continuació haurem de instanciar el adder el modul rtl
// per poder acabar el testbench, i així poder fer les comprovacions de que el
// sumador funciona correctament, i que el testbench també funciona correctament.

adder#(
    .DATA_WIDTH(8) 
)dut8(
        .a(a8),
        .b(b8),
        .y(y8)
    );

adder#(
    .DATA_WIDTH(16)
)dut16(
        .a(a16),
        .b(b16),
        .y(y16)
    );


//Inicialitzem amb initial begin per poder fer les proves corresponents
// i provar els dos adders

initial begin
    // Definim els valors les dos adders per fer les proves

    a8=8'd255;
    b8=8'd1;
    
    a16=16'd65535;
    b16=16'd1;

    #10; //Esperem 10ns per veure el resultat(Només és pot
    // fer amb un bloc task o initial, no amb un assign)

    //Definim les condicions de error del testbench perque ens 
    // pugui dir si estem fent algo incorrectament

    if(y8!==9'd256) begin
        $fatal(1, "FAIL: a8=%0d b8=%0d y8=%0d expected=%0d",
            a8, b8, y8, 9'd256);
    end

    if(y16!==17'd65536) begin
        $fatal(1, "FAIL: a16=%0d b16=%0d y16=%0d expected=%0d",
            a16, b16, y16, 17'd65536);
    end


$display("8-bit adder: %0d + %0d = %0d", a8, b8, y8);
$display("16-bit adder: %0d + %0d = %0d", a16, b16, y16);

$display("All tests passed!");

$stop;

end
endmodule