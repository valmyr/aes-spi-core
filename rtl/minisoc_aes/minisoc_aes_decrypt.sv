module minisoc_aes_decrypt(
    input  logic         clock,
    input  logic         nreset,
    input  logic [127:0] aes_decrypt_data_input,
    input  logic [127:0] aes_decrypt_key_input,
    output logic [127:0] aes_decrypt_data_output,
    input  logic         aes_decrypt_valid_i,
    output logic         aes_decrypt_ready_o ,
    output logic         aes_decrypt_rvalid_o,
    input  logic         aes_decrypt_rready_i

);
localparam MATRIX_LEN = 4;
//ShiftRows Rotacional...

logic [7:0] ut_shiftrows_input_data[0:3][0:3];
logic [7:0] ut_shiftrows_output_data[0:3][0:3];
logic [127:0] ut_shiftrows_output_data_flatten;
logic ut_shift_rows_ena;
    
//SubBytes...
logic [7:0] ut_subbytes_input_data[0:3][0:3];
logic [7:0] ut_subbytes_output_data[0:3][0:3];
logic       ut_subbytes_valid_i;
logic       ut_subbytes_ready_o ;
logic       ut_subbytes_rvalid_o;
logic       ut_subbytes_rready_i;

// Round key
logic [127:0] ut_addroundkey_key;
logic [127:0] ut_addroundkey_data_in;
logic [127:0] ut_addroundkey_data_out;
logic ut_addroundkey_ena;

//Mix Columns
logic       ut_mixcolumns_ena;
logic       ut_mixcolumns_done;
logic [7:0] ut_mixcolumns_gf_input_data[0:3][0:3];
logic [7:0] ut_mixcolumns_op_input_data_packed[3:0][3:0];
logic [3:0][3:0][7:0] ut_mixcolumns_op_input_data_unpacked;
logic [127:0]fg_output_data_flatten;

logic       ut_mixcolumns_inv_valid_i;
logic       ut_mixcolumns_inv_ready_o;
logic       ut_mixcolumns_inv_rvalid_o;
logic       ut_mixcolumns_inv_rready_i;


//Key Expansion
logic [127:0]  ut_aes_key_exp_key_current;
logic [7:0]    ut_aes_key_exp_iteration_current;
logic [7:0]    ut_aes_key_exp_iteration_next;
logic [127:0]  ut_aes_key_exp_key_next;
logic          ut_aes_key_exp_valid_i;
logic          ut_aes_key_exp_ready_o;
logic          ut_aes_key_exp_rvalid_o;
logic          ut_aes_key_exp_rready_i;
logic [127:0]  ut_aes_key_exp_mem[9:0];
// Unit control aes
logic          ut_control_unit_subbytes_valid_i;
logic          ut_control_unit_subbytes_ready_o;
logic          ut_control_unit_subbytes_rvalid_o;
logic          ut_control_unit_subbytes_rready_i;
logic          ut_control_unit_aes_key_exp_valid_i;
logic          ut_control_unit_aes_key_exp_ready_o;
logic          ut_control_unit_aes_key_exp_rvalid_o;
logic          ut_control_unit_aes_key_exp_rready_i;
logic          ut_control_unit_aes_decrypt_valid_i;
logic          ut_control_unit_aes_decrypt_ready_o;
logic          ut_control_unit_aes_decrypt_rvalid_o;
logic          ut_control_unit_aes_decrypt_rready_i;
logic          ut_control_unit_mixcolumns_ena;
logic          ut_control_unit_shift_rows_ena;
logic          ut_control_unit_addroundkey_ena;
logic    [3:0] ut_control_unit_round_count;
logic    [3:0] ut_control_unit_round_count_readmem;
logic          ut_control_unit_mixcolumns_done;
logic [127:0]  ut_mixcolumns_fg_output_data_flatten;
logic [7:0]    ut_mixcolumns_fg_output_data[0:3][0:3];

