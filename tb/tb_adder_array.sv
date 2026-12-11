`timescale 1ns/1ps

module tb_adder_array;
//Defnim localment els paramatres del adder, perque si
// s'inancia no pugui varirar i tenim el valor fixe.
localparam int DATA_WIDTH = 8;
localparam int NUM_LANES = 4;

//Definim els cables virtuals que arribaran als sumadors
logic [NUM_LANES*DATA_WIDTH-1:0] a;
logic [NUM_LANES*DATA_WIDTH-1:0] b;

logic [NUM_LANES*(DATA_WIDTH+1)-1:0] y;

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
    //Definim els valorrs de les entrades per poder realitzar el 
    //testbench

    a={8'd255, 8'd100, 8'd255, 8'd100};
    b={8'd50, 8'd75, 8'd1, 8'd20};

    #10; 

    //Si els resultat no són esperats torna els errors
   if (y !== {9'd305, 9'd175, 9'd256, 9'd120}) begin
    $fatal(1, "Vector addition failed");
    end

    for(int i =0; i<NUM_LANES;i++) begin
        $display("Lane %0d: %0d + %0d = %0d", i, a[i*DATA_WIDTH +: DATA_WIDTH], b[i*DATA_WIDTH +: DATA_WIDTH], y[i*(DATA_WIDTH+1) +: (DATA_WIDTH+1)]);

    end
    $display("All tests passed");
    $stop;
end

endmodule