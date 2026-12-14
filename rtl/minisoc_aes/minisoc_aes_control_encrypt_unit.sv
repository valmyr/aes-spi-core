module minisoc_aes_control_encrypt_unit(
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
    input   logic aes_encrypt_valid_i,
    output  logic aes_encrypt_ready_o, 
    output  logic aes_encrypt_rvalid_o,
    input   logic aes_encrypt_rready_i,
    output  logic mixcolumns_ena,
    output  logic shift_rows_ena,
    output  logic addroundkey_ena,
    input   logic mixcolumns_done,
    output  logic [3:0]round_count,
    output  logic mixcolumns_inv_valid_i,
    input   logic mixcolumns_inv_ready_o,
    input   logic mixcolumns_inv_rvalid_o,
    output  logic mixcolumns_inv_rready_i
);



typedef enum logic [7:0] {
    IDLE,
    ROUNDKEY,
    SUBBYTES,
    SHIFTROWS,
    MIX_COLUMNS,
    KEY_EXPANSION,
    DONE
} state_t;


//typedef enum logic [7:0] {
//    IDLE=8'b00000001,
//    ROUNDKEY=8'b00000010,
//    SUBBYTES=8'b00000100,
//    SHIFTROWS=8'b00001000,
//    MIX_COLUMNS=8'b00010000,
//    KEY_EXPANSION=8'b00100000,
//    DONE=8'b01000000,
//    DONE_R=8'b10000000
//} state_t;
state_t current, next;
logic [3:0]round_count_next;

logic done_seen;
always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin    
        round_count <= 0;
        done_seen <= 0;
    end else begin
        if(current == KEY_EXPANSION && aes_key_exp_rvalid_o && aes_key_exp_valid_i) round_count <= round_count+1;
        else if(current == DONE) round_count <= 0;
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
        next =  (aes_encrypt_valid_i && aes_encrypt_ready_o) ? ROUNDKEY:IDLE;
        aes_encrypt_ready_o = 1;
        aes_encrypt_rvalid_o = 0;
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
    ROUNDKEY:begin
        next = (round_count == 10) ? DONE:SUBBYTES;
        if((round_count == 10))begin
            next = DONE;
        end else begin
            if(subbytes_ready_o)begin
                next = SUBBYTES;
            end else begin
                next = ROUNDKEY;
            end
        end
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o =0;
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
    SUBBYTES:begin
        next = (subbytes_rvalid_o && subbytes_valid_i) ?  SHIFTROWS:SUBBYTES ;
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 0;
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
    SHIFTROWS:begin
        if(round_count == 9)begin
            next = KEY_EXPANSION;
            mixcolumns_inv_valid_i = 0;
        end else begin
            next = MIX_COLUMNS;
            mixcolumns_inv_valid_i = 0;
        end
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 1;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;  
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    MIX_COLUMNS:begin
        next = (mixcolumns_inv_rvalid_o) ? KEY_EXPANSION: MIX_COLUMNS;
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 0;
        addroundkey_ena = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 1;
        subbytes_valid_i = 0;
        subbytes_rready_i = 0;
        aes_key_exp_valid_i = 0;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 1;
        mixcolumns_inv_rready_i = 0;

    end
    KEY_EXPANSION:begin
        if(aes_key_exp_rvalid_o) begin
            next = ROUNDKEY;
            addroundkey_ena = 0;
        end else begin 
            next = KEY_EXPANSION;
            addroundkey_ena = 0;
        end
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 0;
        shift_rows_ena = 0;
        mixcolumns_ena = 0;
        subbytes_valid_i = 0;
        subbytes_rready_i = 1;
        aes_key_exp_valid_i = 1;
        aes_key_exp_rready_i = 0;
        mixcolumns_inv_valid_i = 0;
        mixcolumns_inv_rready_i = 0;
    end
    DONE:begin
        next = aes_encrypt_rvalid_o && aes_encrypt_rready_i ? IDLE:DONE;
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 1;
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
        aes_encrypt_ready_o = 0;
        aes_encrypt_rvalid_o = 0;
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