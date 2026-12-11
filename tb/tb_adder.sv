//Definim una escala de temps per a la simulació, 1ns 
//és la unitat temporal i 1 ps és la pprecisió temporal
`timescale 1ns/1ps

//La declaració de modul no necessita una definició de ports
// ja que el testbench les genera internament
module tb_adder;

//Definim les  variables que representen els cables virtuals
    logic[7:0] a;
    logic[7:0] b;   
    logic[8:0] y;

    // El bit només permés dos estats 0 o 1,
    bit verbose=1'b1; //Definim una variable booleana per a que ens mostri
    //Definim una variable que ens permetra comptar el nombre
    // de proves que hem fet i així comprovar que estigui tot bé.
    int unsigned test_count = 0;
//Definim les conexions amb el nostre modul
    adder dut(
        .a(a),
        .b(b),
        .y(y)
    );

    //El task inicia una tarea, automatic guarda el propi
    //almacenamiento local, despreés ve el nom de la tasca
    // i la definció dels inputs, que són les variables que 
    // volem passar a la tasca
    task automatic check_add(
        input logic [7:0] test_a,
        input logic [7:0] test_b,
        input logic [8:0] expected
    );
    //Així si vairem els valors de a o b, el argument varia 
    // i ja podem fer la comparació amb el resultat esperat
    a=test_a;
    b=test_b;

    #10; //Esperem 10ns per veure el resultat(Només és pot
    // fer amb un bloc task o initial, no amb un assign)

    //Deixem la comprobació dins de la tasca per a que es pugui
    // repetir amb diferents valors, i així no caldrà escriure

    if (y !== expected) begin
         $fatal(1, "FAIL: a=%0d b=%0d y=%0d expected=%0d",
             a, b, y, expected);
    end
    
    //Per cada valor que passi sumara un valor al contador i quan
    //acabi tindrem el ultim valor del test count.
    test_count++;
    if (verbose) begin
         $display("PASS: %0d + %0d = %0d", a, b, y);
    end


    endtask



    //Comencem la simulació amb un bloc inicial
    initial begin
        //Inicialitzem les variables
        // El 8 defineix el numero de bits, 'd la base decimal
        // i el valor després és lo que val

        //En comptes de correr la simulació valor per valor
        //assignem una funció que ho faci tot i així podem
        // provar els límits del nostre modul.

        check_add(8'd25, 8'd30, 9'd55);
        check_add(8'd0,   8'd0,   9'd0);
        check_add(8'd255, 8'd0,   9'd255);
        check_add(8'd255, 8'd1,   9'd256);
        check_add(8'd255, 8'd255, 9'd510);

        verbose = 1'b0;
        //int és un  contador enter de 32 bits, condició de bucle,
        // i el increment marca que ha de fer
        for (int i = 0; i < 256; i++) begin
            for (int j = 0; j < 256; j++) begin
                //Deixem que el check faci la feina i comprovi
                // els valors que deixem del check_add
                //per arrivar al cas límit.
                check_add(i[7:0], j[7:0], 9'(i + j));
            end 
        end

        //Definim una condició per a que si tenim menys del que esperem
        // podem mostrar un error  i sino que ens indique que tot esta pujat.

        if (test_count !== 65541) begin
            $fatal(1, "Incorrect number of tests");
        end

        $display("Total tests passed: %0d", test_count);
        $display("ALL TESTS PASSED");
        
        $stop; //Finalitzem la simulació
    end
endmodule