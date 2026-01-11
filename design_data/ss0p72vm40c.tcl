##### corner file #####################3

####Raven SOC ######

###### ff0p88vm40c constraints#####

set_parasitic_parameters -early_spec minTLU -late_spec minTLU -early_temperature -40 -late_temperature -40 -corners {ss0p72vm40c}

set_voltage 0.72  -object_list VDD
set_voltage 0.00  -object_list VSS
set_voltage 0.6  -object_list VDDo


set_operating_conditions -max ss0p72v125c -min ss0p72vm40c


