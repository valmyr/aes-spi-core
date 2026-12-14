module tb;
logic clock,nreset;
logic [127:0] data;
logic [127:0] key;
logic [127:0]expected_ciphertext;

typedef enum logic [2:0] {
    ACK_START,
    START,
    WAIT_S,
    REQ_WAIT,
    DONE
}  state_t;

state_t next, current;
logic array_finish;
localparam MAX_VECTOR = 128;
logic [127:0] tb_aes_core_data_input[MAX_VECTOR-1:0];
logic [127:0] tb_aes_core_key_input[MAX_VECTOR-1:0];
logic [127:0] tb_aes_core_data_output;
logic         tb_aes_core_valid_i;
logic         tb_aes_core_ready_o ;
logic         tb_aes_core_rvalid_o;
logic         tb_aes_core_rready_i;
logic [31:0] cnt,cnt_next;

minisoc_aes_decrypt uut_aes_core(
    .clock(clock),
    .nreset(nreset),
    .aes_decrypt_data_input(data),
    .aes_decrypt_key_input(key),
    .aes_decrypt_data_output(tb_aes_core_data_output),
    .aes_decrypt_valid_i(tb_aes_core_valid_i),
    .aes_decrypt_ready_o(tb_aes_core_ready_o),
    .aes_decrypt_rvalid_o(tb_aes_core_rvalid_o),
    .aes_decrypt_rready_i(tb_aes_core_rready_i)
);

logic [383:0] test_vectors [0:MAX_VECTOR-1];



initial begin
    $set_toggle_region(tb.uut_aes_core);
    $readmemh("../tb/aes_vectores.mem", test_vectors);

	// Basic: dump all signals from tb_top downward, all hierarchy
    $fsdbDumpfile("waves.fsdb");
    // Dump multi-dimensional arrays (memories, packed arrays)
     $fsdbDumpMDA();
     $fsdbDumpvars(0, tb);         // 0 = all levels of hierarchy
    
    #40ns; 
    $toggle_start();
    $display("\[\033[32m Start encrypt mode]\033[0m");


	clock = 0;
	nreset =1;
	#40ns
	nreset = 0;
	#40ns
	nreset=1;
    #40ns

	if(cnt == MAX_VECTOR-1) begin 
        $display("finalizando tb");
        $toggle_stop();
        // Exporta o arquivo SAIF
        $toggle_report("../sim/atividade_chaveamento.saif", 1.0e-9, "tb.uut_aes_core");
        $finish;
        $finish;
        $fsdbDumpoff;

    end

end

logic tb_aes_core_rready_i_reg;



always #1000ns clock = ~clock;

assign {key, data, expected_ciphertext} = test_vectors[cnt];
assign array_finish = cnt == MAX_VECTOR;
always_comb begin
    case(current)
        ACK_START:begin
            next = tb_aes_core_ready_o?  START : ACK_START;
            tb_aes_core_valid_i = 0;
            tb_aes_core_rready_i = 0;
            cnt_next = cnt;
        end
        START:begin
            tb_aes_core_valid_i = 1;
            tb_aes_core_rready_i = 0;
            next = tb_aes_core_valid_i && tb_aes_core_ready_o?  WAIT_S : START;
            cnt_next = cnt;
        end
        WAIT_S:begin
            tb_aes_core_valid_i = 0;
            cnt_next = cnt;

            if((tb_aes_core_rvalid_o))begin
                next = REQ_WAIT;
                tb_aes_core_rready_i = 1;
            end else begin
               next = WAIT_S;
               tb_aes_core_rready_i = 0;
            end
        end
        REQ_WAIT:begin
            next = tb_aes_core_ready_o && tb_aes_core_rready_i?  DONE : REQ_WAIT;
            tb_aes_core_valid_i = 0;
            tb_aes_core_rready_i = 1;
            cnt_next = cnt;
        end
        DONE: begin
            tb_aes_core_valid_i = 0;
            tb_aes_core_rready_i = 1;

            if (cnt == MAX_VECTOR-1) begin
                cnt_next = cnt;
                next = DONE;
            end else begin
                cnt_next = cnt + 1;
                next = ACK_START;
            end
        end
        default:begin
            tb_aes_core_valid_i = 0;
            tb_aes_core_rready_i = 0;
            next = ACK_START;
            cnt_next = 0;
        end
    endcase
end


always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        current <=ACK_START;
        cnt <=0;
        tb_aes_core_rready_i_reg <=0;
    end else begin
        current <= next;
        cnt <= cnt_next;
        if(cnt == MAX_VECTOR-1) begin
            $display("finalizando tb");
            $toggle_stop();
            // Exporta o arquivo SAIF
            $toggle_report("../sim/atividade_chaveamento.saif", 1.0e-9, "tb.uut_aes_core");
            $finish;
            $fsdbDumpoff;

        end;

        if (tb_aes_core_ready_o && tb_aes_core_rready_i && current === REQ_WAIT) begin
            if (expected_ciphertext == tb_aes_core_data_output) begin
                $display("\[\033[32mPASS\033[0m] (%%)p=%3d/%0d | out=%h | exp=%h", cnt+1, MAX_VECTOR-1, tb_aes_core_data_output, expected_ciphertext);
            end else begin
                $display("[\033[31mFAIL\033[0m] (%%)p=%3d/%0d | out=%h | exp=%h", cnt+1, MAX_VECTOR-1, tb_aes_core_data_output, expected_ciphertext);
            end
        end

    end
end

endmodule
