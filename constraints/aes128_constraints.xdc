
# ============================================================================
# AES-128 constraints
# Target frequency:700 MHz
# Clock period: 1.428 ns
# ============================================================================

# Clock principal: 700 MHz
create_clock -name clock -period 1.428 [get_ports clock]

############################################################
# Input delays
############################################################

set_input_delay -clock clock -max 0.400 [get_ports {aes_core_data_input[*]}]
set_input_delay -clock clock -max 0.400 [get_ports {aes_core_key_input[*]}]
set_input_delay -clock clock -max 0.400 [get_ports aes_core_valid_i]
set_input_delay -clock clock -max 0.400 [get_ports aes_core_rready_i]

set_input_delay -clock clock -min 0.000 [get_ports {aes_core_data_input[*]}]
set_input_delay -clock clock -min 0.000 [get_ports {aes_core_key_input[*]}]
set_input_delay -clock clock -min 0.000 [get_ports aes_core_valid_i]
set_input_delay -clock clock -min 0.000 [get_ports aes_core_rready_i]

############################################################
# Output delays
############################################################

set_output_delay -clock clock -max 0.400 [get_ports {aes_core_data_output[*]}]
set_output_delay -clock clock -max 0.400 [get_ports aes_core_ready_o]
set_output_delay -clock clock -max 0.400 [get_ports aes_core_rvalid_o]

set_output_delay -clock clock -min 0.000 [get_ports {aes_core_data_output[*]}]
set_output_delay -clock clock -min 0.000 [get_ports {aes_core_ready_o}]
set_output_delay -clock clock -min 0.000 [get_ports {aes_core_rvalid_o}]

############################################################
# Reset
############################################################

set_false_path -from [get_ports nreset]
