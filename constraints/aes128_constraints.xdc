# ============================================================================
# AES-128 constraints
# ============================================================================

# Clock principal:
create_clock -name clock -period 4 [get_ports clock]

# Incerteza de clock para cobrir skew de clock gating e árvore de clock
set_clock_uncertainty -setup 0.09 [all_clocks]
set_clock_uncertainty -hold  0.04 [all_clocks]

############################################################
# Input delays
############################################################
set data_inputs [remove_from_collection [all_inputs] [get_ports {clock nreset}]]

set_input_delay -clock clock -max 0.400 $data_inputs
set_input_delay -clock clock -min 0.200 $data_inputs

############################################################
# Output delays
############################################################
set_output_delay -clock clock -max 0.400 [all_outputs]
set_output_delay -clock clock -min 0.000 [all_outputs]

############################################################
# Reset
############################################################
set_false_path -from [get_ports nreset]
