#Diretórios Base
SIM_DIR=sim
#Arquivos
RTL_FILES=../list_file_dut.lst

RTL_FILES_IMPL=../syn/impl.v
LIB_FILES=../lib/saed32nm.v
#WAVE_CONFIG =
#Top do testbench
TOP ?= tb
CLK_PERIOD ?= 20 
FEATURE ?= minisoc_aes_engine

TB_FILES ?= list_file_tb.lst
#Passo 0: Criar diretório de simulação
init:
	mkdir -p $(SIM_DIR)

#Passo 1: Verificação de Sintaxe
rtl_list:
	cd $(SIM_DIR)				&& \
	cat ../list_file_dut.lst 		\

syntax_rtl_simulation:init
	cd $(SIM_DIR)				&& \
		 vlogan -full64 		\
		 -sverilog			    \
		 -kdb     			    \
		 +lint=all			    \
		 -timescale=1ns/1ns		\
		 -f $(RTL_FILES)		\
		 -f ../$(TB_FILES)		


syntax_gate_level_simulation:
	cd $(SIM_DIR)				&& \
		 vlogan -full64 		\
		 -sverilog			    \
		 -kdb     			    \
		 +lint=all			    \
		 -timescale=1us/1ns		\
		../syn/impl.v 			\
		../lib/saed32nm.v		\
		../tb/tb_decrypt.sv				\

#		 ../$(RTL_FILES_IMPL)   \
#		 ../$(LIB_FILES)	    \
#		 ../$(TB_FILES)

synthesis:
#sed -i '8s/.*/create_clock -name sys_clk -period $(CLK_PERIOD) [get_ports clk]/' constraints/vending.sdc
#	cd sim && CLK_PERIOD=$(CLK_PERIOD) dc_shell -f ../synth/synth.tcl
	cd sim && dc_shell -f ../syn/synth.tcl


#Passo 2: Compilação/Elaboração
compile_rtl_simulation:syntax_rtl_simulation
	cd $(SIM_DIR) 				  &&\
	vcs -full64 				\
	-debug_access+all 			\
	-kdb $(TOP)

compile_pos_synth:syntax_pos_synth
	cd $(SIM_DIR) 				  &&\
	vcs -full64 				\
	-debug_access+all 			\
	-kdb $(TOP)

#vcs -sdf min|typ|max:instance_name:file.sdf \

compile_gate_level_simulation:syntax_gate_level_simulation
	cd $(SIM_DIR) 				  &&\
	vcs -full64 					\
		-debug_access+all 			\
		-kdb $(TOP)	

compile_gate_level_simulation_sdf:syntax_gate_level_simulation
	cd $(SIM_DIR) 				  &&\
	vcs -full64 					\
	-sdf typ:tb.uut_aes_core:"../syn/delay_gates.sdf" \
		-debug_access+all 			\
		-kdb $(TOP)	



#Passo 3: Rodar Simulação

rtl_simulation:compile_rtl_simulation
	cd $(SIM_DIR) && \
	./simv 
gui_rtl_simulation:compile_rtl_simulation
	cd $(SIM_DIR) && \
	./simv -gui

gate_level_simulation:compile_gate_level_simulation
	cd $(SIM_DIR) && \
	./simv
gui_gate_level_simulation:compile_gate_level_simulation
	cd $(SIM_DIR) && \
	./simv -gui


gate_level_simulation_sdf:compile_gate_level_simulation_sdf
	cd $(SIM_DIR) && \
	./simv
gui_gate_level_simulation_sdf:compile_gate_level_simulation_sdf
	cd $(SIM_DIR) && \
	./simv -gui


#Passo 4: Abrir o waveform no Verdi -sswr signal.rc
waves:run
	cd $(SIM_DIR) &&\
	verdi -ssf waves.fsdb 

#Passo 5: Executar o Formality
formality:synthesis
	cd $(SIM_DIR) &&\
	fm_shell -f ../fm/formality.tcl
#Limpeza
clean:
	cd $(SIM_DIR) &&\
	rm -rf * ../reports/*	      	\ 
			 ../synth/impl.v*  	\
			 ../synth/synth*	\
			 ../work/*				\
			 ./default.svf			\
			 ./filenames.log		
			 *
#Passo Extra: Ajuda
help:
	@echo "======================================================================"
	@echo " Makefile - Fluxo de Verificação/Síntese"
	@echo "======================================================================"
	@echo ""
	@echo " Uso: make <target>"
	@echo ""
	@echo " --- Setup ---"
	@echo "  init                  Cria o diretório de simulação ($(SIM_DIR))"
	@echo ""
	@echo " --- Passo 1: Verificação de Sintaxe (vlogan) ---"
	@echo "  syntax                Analisa RTL + TB (pré-implementação)"
	@echo "  syntax_pos_impl       Analisa PKG/LIB/RTL_IMPL + TB (pós-implementação)"
	@echo ""
	@echo " --- Síntese ---"
	@echo "  synthesis             Executa dc_shell com synth/synth.tcl"
	@echo ""
	@echo " --- Passo 2: Compilação/Elaboração (vcs) ---"
	@echo "  compile               Compila após 'syntax'"
	@echo "  compile_pos_synth     Compila após 'syntax_pos_synth'"
	@echo "  compile_pos_impl      Compila após 'syntax_pos_impl'"
	@echo ""
	@echo " --- Passo 3: Simulação ---"
	@echo "  run                   Compila e roda a simulação (./simv)"
	@echo "  run_gui               Compila e roda a simulação em modo GUI"
	@echo "  run_pos_impl          Compila (pos_impl) e roda a simulação"
	@echo "  run_gui_pos_impl      Compila (pos_impl) e roda em modo GUI"
	@echo ""
	@echo " --- Passo 4: Waveform ---"
	@echo "  waves                 Roda a simulação e abre o Verdi"
	@echo ""
	@echo " --- Passo 5: Formality ---"
	@echo "  formality             Roda síntese e depois fm_shell (formality.tcl)"
	@echo ""
	@echo " --- Limpeza ---"
	@echo "  clean                 Remove arquivos gerados (sim, reports, synth, work, etc.)"
	@echo ""
	@echo " --- Ajuda ---"
	@echo "  help                  Mostra esta mensagem"
	@echo "======================================================================"

.PHONY: help init syntax syntax_pos_impl synthesis compile compile_pos_synth \
        compile_pos_impl run run_gui run_pos_impl run_gui_pos_impl waves \
        formality clean
