module minisoc_aes_engine(
    input  logic         clock,
    input  logic         nreset,
    //decrypt
    input  logic         aes_engine_decrypt_valid_i,
    input  logic         aes_engine_decrypt_rready_i,
    output logic         aes_engine_decrypt_ready_o ,
    output logic         aes_engine_decrypt_rvalid_o,
    input  logic [127:0] aes_engine_decrypt_data_input,
    input  logic [127:0] aes_engine_decrypt_key_input,
    output logic [127:0] aes_engine_decrypt_data_output,
    //encrypt
    input  logic         aes_engine_encrypt_valid_i,
    input  logic         aes_engine_encrypt_rready_i,
    output logic         aes_engine_encrypt_ready_o ,
    output logic         aes_engine_encrypt_rvalid_o,
    input  logic [127:0] aes_engine_encrypt_data_input,
    input  logic [127:0] aes_engine_encrypt_key_input,
    output logic [127:0] aes_engine_encrypt_data_output

);

minisoc_aes_encrypt aes_encrypt(
    .clock(clock),
    .nreset(nreset),
    .aes_encrypt_data_input(aes_engine_encrypt_data_input),
    .aes_encrypt_key_input(aes_engine_encrypt_key_input),
    .aes_encrypt_data_output(aes_engine_encrypt_data_output),
    .aes_encrypt_valid_i(aes_engine_encrypt_valid_i),
    .aes_encrypt_ready_o(aes_engine_encrypt_ready_o),
    .aes_encrypt_rvalid_o(aes_engine_encrypt_rvalid_o),
    .aes_encrypt_rready_i(aes_engine_encrypt_rready_i)
);

minisoc_aes_decrypt aes_decrypt(
    .clock(clock),
    .nreset(nreset),
    .aes_decrypt_data_input(aes_engine_decrypt_data_input),
    .aes_decrypt_key_input(aes_engine_decrypt_key_input),
    .aes_decrypt_data_output(aes_engine_decrypt_data_output),
    .aes_decrypt_valid_i(aes_engine_decrypt_valid_i),
    .aes_decrypt_ready_o(aes_engine_decrypt_ready_o),
    .aes_decrypt_rvalid_o(aes_engine_decrypt_rvalid_o),
    .aes_decrypt_rready_i(aes_engine_decrypt_rready_i)

);
//Contagem de ciclos por processo.
logic [31:0]cycles_count_decrypt;
logic [31:0]cycles_count_encrypt;
typedef enum logic [2:0] {
    ENCRYPT_IDLE,
    ENCRYPT_COUNTER_CYCLES
} encrypt_state_t;

typedef enum logic [2:0] {
    DECRYPT_IDLE,
    DECRYPT_COUNTER_CYCLES
} decrypt_state_t;

encrypt_state_t current_state_encrypt,next_state_encrypt;
decrypt_state_t current_state_decrypt,next_state_decrypt;
always_comb case(current_state_encrypt)
    ENCRYPT_IDLE:next_state_encrypt = aes_engine_encrypt_valid_i && aes_engine_encrypt_ready_o ? ENCRYPT_COUNTER_CYCLES : ENCRYPT_IDLE;
    ENCRYPT_COUNTER_CYCLES:next_state_encrypt = (aes_engine_encrypt_rvalid_o && aes_engine_encrypt_rready_i) ?ENCRYPT_IDLE : ENCRYPT_COUNTER_CYCLES;
endcase

always_comb case(current_state_decrypt)
        DECRYPT_IDLE:next_state_decrypt = aes_engine_decrypt_valid_i && aes_engine_decrypt_ready_o ? DECRYPT_COUNTER_CYCLES : DECRYPT_IDLE;
        DECRYPT_COUNTER_CYCLES:next_state_decrypt = (aes_engine_decrypt_rvalid_o && aes_engine_decrypt_rready_i) ? DECRYPT_IDLE : DECRYPT_COUNTER_CYCLES;
endcase
always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        cycles_count_decrypt <= 0;
        cycles_count_encrypt <= 0;
        current_state_decrypt <= DECRYPT_IDLE;
        current_state_encrypt <= ENCRYPT_IDLE;
    end else begin
        current_state_decrypt <= next_state_decrypt;
        current_state_encrypt <= next_state_encrypt;
        if(current_state_encrypt == ENCRYPT_COUNTER_CYCLES)begin
            cycles_count_encrypt <= cycles_count_encrypt+1;
        end else begin
            cycles_count_encrypt <= 0;
        end
        if(current_state_decrypt == DECRYPT_COUNTER_CYCLES)begin
            cycles_count_decrypt <= cycles_count_decrypt+1;
        end else begin
            cycles_count_decrypt <= 0;
        end
    end
end
endmodule