module tb;
logic nreset;
logic clock;
localparam PACKAGE_LEN = 40;
localparam MAX_VECTOR = 10000;

typedef enum logic [2:0]{
    IDLE,
    DATA,
    DONE
}state_t;

state_t current, next;
//registers only read
logic [11:0]  unit_cfg_aes_status;
logic [7:0]   unit_cfg_aes_version;
logic         unit_cfg_aes_system_status;
//registers read/write
logic [127:0] unit_cfg_iv;
logic [127:0] unit_cfg_key;
logic [63:0]  unit_cfg_counter;
logic [7:0]   unit_cfg_num_blocks;
logic [4:0]   unit_cfg_aes_control;
logic [4:0]   unit_cfg_system_control;


logic         unit_spi_sck;
logic         unit_spi_pico;
logic         unit_spi_poci;
logic         unit_spi_cs;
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



logic [PACKAGE_LEN -1:0] array_test[MAX_VECTOR-1:0];

assign unit_cfg_aes_status = 1;
assign unit_cfg_aes_version =10;
assign unit_cfg_aes_system_status =20;
spi_aes_wrapper unit_spi_aes_wrapper(
    .nreset(nreset),

    //registers only read
    .cfg_aes_status(unit_cfg_aes_status),
    .cfg_aes_version(unit_cfg_aes_version),
    .cfg_aes_system_status(unit_cfg_aes_system_status),
    //registers read/write
    .cfg_iv(unit_cfg_iv),
    .cfg_key(unit_cfg_key),
    .cfg_counter(unit_cfg_counter),
    .cfg_num_blocks(unit_cfg_num_blocks),
    .cfg_aes_control(unit_cfg_aes_control),
    .cfg_system_control(unit_cfg_system_control),

    .spi_sck(unit_spi_sck),
    .spi_pico(unit_spi_pico),
    .spi_poci(unit_spi_poci),
    .spi_cs(unit_spi_cs)
);

assign unit_spi_sck =clock;

initial begin
    $display("Executando tb");

    $readmemh("../tb/spi_wrapper_vector.mem",array_test);
    // Basic: dump all signals from tb_top downward, all hierarchy
    $fsdbDumpfile("waves.fsdb");
    // Dump multi-dimensional arrays (memories, packed arrays)
    $fsdbDumpMDA();
    $fsdbDumpvars(0, tb);         // 0 = all levels of hierarchy
    

	clock = 0;
	nreset =1;
	#100ns
	nreset = 0;
	#5ns
	nreset=1;






end

logic         rwb_split_spi_data;
logic [5:0]   addr_split_spi_data;
logic         rsv_split_spi_data;
logic [31:0]  data_split_spi_data;

logic [39:0] spi_frame_data_in;
logic [39:0] spi_frame_data_in0;
logic [7:0] counter;
logic [7:0] ptx;
localparam WORD_LEN_SPI = 32;

always #1 clock = ~clock;
always_ff@(posedge clock,negedge nreset)begin
    if(!nreset)begin
        counter <= 0;
        unit_spi_cs <=1;
        unit_spi_pico <=0;
        ptx <= 0;
        current <= IDLE;
    end else begin
        current <= next;
        unit_spi_pico <= !unit_spi_cs ? spi_frame_data_in[counter]: '0;
        if(current == IDLE || current == DONE)
            unit_spi_cs <= 1;
        else if(current == DATA)
            unit_spi_cs <= 0;

        if(current == DATA)
            counter <=(counter == PACKAGE_LEN-1) || unit_spi_cs? 1'b0 : counter + 1'b1;

        if(current == DONE)begin
            ptx <= (ptx == MAX_VECTOR-1) ?ptx : ptx + 1'b1;
            $display("phase = %d, spi_frame_data_in = %x,",ptx, spi_frame_data_in);

        end
        $display("%x \n",{spi_frame_data_in,unit_cfg_iv,unit_cfg_key,unit_cfg_counter,unit_cfg_num_blocks,unit_cfg_aes_control,unit_cfg_system_control});
        //if(!rwb_split_spi_data && (unit_cfg_key[31:0] == array_test[ptx][31:0]))
        //    $display("print....");
        if(ptx == MAX_VECTOR-1)begin
            $fsdbDumpoff;
            $finish;
        end
    end
end
assign spi_frame_data_in = array_test[ptx];
assign spi_frame_data_in0 = array_test[ptx+1];

always_comb case(current)
    IDLE:begin
        next = (ptx == MAX_VECTOR-1) ? IDLE : DATA;
    end
    DATA:begin
        next = (counter == PACKAGE_LEN -1) ? DONE : DATA;
    end
    DONE:begin
        next = IDLE;
    end
endcase
endmodule
