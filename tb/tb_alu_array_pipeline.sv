module tb_alu_array_pipeline;

    timeunit 1ns;
    timeprecision 1ps;

    localparam int DATA_WIDTH = 8;
    localparam int NUM_LANES = 4;
    //Cada lane dona el doble de bits per guardar tot el producte
    localparam int RESULT_WIDTH = 2*DATA_WIDTH;

    logic clk;
    logic rst;
    logic in_valid;
    logic out_valid;
    logic [NUM_LANES*DATA_WIDTH-1:0] a;
    logic [NUM_LANES*DATA_WIDTH-1:0] b;
    logic [1:0] opcode;
    logic [NUM_LANES*RESULT_WIDTH-1:0] y;
    int tests_passed = 0;

    alu_array_pipeline #(
        .DATA_WIDTH(DATA_WIDTH),
        .NUM_LANES(NUM_LANES)
    ) dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .a(a),
        .b(b),
        .opcode(opcode),
        .y(y),
        .out_valid(out_valid)
    );

    //Inicialitzem el relotge a 0, per no tenir un valor X
    initial begin
        clk = 1'b0;
    end

    //Definim que cada 5 ns es inverteix el valors de clk
    //amb això estem definint la nostra frequencia de treball
    always #5 clk = ~clk;

    //Posem les entrades al flanc de baixada perquè ja siguin estables
    //quan el pipeline les guardi al següent flanc de pujada
    task automatic send_vector(
        input logic [NUM_LANES*DATA_WIDTH-1:0] a_test,
        input logic [NUM_LANES*DATA_WIDTH-1:0] b_test,
        input logic [1:0] op_test
    );

        @(negedge clk);

        a = a_test;
        b = b_test;
        opcode = op_test;
        in_valid = 1'b1;

    endtask

    //Mirem la sortida un cicle cada cop, després que s'actualitzin els registres
    //Només comparem y quan esperem que el resultat sigui vàlid
    task automatic check_output(
        input logic [NUM_LANES*RESULT_WIDTH-1:0] expected_y,
        input logic expected_valid
    );

        @(posedge clk);
        #1;

        if (out_valid !== expected_valid)
            $fatal(1, "Pipeline valid error: out_valid=%b expected=%b", out_valid, expected_valid);

        if (expected_valid && (y !== expected_y))
            $fatal(1, "Pipeline result error: y=%h expected=%h", y, expected_y);

        tests_passed++;

    endtask

    //Inicialitzem totes les dades per tal que no comencin en un
    // estat desconegut
    initial begin

        rst      = 1'b1;
        in_valid = 1'b0;

        a        = '0;
        b        = '0;
        opcode   = 2'b00;

        //Mantenim el reset durant dos flancs i esperem 1 ns per llegir els registres
        repeat (2) @(posedge clk);
        #1;

        //Comprovem que el reset neteja la sortida i que no marca cap dada com a vàlida
        if (y !== '0)
            $fatal(1, "Reset failed: y is not zero");

        if (out_valid !== 1'b0)
            $fatal(1, "Reset failed: out_valid is not zero");

        tests_passed++;

        $display("Reset test passed");

        //Traiem el reset al flanc de baixada perquè quedi estable abans del següent posedge
        @(negedge clk);

        rst = 1'b0;

        //Posem positius i negatius a les lanes, la lane 0 queda a la dreta
        a = {-8'sd8, 8'sd10, -8'sd3, 8'sd5};
        b = {-8'sd2, -8'sd4, 8'sd7, 8'sd2};

        opcode = 2'b00;
        in_valid = 1'b1;

        @(posedge clk);
        #1;

        //Al primer flanc guardem a, b i opcode als registres d'entrada
        //encara és massa aviat per tenir el resultat a la sortida
        if (out_valid !== 1'b0)
            $fatal(1, "Pipeline latency error: early result");

        tests_passed++;

        @(negedge clk);

        //Baixem in_valid perquè només entri un vector
        in_valid = 1'b0;
        @(posedge clk);
        #1;

        //Al segon flanc el resultat i out_valid ja surten junts
        if (out_valid !== 1'b1)
            $fatal(1, "Pipeline latency error: missing result");

        if (y !== {-16'sd10, 16'sd6, 16'sd4, 16'sd7})
            $fatal(1, "Pipeline vector addition failed");

        tests_passed++;

        $display("Pipeline addition test passed");

        //Enviem una suma, una resta i un producte en cicles seguits
        //Quan entra un vector nou ha de sortir el resultat de l'anterior

        send_vector(
            {8'sd4, 8'sd3, 8'sd2, 8'sd1},
            {8'sd8, 8'sd7, 8'sd6, 8'sd5},
            2'b00
        );

        check_output('0, 1'b0);

        send_vector(
            {-8'sd8, 8'sd7, -8'sd3, 8'sd10},
            {-8'sd2, -8'sd5, 8'sd2, 8'sd4},
            2'b01
        );

        check_output(
            {16'sd12, 16'sd10, 16'sd8, 16'sd6},
            1'b1
        );

        send_vector(
            {8'sd6, -8'sd5, 8'sd4, -8'sd3},
            {8'sd4, -8'sd3, -8'sd2, 8'sd2},
            2'b10
        );

        check_output(
            {-16'sd6, 16'sd12, -16'sd5, 16'sd6},
            1'b1
        );

        //Deixem un cicle sense entrada vàlida. Encara ha de sortir el producte
        //i al cicle següent out_valid ha de baixar

        @(negedge clk);
        in_valid = 1'b0;

        check_output(
            {16'sd24, 16'sd15, -16'sd8, -16'sd6},
            1'b1
        );

        check_output('0, 1'b0);

        $display("Consecutive operations and bubble tests passed");

        //Activem el reset quan hi ha un vector pendent de sortir
        //Així comprovem que es netegen la sortida i el senyal de validesa

        send_vector(
            {8'sd4, 8'sd3, 8'sd2, 8'sd1},
            {8'sd8, 8'sd7, 8'sd6, 8'sd5},
            2'b00
        );

        check_output('0, 1'b0);

        @(negedge clk);
        rst = 1'b1;
        in_valid = 1'b0;

        check_output('0, 1'b0);

        if (y !== '0)
            $fatal(1, "Reset during processing failed");

        @(negedge clk);
        rst = 1'b0;

        $display("Reset during processing passed");

        //Fem la verificació aleatòria del pipeline
        begin
            logic [NUM_LANES*DATA_WIDTH-1:0] a_random;
            logic [NUM_LANES*DATA_WIDTH-1:0] b_random;

            logic [NUM_LANES*RESULT_WIDTH-1:0] expected_y;
            logic [NUM_LANES*RESULT_WIDTH-1:0] previous_y;

            logic [1:0] op_random;

            logic current_valid;
            logic previous_valid;

            longint signed a_ref;
            longint signed b_ref;
            longint signed y_ref;
            previous_y = '0;
            previous_valid = 1'b0;

            for(int t=0; t<100; t++) begin
                
                //Amb el residu de t anem passant pels quatre opcodes
                op_random=t%4;

                //Cada 5 interacions introduim una bombolla al 
                //pipeline
                current_valid=(t%5!=2);

                for(int i=0; i<NUM_LANES; i++) begin
                    a_random[i*DATA_WIDTH +: DATA_WIDTH] = $urandom;
                    b_random[i*DATA_WIDTH +: DATA_WIDTH] = $urandom;

                    //Agafem els bits de cada lane i els llegim amb signe
                    a_ref = $signed(
                          a_random[i*DATA_WIDTH +: DATA_WIDTH]
                    );

                    b_ref = $signed(
                         b_random[i*DATA_WIDTH +: DATA_WIDTH]
                    );

                    //Fem el càlcul de referència per saber què ha de sortir de la lane
                    case (op_random)
                        2'b00: y_ref = a_ref + b_ref;
                        2'b01: y_ref = a_ref - b_ref;
                        2'b10: y_ref = a_ref * b_ref;

                        default: y_ref = 0;
                    endcase
                    expected_y[i*RESULT_WIDTH +: RESULT_WIDTH] = y_ref;
                end

                if (current_valid) begin
                    send_vector(a_random, b_random, op_random);
                end else begin
                    @(negedge clk);
                    in_valid = 1'b0;
                end

                //Comprovem el vector del cicle anterior i guardem el d'aquest
                //per mirar-lo al següent flanc de pujada
                check_output(previous_y, previous_valid);
                previous_y = expected_y;
                previous_valid = current_valid;
            end

            //Buidem el pipeline
            //Així comprovem l'últim resultat pendent abans que baixi out_valid
            @(negedge clk);
            in_valid = 1'b0;

            check_output(previous_y, previous_valid);
            check_output('0, 1'b0);
            $display("Random pipeline tests passed");
        end
        $display("Tests passed: %0d", tests_passed);
        $stop;
    end
endmodule