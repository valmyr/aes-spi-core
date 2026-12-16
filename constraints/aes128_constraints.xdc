# ============================================================================
# AES-128 constraints (SAED 32nm - tt1p05v25c)
# ============================================================================

# 1. Clock principal 
create_clock -name clock -period 4.0 [get_ports clock]

set_clock_uncertainty -setup 0.30 [all_clocks]
set_clock_uncertainty -hold  0.05 [all_clocks]

# Tempo de transição esperado do sinal de clock
set_clock_transition 0.10 [all_clocks]

############################################################
# 2. Regras de Design (DRC) - evita cadeias lentas de INVX0
############################################################
set_max_transition 0.20 [current_design]
set_max_fanout 16 [current_design]

############################################################
# 3. Modelo de ambiente (Entradas e Saídas)
############################################################
set data_inputs [remove_from_collection [all_inputs] [get_ports {clock nreset}]]

# Assume que as entradas vêm de um flip-flop típico da biblioteca (em vez de driver ideal)
set_driving_cell -lib_cell DFFARX1_RVT -pin Q $data_inputs

# Assume carga capacitiva equivalente a 4 inversores INVX2 nos pinos de saída
set_load [expr {4 * [load_of saed32rvt_tt1p05v25c/INVX2_RVT/A]}] [all_outputs]

############################################################
# 4. Input / Output delays
############################################################
set_input_delay  -clock clock -max 0.400 $data_inputs
set_input_delay  -clock clock -min 0.200 $data_inputs

set_output_delay -clock clock -max 0.400 [all_outputs]
set_output_delay -clock clock -min 0.000 [all_outputs]

############################################################
# 5. Reset assíncrono (False path apenas na remoção ou geral)
############################################################
set_false_path -from [get_ports nreset]