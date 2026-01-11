set_host_options -max_cores 4

source -echo ../scripts/design_setup.tcl

set REPORT_QOR 1

set PREVIOUS_STEP floorplan

set CURRENT_STEP powerplan

open_lib ${DESIGN_LIBRARY}

copy_block -from ${DESIGN_NAME}/${PREVIOUS_STEP} -to ${DESIGN_NAME}/${CURRENT_STEP}

current_block ${DESIGN_NAME}/${CURRENT_STEP}

link_block

set_svf ${OUTPUTS_DIR}/${DESIGN_NAME}.${CURRENT_STEP}.svf

set_attr [get_lib_cells */*TIE*] dont_touch false

set_lib_cell_purpose -include optimization [get_lib_cells */*TIE*]

####################################
power plan
####################################

#remove_pg_strategies -all
#remove_pg_patterns -all
#remove_pg_regions -all
#remove_pg_via_master_rules -all
#remove_pg_strategy_via_rules -all

remove_routes -net_types {power ground} -ring -stripe -macro_pin_connect -lib_cell_pin_connect

connect_pg_net

#connect_pg_net -net VDD [get_pin bound*/VDD]
#connect_pg_net -net VSS [get_pin bound*/VSS]

###########################################
creating the Mesh 
###########################################
#0.12 #4.8 pitch #1.6 offset
      #7{7 floting} #3 
      #10  {4}        #4.5

create_pg_mesh_pattern mesh_pattern \
   -layers {{{vertical_layer: M9} {width: 0.12}\
             {pitch:10} {spacing:interleaving} {offset:3.5}}\
            {{horizontal_layer: M8} {width: 0.127}\
             {pitch:12} {spacing:interleaving} {offset:3.5}}}\
   -via_rule {{intersection :adjacent} {via_master:default}}

set_pg_strategy M8M9_mesh \
   -pattern {{name: mesh_pattern} \
             {nets:VDD VDDo VSS}} -core -extension {{nets:VDD VDDo VSS} {side:2} \
		{direction:B} {stop:design_boundary_and_generate_pin}}

compile_pg -strategies M8M9_mesh


##########################################
#creating the Rails 
##########################################

create_pg_std_cell_conn_pattern rail_pattern -layers M1 

set_pg_strategy M1_rails -core \
   -pattern {{name: rail_pattern}{nets:VDD VSS}}

compile_pg -strategies M1_rails

                      
#create_pg_vias -nets {VDD VSS VDDo} -from_layers M1 -to_layers M9 -drc no_check


##########################################
 checks 
##########################################

check_pg_drc

check_pg_connectivity

check_pg_missing_vias

#########################
sanity checks
############################

report_pvt

report_design_mismatch 

check_netlist

check_timing

report_units

###### Report_qor ####

set CURRENT_STEP init_design 

if {$REPORT_QOR} {
	redirect ../reports/${CURRENT_STEP}/qor {source ../scripts/report_qor.tcl}
}

#######################

save_block -as fpu_mul/powerplan

save_lib

close_block

close_lib

exit