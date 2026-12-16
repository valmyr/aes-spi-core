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


endmodule