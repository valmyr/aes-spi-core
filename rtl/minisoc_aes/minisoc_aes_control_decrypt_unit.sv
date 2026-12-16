module minisoc_aes_control_decrypt_unit(
    input   logic clock,
    input   logic nreset,
    output  logic subbytes_valid_i,
    input   logic subbytes_ready_o,
    input   logic subbytes_rvalid_o,
    output  logic subbytes_rready_i,
    output  logic aes_key_exp_valid_i,
    input   logic aes_key_exp_ready_o,
    input   logic aes_key_exp_rvalid_o,
    output  logic aes_key_exp_rready_i,
    input   logic aes_decrypt_valid_i,
    output  logic aes_decrypt_ready_o, 
    output  logic aes_decrypt_rvalid_o,
    input   logic aes_decrypt_rready_i,
    output  logic mixcolumns_ena,
    output  logic shift_rows_ena,
    output  logic addroundkey_ena,
    input   logic mixcolumns_done,
    output  logic [3:0]round_count,
    output  logic [3:0]round_count_readmem,
    output  logic mixcolumns_inv_valid_i,
    input   logic mixcolumns_inv_ready_o,
    input   logic mixcolumns_inv_rvalid_o,
    output  logic mixcolumns_inv_rready_i
);


typedef enum logic [7:0] {
    IDLE,
    KEY_EXPANSION_INV,
    ONE_ROUNDKEY_INV,
    ROUNDKEY_INV,
    SUBBYTES_INV,
    SHIFTROWS_INV,
    MIX_COLUMNS_INV,
    DONE
} state_t;

state_t current, next;
logic [3:0]round_count_next;

logic done_seen;
always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin    
        round_count <= 0;
        done_seen <= 0;
        round_count_readmem <= 10;
    end else begin
        if(current == KEY_EXPANSION_INV && aes_key_exp_rvalid_o && aes_key_exp_valid_i) round_count <= round_count+1;
        
        if(current == IDLE)begin
            round_count_readmem <= 10;
            round_count <= 0;
        end else if(current == SHIFTROWS_INV) begin
            round_count_readmem <= (round_count_readmem == 0)? round_count_readmem:round_count_readmem - 1;
        end
    end
end 
always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin    
        current <= IDLE;
    end else begin
        current <= next;
    end
end 
always_comb case(current)
    IDLE:begin
        next =  (aes_decrypt_valid_i && aes_decrypt_ready_o) ? KEY_EXPANSION_INV:IDLE;
        aes_decrypt_ready_o = 1;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 1;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 1;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 1;
    end
    KEY_EXPANSION_INV:begin
        next =  (round_count == 11) && (aes_key_exp_valid_i && aes_key_exp_ready_o) ? ONE_ROUNDKEY_INV: KEY_EXPANSION_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 1;
        aes_key_exp_rready_i = 1;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    ONE_ROUNDKEY_INV:begin
        next = SUBBYTES_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 1;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    SHIFTROWS_INV:begin
        next = SUBBYTES_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 1;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;  
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    SUBBYTES_INV:begin
        next = (subbytes_rvalid_o && subbytes_valid_i) ?  ROUNDKEY_INV:SUBBYTES_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 1;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    ROUNDKEY_INV:begin
        next = round_count_readmem == 0 ? DONE :MIX_COLUMNS_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o =0;
        addroundkey_ena = 1;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 1;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 1;
    end
    MIX_COLUMNS_INV:begin
        
        next = (mixcolumns_inv_rvalid_o) ? SHIFTROWS_INV: MIX_COLUMNS_INV;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 1;
        subbytes_valid_i = 0;
        subbytes_rready_i = 1;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 1;
        mixcolumns_inv_rready_i = 0;

    end
    DONE:begin
        next = aes_decrypt_rvalid_o && aes_decrypt_rready_i ? IDLE:DONE;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 1;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0; 
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;

    end
    default:begin
        next =  IDLE;
        aes_decrypt_ready_o = 0;
        aes_decrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
endcase 
endmodule