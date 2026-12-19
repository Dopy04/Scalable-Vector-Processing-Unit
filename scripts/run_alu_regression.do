#Si falla una comanda, parem el script en aquell punt
onerror {abort}
#Quan el testbench fa $stop, seguim amb les comandes del .do
onbreak {resume}

#Mirem si ja tenim la biblioteca work, que és on guardem el que compilem
if {![file isdirectory work]} {
    #Si la carpeta no existeix, la creem amb vlib
    vlib work
}

# Compilacio
#Amb -sv compilem en SystemVerilog
#Primer la ALU d'una lane, després la vectorial i al final el testbench
vlog -sv rtl/alu.sv
vlog -sv rtl/alu_array.sv
vlog -sv tb/tb_alu_array_random.sv

# Inicialitzem els comptadors
#Fem 100 vectors per cada configuració
set num_tests 100
#Aquí comptem quantes combinacions d'ample i lanes han passat
set configs_passed 0
#Sumem tots els vectors que passen entre totes les configuracions
set total_vectors 0
#Un vector comprova una operació per cada lane, aquí les sumem totes
set total_operations 0

#Provem operands de 8, 16 i 32 bits
foreach width {8 16 32} {
    #Per cada ample provem 1, 2, 4 i 8 lanes, en total 12 configuracions
    foreach lanes {1 2 4 8} {

        #Mostrem quina configuració està corrent al Transcript
        puts "Testing WIDTH=$width LANES=$lanes"

        #Carreguem el testbench que hem compilat a work
        #Amb -onfinish stop la simulació queda carregada si es fa un $finish
        #Amb +acc podem llegir el comptador intern encara que s'optimitzi el disseny
        #Els -g passen l'ample, les lanes i el número de proves al testbench
        #Les barres del final fan que totes les línies siguin una sola comanda
        vsim -onfinish stop -voptargs=+acc \
            -gDATA_WIDTH=$width \
            -gNUM_LANES=$lanes \
            -gNUM_TESTS=$num_tests \
            work.tb_alu_array_random

        #Deixem córrer la simulació fins que el testbench arriba al $stop
        run -all

        #Llegim tests_passed dins del testbench com un número sense signe
        #Aquest comptador només puja quan passa tot el vector
        set vectors [examine -radix unsigned \
            sim:/tb_alu_array_random/tests_passed]

        #Si no han passat tots els vectors, marquem amb quin ample i lanes ha fallat
        if {$vectors != $num_tests} {
            error "FAIL: WIDTH=$width LANES=$lanes"
        }

        #Quan passen tots els vectors sumem una configuració
        incr configs_passed
        #Afegim els vectors que han passat en aquesta configuració
        incr total_vectors $vectors
        #Amb expr multipliquem els vectors pel número de lanes de la configuració
        incr total_operations [expr {$vectors * $lanes}]

        #Tanquem aquesta simulació per poder carregar la següent al mateix ModelSim
        quit -sim
    }
}

puts "================================"
#Mostrem els totals de configuracions, vectors i operacions per lane
puts "SVPU ALU REGRESSION RESULTS"
puts "Configurations passed: $configs_passed"
puts "Vectors passed: $total_vectors"
puts "Lane checks passed: $total_operations"
puts "ALL REGRESSION TESTS PASSED"
puts "================================"