logic          ut_control_unit_mixcolumns_inv_valid_i;
logic          ut_control_unit_mixcolumns_inv_ready_o;
logic          ut_control_unit_mixcolumns_inv_rvalid_o;
logic          ut_control_unit_mixcolumns_inv_rready_i;

assign ut_mixcolumns_op_input_data_unpacked = '{
    '{8'h0E, 8'h0B, 8'h0D, 8'h09},
    '{8'h09, 8'h0E, 8'h0B, 8'h0D},
    '{8'h0D, 8'h09, 8'h0E, 8'h0B},
    '{8'h0B, 8'h0D, 8'h09, 8'h0E}
};


always_comb begin
    for (int i = 0; i < 4; i++) begin
        for (int j = 0; j < 4; j++) begin
            ut_mixcolumns_op_input_data_packed[i][j] = ut_mixcolumns_op_input_data_unpacked[i][j];
        end
    end
end

assign ut_subbytes_valid_i                 = ut_control_unit_subbytes_valid_i;
assign ut_control_unit_subbytes_ready_o    = ut_subbytes_ready_o ;
assign ut_control_unit_subbytes_rvalid_o   = ut_subbytes_rvalid_o ;
assign ut_subbytes_rready_i                = ut_control_unit_subbytes_rready_i;
assign ut_aes_key_exp_valid_i              = ut_control_unit_aes_key_exp_valid_i;
assign ut_control_unit_aes_key_exp_ready_o = ut_aes_key_exp_ready_o;
assign ut_control_unit_aes_key_exp_rvalid_o= ut_aes_key_exp_rvalid_o;
assign ut_aes_key_exp_rready_i             = ut_control_unit_aes_key_exp_rready_i;
assign ut_control_unit_aes_decrypt_valid_i    = aes_decrypt_valid_i;
assign aes_decrypt_ready_o                    = ut_control_unit_aes_decrypt_ready_o;
assign aes_decrypt_rvalid_o                   = ut_control_unit_aes_decrypt_rvalid_o ;
assign ut_control_unit_aes_decrypt_rready_i   = aes_decrypt_rready_i;
assign ut_mixcolumns_ena                   = ut_control_unit_mixcolumns_ena;
assign ut_shift_rows_ena                   = ut_control_unit_shift_rows_ena;
assign ut_addroundkey_ena                  = ut_control_unit_addroundkey_ena;
assign ut_control_unit_mixcolumns_done     = ut_mixcolumns_done;




matrix2vec #(.MATRIX_LEN(MATRIX_LEN))matrix2vec_flatten0(
    .data_in(ut_shiftrows_output_data),
    .data_out(ut_shiftrows_output_data_flatten)
);


always_comb begin
    if(ut_control_unit_round_count_readmem == 9 && ut_addroundkey_ena)
        ut_addroundkey_data_in = aes_decrypt_data_input;
    else if(ut_control_unit_round_count_readmem == 8 && ut_addroundkey_ena)
        ut_addroundkey_data_in = ut_shiftrows_output_data_flatten;
    else
        ut_addroundkey_data_in = ut_mixcolumns_fg_output_data_flatten;
end


// addrround key
add_round_key ut_addroundkey(
    .clock(clock),
    .nreset(nreset),
    .ena(ut_addroundkey_ena),
    .data_in(ut_addroundkey_data_in),
    .key(ut_addroundkey_key),
    .data_out(ut_addroundkey_data_out)
);

logic [7:0] tmp[0:3][0:3];
//vec2matrix
vec2matrix #(.MATRIX_LEN(MATRIX_LEN))vex2matrix_unflatten(
    .data_in(ut_addroundkey_data_out),
    .data_out(tmp)
);
assign ut_subbytes_input_data = (ut_control_unit_round_count_readmem < 8)? ut_mixcolumns_fg_output_data : tmp;



