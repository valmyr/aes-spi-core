
module tb;
logic clock,nreset;
logic [127:0] data;
logic [127:0] key;
logic [127:0]expected_ciphertext;
logic debug;
assign debug =1;
typedef enum logic [5:0] {
    ACK_START_ENCRYPT,
    START_ENCRYPT,
    WAIT_ENCRYPT,
    ACK_START_DECRYT,
    WAIT_DECRYPT,
    CHECK_ENCRYT_AND_DECRYT,
    DONE
}  state_t;

state_t next, current;
logic array_finish;
localparam MAX_VECTOR = 1024*100;
localparam WIDTH_VEC = 256;
localparam BYTES = 32;
logic [127:0] tb_aes_core_data_input[MAX_VECTOR-1:0];
logic [127:0] tb_aes_core_key_input[MAX_VECTOR-1:0];
logic [127:0] tb_aes_core_data_output;
logic         tb_aes_core_valid_i;
logic         tb_aes_core_ready_o ;
logic         tb_aes_core_rvalid_o;
logic         tb_aes_core_rready_i;
logic [31:0] cnt,cnt_next;

logic [127:0] dut_key;   
logic [127:0] dut_data;
logic         dut_valid_i;
logic         dut_rready_i;


logic         dut_decrypt_valid_i;
logic         dut_decrypt_rready_i;



logic         tb_aes_engine_decrypt_valid_i;
logic         tb_aes_engine_decrypt_rready_i;
logic         tb_aes_engine_decrypt_ready_o;
logic         tb_aes_engine_decrypt_rvalid_o;
logic [127:0] tb_aes_engine_decrypt_data_input;
logic [127:0] tb_aes_engine_decrypt_key_input;
logic [127:0] tb_aes_engine_decrypt_data_output;
//encrypt
logic         tb_aes_engine_encrypt_valid_i;
logic         tb_aes_engine_encrypt_rready_i;
logic         tb_aes_engine_encrypt_ready_o;
logic         tb_aes_engine_encrypt_rvalid_o;
logic [127:0] tb_aes_engine_encrypt_data_input;
logic [127:0] tb_aes_engine_encrypt_key_input;
logic [127:0] tb_aes_engine_encrypt_data_output;

assign #2ns dut_key      = key;
assign #2ns dut_data     = data;
assign #2ns dut_valid_i  = tb_aes_engine_encrypt_valid_i;
assign #2ns dut_rready_i = tb_aes_engine_encrypt_rready_i;
assign #2ns dut_decrypt_valid_i =tb_aes_engine_decrypt_valid_i ;
assign #2ns dut_decrypt_rready_i =tb_aes_engine_decrypt_rready_i;

assign #2ns tb_aes_engine_encrypt_key_input  = key;
assign #2ns tb_aes_engine_decrypt_key_input  = key;
assign #2ns tb_aes_engine_encrypt_data_input = data;
assign #2ns  tb_aes_engine_decrypt_data_input =  tb_aes_engine_encrypt_data_output;
minisoc_aes_engine engine_aes_ut(
    .clock(clock),
    .nreset(nreset),
        //encrypt
    .aes_engine_encrypt_valid_i(dut_valid_i),
    .aes_engine_encrypt_rready_i(dut_rready_i),
    .aes_engine_encrypt_ready_o(tb_aes_engine_encrypt_ready_o),
    .aes_engine_encrypt_rvalid_o(tb_aes_engine_encrypt_rvalid_o),
    .aes_engine_encrypt_data_input(tb_aes_engine_encrypt_data_input),
    .aes_engine_encrypt_key_input(tb_aes_engine_encrypt_key_input),
    .aes_engine_encrypt_data_output(tb_aes_engine_encrypt_data_output),
    //decrypt
    .aes_engine_decrypt_valid_i(dut_decrypt_valid_i),
    .aes_engine_decrypt_rready_i(dut_decrypt_rready_i),
    .aes_engine_decrypt_ready_o(tb_aes_engine_decrypt_ready_o),
    .aes_engine_decrypt_rvalid_o(tb_aes_engine_decrypt_rvalid_o),
    .aes_engine_decrypt_data_input(tb_aes_engine_decrypt_data_input),
    .aes_engine_decrypt_key_input(tb_aes_engine_decrypt_key_input),
    .aes_engine_decrypt_data_output(tb_aes_engine_decrypt_data_output)

);



logic [255:0] test_vectors [0:MAX_VECTOR-1];
logic [127:0] tb_aes_engine_encrypt_data_input_reg;
int i = 0;
initial begin
    for(int i = 0; i < MAX_VECTOR; i++)begin
        for(int j = 0; j < WIDTH_VEC/BYTES; j++)begin
            test_vectors[i][BYTES*j+:BYTES] = $urandom();
        end
        if(debug)
            $display("%x", test_vectors[i]);
    end 
    //$readmemh("../tb/aes_vectores_engine.mem", test_vectors);\[\033[32mPASS\033[0m]
    clock = 0;
    nreset = 1;
    $set_toggle_region(tb.engine_aes_ut);
	// Basic: dump all signals from tb_top downward, all hierarchy
    $fsdbDumpfile("waves.fsdb");
    // Dump multi-dimensional arrays (memories, packed arrays)
     $fsdbDumpMDA();
     $fsdbDumpvars(0, tb);         // 0 = all levels of hierarchy
    $toggle_start();
    #2ns
    @(negedge clock) nreset = 0;
    @(negedge clock) nreset = 1;
    $display("Executando tb");
    $display("\[\033[32mLoaded %0d vectors\033[0m]", MAX_VECTOR);

	if(cnt == MAX_VECTOR-1) begin 
        $display("finalizando tb");
        $toggle_stop();
        // Exporta o arquivo SAIF
        $toggle_report("../sim/atividade_chaveamento.saif", 1.0e-9, "tb.engine_aes_ut");
        $finish;
        $finish;
        $fsdbDumpoff;

    end
    #1s;
    $fatal(1, "Timeout de simulacao atingido em %0t", $time);
