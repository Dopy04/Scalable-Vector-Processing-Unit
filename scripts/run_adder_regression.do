
#Si falla un comando directament que aborti i hi ha un break
#que pugui continuar
onerror {abort}
onbreak {resume}

if {![file isdirectory work]} {
    #Declarem la creació de la bibliotea work
    vlib work
}

#Executem les compilacions
vlog -sv rtl/adder.sv
vlog -sv rtl/adder_array.sv
vlog -sv tb/tb_adder_array_random.sv

set num_tests 100
set configs_passed 0
set total_operations 0

foreach width {8 16 32} {
    foreach lanes {1 2 4 8} {

        vsim -onfinish stop -voptargs=+acc \
            -gDATA_WIDTH=$width \
            -gNUM_LANES=$lanes \
            -gNUM_TESTS=$num_tests \
            work.tb_adder_array_random

        run -all

        set vectors [examine -radix unsigned sim:/tb_adder_array_random/vectors_passed]

        set operations [examine -radix unsigned sim:/tb_adder_array_random/operations_passed]

        if {$vectors != $num_tests ||
            $operations != $num_tests * $lanes} {
            error "FAIL: WIDTH=$width LANES=$lanes"
        }

        incr configs_passed
        incr total_operations $operations

        quit -sim
    }
}
puts "================================"
puts "SVPU ADDER REGRESSION RESULTS"
puts "Configurations passed: $configs_passed"
puts "Operations passed: $total_operations"
puts "ALL REGRESSION TESTS PASSED"
puts "================================"