//Sub Bytes
inv_sub_bytes ut_subbytes(
    .clock(clock),
    .nreset(nreset),
    .input_data(ut_subbytes_input_data),
    .output_data(ut_subbytes_output_data),
    .valid_i(ut_subbytes_valid_i),
    .ready_o(ut_subbytes_ready_o),
    .rvalid_o(ut_subbytes_rvalid_o),
    .rready_i(ut_subbytes_rready_i)
);

assign ut_shiftrows_input_data = ut_subbytes_output_data;
    
//Shift Rows
inv_shift_rows #(.MATRIX_LEN(MATRIX_LEN))ut_shiftrows(
    .clock(clock),
    .nreset(nreset),
    .ena(ut_shift_rows_ena),
    .input_data(ut_shiftrows_input_data),
    .output_data(ut_shiftrows_output_data)
);
    

//Mix Columns
//assign ut_mixcolumns_gf_input_data = ut_control_unit_addroundkey_ena ? '{default:0} : ut_shiftrows_output_data;
//mix_columns#(.STAGES_XTIMES_SERIAL(8),.STAGES_XTIMES_PARALLEL(4)) ut_mixcolumns(
//    .clock(clock),
//    .nreset(nreset),
//    .ena(ut_mixcolumns_ena),
//    .done(ut_mixcolumns_done),
//    .gf_input_data(ut_mixcolumns_gf_input_data),
//    .op_input_data(ut_mixcolumns_op_input_data_packed), 
//    .fg_output_data(ut_mixcolumns_fg_output_data),
//    .fg_output_data_flatten(ut_mixcolumns_fg_output_data_flatten),
//    .clean(ut_control_unit_shift_rows_ena)
//);DECRYPT ENCRYPT

mix_columns#(.STAGES_XTIMES_SERIAL(8),.STAGES_XTIMES_PARALLEL(4)) ut_mixcolumns(
    .clock(clock),
    .nreset(nreset),
    .done(ut_mixcolumns_done),
    .gf_input_data(ut_mixcolumns_gf_input_data),
    .op_input_data(ut_mixcolumns_op_input_data_packed), 
    .fg_output_data(ut_mixcolumns_fg_output_data),
    .fg_output_data_flatten(ut_mixcolumns_fg_output_data_flatten),
    .valid_i(ut_mixcolumns_inv_valid_i),
    .ready_o(ut_mixcolumns_inv_ready_o),
    .rvalid_o(ut_mixcolumns_inv_rvalid_o),
    .rready_i(ut_mixcolumns_inv_rready_i)
);

//assign ut_mixcolumns_gf_input_data = (ut_shift_rows_ena) ? '{default:0}: ut_shiftrows_output_data ;
///condição countador == 9
///condição countador == 9
always_comb begin 
    if(ut_shift_rows_ena && ut_control_unit_round_count_readmem == 9)
        ut_mixcolumns_gf_input_data = ut_shiftrows_output_data;
    else 
        ut_mixcolumns_gf_input_data = ut_subbytes_input_data;
    
end
//assign ut_mixcolumns_gf_input_data = ut_shiftrows_output_data; 
//Mux com registrador.
always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        ut_aes_key_exp_key_current <= 0;
        aes_decrypt_data_output <= 0;
    end else begin
        //aes_decrypt_data_output <= ut_addroundkey_data_out;
        aes_decrypt_data_output <= (aes_decrypt_rvalid_o && aes_decrypt_rready_i) ? ut_addroundkey_data_out: 0;
        //if(ut_control_unit_shift_rows_ena)
        if((ut_aes_key_exp_iteration_next == 0) &&  (ut_aes_key_exp_valid_i && ut_aes_key_exp_ready_o))
            ut_aes_key_exp_key_current <=  aes_decrypt_key_input;
        if(ut_aes_key_exp_rvalid_o && ut_aes_key_exp_rready_i)
            ut_aes_key_exp_key_current <= ut_aes_key_exp_key_next;  
    end
end