end

logic tb_aes_core_rready_i_reg;



always #2ns clock = ~clock;

assign {data, key} = test_vectors[cnt];
//assign data = test_vectors[cnt];
assign array_finish = cnt == MAX_VECTOR;

always_comb begin
    case(current)
        ACK_START_ENCRYPT:begin
            next = tb_aes_engine_encrypt_ready_o?  START_ENCRYPT : ACK_START_ENCRYPT;
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i= 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            cnt_next = cnt;
        end
        START_ENCRYPT:begin
            tb_aes_engine_encrypt_valid_i  = 1;
            tb_aes_engine_encrypt_rready_i= 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            next = tb_aes_engine_encrypt_valid_i && tb_aes_engine_encrypt_ready_o?  WAIT_ENCRYPT : START_ENCRYPT;
            cnt_next = cnt;
        end
        WAIT_ENCRYPT:begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            cnt_next = cnt;
            if((tb_aes_engine_encrypt_rvalid_o))begin
                next = ACK_START_DECRYT;
                tb_aes_engine_encrypt_rready_i = 1;

            end else begin
               next = WAIT_ENCRYPT;
               tb_aes_engine_encrypt_rready_i = 0;

            end
        end
        ACK_START_DECRYT:begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i= 0;
            tb_aes_engine_decrypt_valid_i = 1;
            tb_aes_engine_decrypt_rready_i = 0;
            next =  tb_aes_engine_decrypt_valid_i && tb_aes_engine_decrypt_ready_o?  WAIT_DECRYPT : ACK_START_DECRYT;
            tb_aes_engine_encrypt_valid_i = 0;
            cnt_next = cnt;
        end
        WAIT_DECRYPT:begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i= 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            next = tb_aes_engine_decrypt_rvalid_o ?  DONE : WAIT_DECRYPT;
            tb_aes_engine_encrypt_valid_i = 0;
            cnt_next = cnt;
        end
        DONE:begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i= 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 1;
            next = tb_aes_engine_decrypt_rvalid_o && tb_aes_engine_decrypt_rready_i ? CHECK_ENCRYT_AND_DECRYT : DONE;
            tb_aes_engine_encrypt_valid_i = 0;
            cnt_next = cnt;
        end
        CHECK_ENCRYT_AND_DECRYT: begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i = 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            cnt_next = cnt + 1;
            next = ACK_START_ENCRYPT;
        end
        default:begin
            tb_aes_engine_encrypt_valid_i  = 0;
            tb_aes_engine_encrypt_rready_i = 0;
            tb_aes_engine_decrypt_valid_i = 0;
            tb_aes_engine_decrypt_rready_i = 0;
            next = ACK_START_ENCRYPT;
            cnt_next = cnt;
        end
    endcase
end
logic [31:0] faild;

always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        current <= ACK_START_ENCRYPT;
        cnt <=0;
        tb_aes_core_rready_i_reg <=0;
        faild <=0;
    end else begin
        current <= next;


        if(cnt == MAX_VECTOR-1) begin
            $display("finalizando tb");
            $toggle_stop();
            // Exporta o arquivo SAIF
            $toggle_report("../sim/atividade_chaveamento.saif", 1.0e-9, "tb.engine_aes_ut");
            $fsdbDumpoff;
            $finish;
        end

        if(tb_aes_engine_encrypt_valid_i && tb_aes_engine_encrypt_ready_o)
            tb_aes_engine_encrypt_data_input_reg <= tb_aes_engine_encrypt_data_input;

            
        if (current == CHECK_ENCRYT_AND_DECRYT) begin
            if (tb_aes_engine_encrypt_data_input_reg == tb_aes_engine_decrypt_data_output) begin
                $display("[%0tns] \[\033[32mPASS\033[0m] (%%)p=%3d/%0d | exp=%h | out=%h    | [\033[31mFAILED_CASE\033[0m=%d]",$time, cnt+1, MAX_VECTOR-1, tb_aes_engine_encrypt_data_input_reg, tb_aes_engine_decrypt_data_output,faild);
            end else begin
                $display("[%0tns] [\033[31mFAIL\033[0m] (%%)p=%3d/%0d | exp=%h | out=%h  | [\033[31mFAILED_CASE\033[0m=%d]",$time, cnt+1, MAX_VECTOR-1, tb_aes_engine_encrypt_data_input_reg, tb_aes_engine_decrypt_data_output,faild);
                faild <=faild+1;
            end
            cnt <= cnt+1;
        end

    end
end



endmodule
