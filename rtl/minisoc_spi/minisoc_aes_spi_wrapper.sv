module spi_aes_wrapper(
    input  logic         nreset,

    //registers only read
    input  logic [11:0]  cfg_aes_status,
    input  logic [7:0]   cfg_aes_version,
    input  logic         cfg_aes_system_status,
    //registers read/write
    output logic [127:0] cfg_iv,
    output logic [127:0] cfg_key,
    output logic [63:0]  cfg_counter,
    output logic [7:0]   cfg_num_blocks,
    output logic [4:0]   cfg_aes_control,
    output logic [4:0]   cfg_system_control,

    input  logic         spi_sck,
    input  logic         spi_pico,
    output logic         spi_poci,
    input  logic         spi_cs
);

logic [39:0] spi_spi_slave_frame_rx;
logic [39:0] spi_spi_slave_frame_tx;
logic [7:0]  spi_frame_size;

    //spi signals
logic [39:0]  spi_frame_data_out;
logic [39:0]  spi_frame_data_in;


localparam WORD_LEN_SPI = 32;
logic         rwb_split_spi_data;
logic [5:0]   addr_split_spi_data;
logic         rsv_split_spi_data;
logic [31:0]  data_split_spi_data;
logic [39:0]  spi_frame_data_out_comb;
typedef enum logic [5:0]{
    KEY0           =6'h00,
    KEY1           =6'h01,
    KEY2           =6'h02,
    KEY3           =6'h03,
    IV0            =6'h04,
    IV1            =6'h05,
    IV2            =6'h06,
    IV3            =6'h07,
    COUNTER_HI     =6'h08,
    COUNTER_LO     =6'h09,
    NUM_BLOCKS     =6'h0A,
    AES_CONTROL    =6'h0B,
    AES_STATUS     =6'h0C,
    VERSION        =6'h0D,
    SYSTEM_CONTROL =6'h0E,
    SYSTEM_STATUS  =6'h0F,
    NOP            =6'h3F
} register_map_t;
typedef enum logic {
    WRITE_REGISTER =1'h1,
    READ_REGISTER  =1'h0
} register_mode_wr_t;

always_ff@(posedge spi_sck, negedge nreset)begin
    if(!nreset)begin
        cfg_iv             <='0;
        cfg_key            <='0;
        cfg_counter        <='0;
        cfg_num_blocks     <='0;
        cfg_aes_control    <='0;
        cfg_system_control <='0;
        spi_frame_data_out <='0;
    end else begin
        case(rwb_split_spi_data)
            WRITE_REGISTER:begin
                case(addr_split_spi_data)
                    KEY0:           cfg_key[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0]     <=data_split_spi_data;
                    KEY1:           cfg_key[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1]     <=data_split_spi_data;
                    KEY2:           cfg_key[3*WORD_LEN_SPI-1:WORD_LEN_SPI*2]     <=data_split_spi_data;
                    KEY3:           cfg_key[4*WORD_LEN_SPI-1:WORD_LEN_SPI*3]     <=data_split_spi_data;
                    IV0:            cfg_iv[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0]      <=data_split_spi_data;
                    IV1:            cfg_iv[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1]      <=data_split_spi_data;
                    IV2:            cfg_iv[3*WORD_LEN_SPI-1:WORD_LEN_SPI*2]      <=data_split_spi_data;
                    IV3:            cfg_iv[4*WORD_LEN_SPI-1:WORD_LEN_SPI*3]      <=data_split_spi_data;
                    COUNTER_LO:     cfg_counter[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0] <=data_split_spi_data;
                    COUNTER_HI:     cfg_counter[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1] <=data_split_spi_data;
                    NUM_BLOCKS:     cfg_num_blocks                               <=data_split_spi_data[7:0];
                    AES_CONTROL:    cfg_aes_control                              <=data_split_spi_data[4:0];
                    SYSTEM_CONTROL: cfg_system_control                           <=data_split_spi_data[4:0];
                endcase
            end
            READ_REGISTER:begin
                spi_frame_data_out <= spi_frame_data_out_comb;
            end
        endcase
    end
end
always_comb 
    case(addr_split_spi_data)
        KEY0:           spi_frame_data_out_comb =cfg_key[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0];
        KEY1:           spi_frame_data_out_comb =cfg_key[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1];
        KEY2:           spi_frame_data_out_comb =cfg_key[3*WORD_LEN_SPI-1:WORD_LEN_SPI*2];
        KEY3:           spi_frame_data_out_comb =cfg_key[4*WORD_LEN_SPI-1:WORD_LEN_SPI*3];
        IV0:            spi_frame_data_out_comb =cfg_iv[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0];
        IV1:            spi_frame_data_out_comb =cfg_iv[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1];
        IV2:            spi_frame_data_out_comb =cfg_iv[3*WORD_LEN_SPI-1:WORD_LEN_SPI*2];
        IV3:            spi_frame_data_out_comb =cfg_iv[4*WORD_LEN_SPI-1:WORD_LEN_SPI*3];
        COUNTER_LO:     spi_frame_data_out_comb ={{8{1'b0}},cfg_counter[1*WORD_LEN_SPI-1:WORD_LEN_SPI*0]};
        COUNTER_HI:     spi_frame_data_out_comb ={{8{1'b0}},cfg_counter[2*WORD_LEN_SPI-1:WORD_LEN_SPI*1]};
        NUM_BLOCKS:     spi_frame_data_out_comb ={{32{(1'b0)}},cfg_num_blocks};
        AES_CONTROL:    spi_frame_data_out_comb ={{35{(1'b0)}},cfg_aes_control};
        SYSTEM_CONTROL: spi_frame_data_out_comb ={{35{(1'b0)}},cfg_system_control};
        AES_STATUS:     spi_frame_data_out_comb ={{28{(1'b0)}},cfg_aes_status};
        VERSION:        spi_frame_data_out_comb ={{32{(1'b0)}},cfg_aes_version};
        SYSTEM_STATUS:  spi_frame_data_out_comb ={{39{(1'b0)}},cfg_aes_system_status}; 
        NOP:            spi_frame_data_out_comb ='0;
        default:        spi_frame_data_out_comb ='0;
endcase
assign {rwb_split_spi_data,addr_split_spi_data,rsv_split_spi_data,data_split_spi_data} = spi_frame_data_in;


assign spi_frame_data_in = spi_spi_slave_frame_rx;
assign spi_spi_slave_frame_tx = spi_frame_data_out;
assign spi_frame_size = 40;
spi_slave spi(
    .sck(spi_sck),
    .pico(spi_pico),
    .poci(spi_poci),
    .cs(spi_cs),
    .nreset(nreset),
    .spi_slave_frame_rx(spi_spi_slave_frame_rx),
    .spi_slave_frame_tx(spi_spi_slave_frame_tx),
    .frame_size(spi_frame_size)
);
endmodule