always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        ut_aes_key_exp_mem <= '{default:0};
    end else begin
        if((ut_aes_key_exp_iteration_next == 0))begin
            ut_aes_key_exp_mem[0] <= aes_decrypt_key_input;
        end else if (ut_aes_key_exp_rvalid_o && ut_aes_key_exp_rready_i)begin
            ut_aes_key_exp_mem[ut_control_unit_round_count] <= ut_aes_key_exp_key_next;
        end
    end
end


assign  ut_addroundkey_key = ut_aes_key_exp_mem[ut_control_unit_round_count_readmem];
assign ut_aes_key_exp_iteration_current = ut_control_unit_round_count;
aes_key_exp ut_aes_key_exp(
   .clock(clock),
   .nreset(nreset),
   .key_current(ut_aes_key_exp_key_current),
   .iteration_current(ut_aes_key_exp_iteration_current),
   .iteration_next(ut_aes_key_exp_iteration_next),
   .key_next(ut_aes_key_exp_key_next),
   .valid_i(ut_aes_key_exp_valid_i),
   .ready_o(ut_aes_key_exp_ready_o),
   .rvalid_o(ut_aes_key_exp_rvalid_o),
   .rready_i(ut_aes_key_exp_rready_i)
);


minisoc_aes_control_decrypt_unit aes_control_decrypt_unit(
   .clock(clock),
   .nreset(nreset),
   .subbytes_valid_i(ut_control_unit_subbytes_valid_i),
   .subbytes_ready_o(ut_control_unit_subbytes_ready_o),
   .subbytes_rvalid_o(ut_control_unit_subbytes_rvalid_o),
   .subbytes_rready_i(ut_control_unit_subbytes_rready_i),
   .aes_key_exp_valid_i(ut_control_unit_aes_key_exp_valid_i),
   .aes_key_exp_ready_o(ut_control_unit_aes_key_exp_ready_o),
   .aes_key_exp_rvalid_o(ut_control_unit_aes_key_exp_rvalid_o),
   .aes_key_exp_rready_i(ut_control_unit_aes_key_exp_rready_i),
   .aes_decrypt_valid_i(ut_control_unit_aes_decrypt_valid_i),
   .aes_decrypt_ready_o(ut_control_unit_aes_decrypt_ready_o), 
   .aes_decrypt_rvalid_o(ut_control_unit_aes_decrypt_rvalid_o),
   .aes_decrypt_rready_i(ut_control_unit_aes_decrypt_rready_i),
   .mixcolumns_ena(ut_control_unit_mixcolumns_ena),
   .shift_rows_ena(ut_control_unit_shift_rows_ena),
   .addroundkey_ena(ut_control_unit_addroundkey_ena),
   .mixcolumns_done(ut_control_unit_mixcolumns_done),
   .round_count(ut_control_unit_round_count),
   .mixcolumns_inv_valid_i(ut_control_unit_mixcolumns_inv_valid_i),
   .mixcolumns_inv_ready_o(ut_control_unit_mixcolumns_inv_ready_o),
   .mixcolumns_inv_rvalid_o(ut_control_unit_mixcolumns_inv_rvalid_o),
   .mixcolumns_inv_rready_i(ut_control_unit_mixcolumns_inv_rready_i),
   .round_count_readmem(ut_control_unit_round_count_readmem)
);
assign ut_mixcolumns_inv_valid_i = ut_control_unit_mixcolumns_inv_valid_i;
assign ut_control_unit_mixcolumns_inv_ready_o = ut_mixcolumns_inv_ready_o;
assign ut_control_unit_mixcolumns_inv_rvalid_o =ut_mixcolumns_inv_rvalid_o;
assign ut_mixcolumns_inv_rready_i = ut_control_unit_mixcolumns_inv_rready_i;



//matrix2vec #(.MATRIX_LEN(MATRIX_LEN))matrix2vec_flatten0(
//    .data_in(ut_subbytes_output_data),
//    .data_out()
//);
//matrix2vec #(.MATRIX_LEN(MATRIX_LEN))matrix2vec_flatten1(
//    .data_in(ut_shiftrows_output_data),
//    .data_out()
//);



endmodule