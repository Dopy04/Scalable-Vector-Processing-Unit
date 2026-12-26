#Clock principal de la SVPU
#Ftreball 50MHz

create_clock -name clk -period 20.000 [get_ports {clk}]

#Afegim la incertidumbre al rellotge
derive_clock_uncertainty