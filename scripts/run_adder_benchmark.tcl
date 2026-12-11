#Carreguem els paquets de Quartus per poder crear el projecte
#i executar les fases de compilació.
load_package project
load_package flow

#Definim quants bits té cada operand i quantes lanes fan la suma en paral·lel.
set width 8
set lanes 8

#Amb info script trobem la carpeta scripts i amb .. pugem a l'arrel del repo.
#Així podem trobar els fitxers RTL des de qualsevol carpeta.
set root [file normalize [file join [file dirname [info script]] ..]]

#Posem l'amplada i el nombre de lanes al nom de la carpeta per guardar
#els resultats de cada configuració en un lloc diferent.
set build_dir [file join $root benchmarks adder_array runs "w${width}_l${lanes}"]

#Creem la carpeta si encara no existeix i hi entrem perquè Quartus
#generi aquí el projecte i els informes.
file mkdir $build_dir
cd $build_dir

#Creem el projecte de la prova. Amb -overwrite el tornem a crear
#si ja n'hi havia un en aquesta carpeta.
project_new adder_array -overwrite

#Triem el model concret de la Cyclone V i indiquem que adder_array
#és el mòdul principal, que instancia un sumador per cada lane.
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CEBA4F23C7
set_global_assignment -name TOP_LEVEL_ENTITY adder_array

#Deixem que Quartus utilitzi fins a quatre processadors i fixem la llavor
#perquè el Fitter parteixi del mateix punt quan repetim la prova.
set_global_assignment -name NUM_PARALLEL_PROCESSORS 4
set_global_assignment -name SEED 1

#Afegim el fitxer del sumador i el de l'array que l'instancia.
set_global_assignment -name SYSTEMVERILOG_FILE \
    [file join $root rtl adder.sv]

set_global_assignment -name SYSTEMVERILOG_FILE \
    [file join $root rtl adder_array.sv]

#Passem els valors de la prova als paràmetres del mòdul principal.
#Cada lane rep la mateixa amplada de bits.
set_parameter -name DATA_WIDTH $width
set_parameter -name NUM_LANES $lanes

#Primer fem l'anàlisi i la síntesi amb map per obtenir la lògica del disseny.
execute_module -tool map

#Després el Fitter col·loca i connecta la lògica a la FPGA.
execute_module -tool fit

#Tanquem el projecte quan s'acaben les dues fases.
project_close
