# ============================================================
# Script de Síntese - SAED32_EDK
# Suporte a SystemVerilog (.sv)
# ============================================================

# 1. CARREGAR CONFIGURAÇÃO
source ../syn/.synopsys_dc.setup

# 2. LEAR O ARQUIVO RTL (SYSTEMVERILOG) E o CLK_PERIOD

set FILE_LIST [open "../list_file_dut.lst" r]
set SV_FILES [split [string trim [read $FILE_LIST]] "\n"]
close $FILE_LIST

set clk_period $env(CLK_PERIOD)
set feature $env(FEATURE)
saif_map -start


analyze -format sverilog $SV_FILES

# 3. ELABORAR O DESIGN
elaborate minisoc_aes_engine
#elaborate minisoc_aes_decrypt
#elaborate minisoc_aes_encrypt

# ---- synth.tcl (trecho) — adição para gerar o guidance SVF ----
# ... (target_library, link_library, analyze, elaborate, link,
# read_sdc vending.sdc, check_design — como na atividade anterior)
# Grava o histórico de otimizações do Design Compiler a partir daqui.
# Precisa vir ANTES de compile_ultra para capturar toda a compilação.
#set_svf ../fm/reports/default.svf


set_app_var high_fanout_net_threshold 0
set_max_transition 0.25 [current_design]
set_max_fanout 16 [current_design]

remove_attribute [all_clocks] fix_hold
compile_ultra -timing_high_effort_script

optimize_registers

read_saif -input "../sim/atividade_chaveamento.saif" -instance_name tb/uut_aes_core -auto_map_names
report_saif -hierarchy -rtl_saif -missing

compile_ultra -incremental -timing_high_effort_script


# 4. LINKAR O DESIGN
# O comando 'link' é necessário para resolver todas as referências
# e preparar o design para a síntese
# Pode ser suprimido para designs muito pequenoas, mas é recomendado para designs maiores
# Não é uma boa prática retirar o comando

########################################################################
# SVF flow commands
########################################################################
link
set_verification_top
uniquify

# 5. Gerar o arquivo de netlist não mapeado
# (opcional, mas útil para depuração)
write_file -format verilog -hier -out ../syn/synth.v

# 6. CARREGAR CONSTRAINTS
read_sdc ../constraints/aes128_constraints.xdc
# 8. EXPORTAR NETLIST
# Formato Verilog (para simulação)
write -format verilog -hierarchy -output ../syn/impl.v
puts "\nNetlist SystemVerilog salvo em: porta_and_mapeada.sv"

# Formato DDC (binário Synopsys, mais rápido para ICC2)
write -format ddc -hierarchy -output ../syn/vending_mapeada.ddc
puts "Netlist DDC salvo em: porta_and_mapeada.ddc"
# 9. SALVAR DESIGN EM MEMORY
#save_designs -force physical_design/porta_and.db
puts "Design Salvo em: Vending"

# 10. FINALIZAR
puts "\n============================================================"
puts "SINTESE CONCLUIDA COM SUCESSO (Verilog)!"
puts "============================================================"
puts "Arquivos gerados:"
puts "  - Vending.sv (netlist SystemVerilog)"
puts "  - Vending.ddc (netlist DDC)"
puts "  - area_pos.rpt (area)"
puts "  - timing_relatorio.rpt (timing)"
puts "  - power.rpt (potencia)"
puts "============================================================"


report_constraint -max_delay -min_delay -max_capacitance -max_fanout -max_transition -verbose -significant_digits 4 > ../docs/reports/${feature}_clock_${clk_period}ns_constraints.rpt
report_timing -significant_digits 4                       > ../docs/reports/${feature}_clock_${clk_period}ns_report_timing_setup.rpt
report_timing -delay_type min -significant_digits 4       > ../docs/reports/${feature}_clock_${clk_period}ns_report_timing_hold.rpt
report_qor -significant_digits 4                          > ../docs/reports/${feature}_clock_${clk_period}ns_report_qor.rpt
report_clock_gating                                       > ../docs/reports/${feature}_clock_${clk_period}ns_report_cg.rpt
report_disable_timing                                     > ../docs/reports/${feature}_clock_${clk_period}ns_report_disable_timing.rpt
report_area -designware                                   > ../docs/reports/${feature}_clock_${clk_period}ns_report_area_dw.rpt
report_area -hierarchy -nosplit                           > ../docs/reports/${feature}_clock_${clk_period}ns_report_area_hierarchy.rpt
report_power -verbose                                     > ../docs/reports/${feature}_clock_${clk_period}ns_report_power.rpt
report_cell                                               > ../docs/reports/${feature}_clock_${clk_period}ns_report_cell.rpt



#Arquivo com os atrasos das portas lógicas
write_sdf -version 3.0 ../syn/delay_gates.sdf

puts $clk_period
#exit
#start_gui