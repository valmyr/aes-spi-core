module tb;

parameter BYTE = 8;
logic clock,nreset;

logic uut_mix_columns_inv_rready_i_reg;
parameter MAX_VECTOR = 10;

logic [31:0] cnt,cnt_next;
logic [255:0] test_vectors [0:MAX_VECTOR-1];
logic array_finish;
logic [127:0] data;
logic [7:0]x_data[0:3][0:3];
logic [7:0]y_data[0:3][0:3];
logic [7:0]c_data[0:3][0:3];
logic ena;
//Mix Columns
logic       ut_mixcolumns_ena;
logic       ut_mixcolumns_done;
logic [7:0] ut_mixcolumns_gf_input_data[0:3][0:3];
logic [7:0] ut_mixcolumns_op_input_data_packed[3:0][3:0];
logic [3:0][3:0][7:0] ut_mixcolumns_op_input_data_unpacked;
/*
0E 0B 0D 09
09 0E 0B 0D
0D 09 0E 0B
0B 0D 09 0E
*/
assign ut_mixcolumns_op_input_data_unpacked = '{
    '{8'h0E, 8'h0B, 8'h0D, 8'h09},
    '{8'h09, 8'h0E, 8'h0B, 8'h0D},
    '{8'h0D, 8'h09, 8'h0E, 8'h0B},
    '{8'h0B, 8'h0D, 8'h09, 8'h0E}
};

//assign ut_mixcolumns_op_input_data_unpacked = '{
//    '{8'h02, 8'h03, 8'h01, 8'h01},
//    '{8'h01, 8'h02, 8'h03, 8'h01},
//    '{8'h01, 8'h01, 8'h02, 8'h03},
//    '{8'h03, 8'h01, 8'h01, 8'h02}
//};
always_comb begin
    for (int i = 0; i < 4; i++) begin
        for (int j = 0; j < 4; j++) begin
            ut_mixcolumns_op_input_data_packed[i][j] = ut_mixcolumns_op_input_data_unpacked[i][j];
        end
    end
end
logic done;
logic clean;

logic       uut_mix_columns_inv_valid_i;
logic       uut_mix_columns_inv_ready_o;
logic       uut_mix_columns_inv_rvalid_o;
logic       uut_mix_columns_inv_rready_i;

logic [7:0]uut_mix_columns_inv_gf_input_data[0:3][0:3];
logic [7:0]uut_mix_columns_inv_op_input_data[0:3][0:3];
logic [7:0]uut_mix_columns_inv_fg_output_data[0:3][0:3];
logic [127:0]uut_mix_columns_inv_fg_output_data_flatten;

assign uut_mix_columns_inv_op_input_data = ut_mixcolumns_op_input_data_packed;
mix_columns#(.STAGES_XTIMES_SERIAL(8),.STAGES_XTIMES_PARALLEL(4)) mixcolumns_uut(
    .clock(clock),
    .nreset(nreset),
    .gf_input_data(uut_mix_columns_inv_gf_input_data),
    .op_input_data(uut_mix_columns_inv_op_input_data), 
    .fg_output_data(uut_mix_columns_inv_fg_output_data),
    .fg_output_data_flatten(uut_mix_columns_inv_fg_output_data_flatten),
    .valid_i(uut_mix_columns_inv_valid_i),
    .ready_o(uut_mix_columns_inv_ready_o),
    .rvalid_o(uut_mix_columns_inv_rvalid_o),
    .rready_i(uut_mix_columns_inv_rready_i)
);
assign  x_data[3][3] = data[ 1*BYTE-1: 0*BYTE];
assign  x_data[3][2] = data[ 2*BYTE-1: 1*BYTE];
assign  x_data[3][1] = data[ 3*BYTE-1: 2*BYTE];
assign  x_data[3][0] = data[ 4*BYTE-1: 3*BYTE];
assign  x_data[2][3] = data[ 5*BYTE-1: 4*BYTE];
assign  x_data[2][2] = data[ 6*BYTE-1: 5*BYTE];
assign  x_data[2][1] = data[ 7*BYTE-1: 6*BYTE];
assign  x_data[2][0] = data[ 8*BYTE-1: 7*BYTE];
assign  x_data[1][3] = data[ 9*BYTE-1: 8*BYTE];
assign  x_data[1][2] = data[10*BYTE-1: 9*BYTE];
assign  x_data[1][1] = data[11*BYTE-1:10*BYTE];
assign  x_data[1][0] = data[12*BYTE-1:11*BYTE];
assign  x_data[0][3] = data[13*BYTE-1:12*BYTE];
assign  x_data[0][2] = data[14*BYTE-1:13*BYTE];
assign  x_data[0][1] = data[15*BYTE-1:14*BYTE];
assign  x_data[0][0] = data[16*BYTE-1:15*BYTE];
initial begin 
	// Basic: dump all signals from tb_top downward, all hierarchy
    $fsdbDumpfile("waves.fsdb");
    // Dump multi-dimensional arrays (memories, packed arrays)
    //6353e08c0960e104cd70b751bacad0e7
    $fsdbDumpMDA();
    $fsdbDumpvars(0, tb);         // 0 = all levels of hierarchy


    $readmemh("../tb/inv_mix_col.mem",test_vectors);

    //x_data[0][3] = data[ 1*BYTE-1: 0*BYTE];
    //x_data[0][2] = data[ 2*BYTE-1: 1*BYTE];
    //x_data[0][1] = data[ 3*BYTE-1: 2*BYTE];
    //x_data[0][0] = data[ 4*BYTE-1: 3*BYTE];
    //x_data[1][3] = data[ 5*BYTE-1: 4*BYTE];
    //x_data[1][2] = data[ 6*BYTE-1: 5*BYTE];
    //x_data[1][1] = data[ 7*BYTE-1: 6*BYTE];
    //x_data[1][0] = data[ 8*BYTE-1: 7*BYTE];
    //x_data[2][3] = data[ 9*BYTE-1: 8*BYTE];
    //x_data[2][2] = data[10*BYTE-1: 9*BYTE];
    //x_data[2][1] = data[11*BYTE-1:10*BYTE];
    //x_data[2][0] = data[12*BYTE-1:11*BYTE];
    //x_data[3][3] = data[13*BYTE-1:12*BYTE];
    //x_data[3][2] = data[14*BYTE-1:13*BYTE];
    //x_data[3][1] = data[15*BYTE-1:14*BYTE];
    //x_data[3][0] = data[16*BYTE-1:15*BYTE];

    //x_data[0][0] = data[ 1*BYTE-1: 0*BYTE];
    //x_data[0][1] = data[ 2*BYTE-1: 1*BYTE];
    //x_data[0][2] = data[ 3*BYTE-1: 2*BYTE];
    //x_data[0][3] = data[ 4*BYTE-1: 3*BYTE];
    //x_data[1][0] = data[ 5*BYTE-1: 4*BYTE];
    //x_data[1][1] = data[ 6*BYTE-1: 5*BYTE];
    //x_data[1][2] = data[ 7*BYTE-1: 6*BYTE];
    //x_data[1][3] = data[ 8*BYTE-1: 7*BYTE];
    //x_data[2][0] = data[ 9*BYTE-1: 8*BYTE];
    //x_data[2][1] = data[10*BYTE-1: 9*BYTE];
    //x_data[2][2] = data[11*BYTE-1:10*BYTE];
    //x_data[2][3] = data[12*BYTE-1:11*BYTE];
    //x_data[3][0] = data[13*BYTE-1:12*BYTE];
    //x_data[3][1] = data[14*BYTE-1:13*BYTE];
    //x_data[3][2] = data[15*BYTE-1:14*BYTE];
    //x_data[3][3] = data[16*BYTE-1:15*BYTE];

    //x_data[0][0] = 8'h63;
    //x_data[1][0] = 8'heb;
    //x_data[2][0] = 8'h9f;
    //x_data[3][0] = 8'ha0;
    //x_data[0][1] = 8'h2f;
    //x_data[1][1] = 8'h93;
    //x_data[2][1] = 8'h92;
    //x_data[3][1] = 8'hc0;
    //x_data[0][2] = 8'haf;
    //x_data[1][2] = 8'hc7;
    //x_data[2][2] = 8'hab;
    //x_data[3][2] = 8'h30;
    //x_data[0][3] = 8'ha2;
    //x_data[1][3] = 8'h20;
    //x_data[2][3] = 8'hcb;
    //x_data[3][3] = 8'h2b;


    //y_data[0][0] = 8'h2;
    //y_data[0][1] = 8'h3;
    //y_data[0][2] = 8'h1;
    //y_data[0][3] = 8'h1;
    //y_data[1][0] = 8'h1;
    //y_data[1][1] = 8'h2;
    //y_data[1][2] = 8'h3;
    //y_data[1][3] = 8'h1;
    //y_data[2][0] = 8'h1;
    //y_data[2][1] = 8'h1;
    //y_data[2][2] = 8'h2;
    //y_data[2][3] = 8'h3;
    //y_data[3][0] = 8'h3;
    //y_data[3][1] = 8'h1;
    //y_data[3][2] = 8'h1;
    //y_data[3][3] = 8'h2;



	clock = 0;
	nreset =0;
	#1ns
	nreset =1;
    #1ns
	nreset = 0;
	#1ns
	nreset=1;



	


end


logic [7:0]addr;

logic [127:0]inv_mix,ref_inv_mix;
assign {data,ref_inv_mix} = test_vectors[cnt];
assign uut_mix_columns_inv_gf_input_data = x_data;
// alvo d6aa74fdd2af72fadaa678f1d6ab76fe
//round[ 1].is_row bd6e7c3df2b5779e0b61216e8b10b689
//round[ 1].im_col 4773b91ff72f354361cb018ea1e6cf2c
 
always #10ns clock = ~clock;
typedef enum logic [2:0] {
    ACK_START,
    START,
    WAIT_S,
    REQ_WAIT,
    DONE
}  state_t;

state_t next, current;
assign array_finish = cnt == MAX_VECTOR;
always_comb begin
    case(current)
        ACK_START:begin
            next = uut_mix_columns_inv_ready_o?  START : ACK_START;
            uut_mix_columns_inv_valid_i = 0;
            uut_mix_columns_inv_rready_i = 0;
            cnt_next = cnt;
        end
        START:begin
            uut_mix_columns_inv_valid_i = 1;
            uut_mix_columns_inv_rready_i = 0;
            next = uut_mix_columns_inv_valid_i && uut_mix_columns_inv_ready_o?  WAIT_S : START;
            cnt_next = cnt;
        end
        WAIT_S:begin
            uut_mix_columns_inv_valid_i = 0;
            cnt_next = cnt;
            if((uut_mix_columns_inv_rvalid_o))begin
                next = REQ_WAIT;
                uut_mix_columns_inv_rready_i = 1;
            end else begin
               next = WAIT_S;
               uut_mix_columns_inv_rready_i = 0;
            end
        end
        REQ_WAIT:begin
            next = uut_mix_columns_inv_ready_o && uut_mix_columns_inv_rready_i?  DONE : REQ_WAIT;
            uut_mix_columns_inv_valid_i = 0;
            uut_mix_columns_inv_rready_i = 1;
            cnt_next = cnt;
        end
        DONE: begin
            uut_mix_columns_inv_valid_i = 0;
            uut_mix_columns_inv_rready_i = 1;

            if (cnt == MAX_VECTOR-1) begin
                cnt_next = cnt;
                next = DONE;
            end else begin
                cnt_next = cnt + 1;
                next = ACK_START;
            end
        end
        default:begin
            uut_mix_columns_inv_valid_i = 0;
            uut_mix_columns_inv_rready_i = 0;
            next = ACK_START;
            cnt_next = 0;
        end
    endcase
end


always_ff@(posedge clock, negedge nreset)begin
    if(!nreset)begin
        current <=ACK_START;
        cnt <=0;
        uut_mix_columns_inv_rready_i_reg <=0;
    end else begin
        current <= next;
        cnt <= cnt_next;
        if(cnt == MAX_VECTOR-1) begin
            $display("finalizando tb");
            //$toggle_stop();
            // Exporta o arquivo SAIF
            //$toggle_report("../sim/atividade_chaveamento.saif", 1.0e-9, "tb.uut_aes_core");
            $finish;
            $fsdbDumpoff;

        end

        if (uut_mix_columns_inv_ready_o && uut_mix_columns_inv_rready_i && current === REQ_WAIT) begin
            if (ref_inv_mix == uut_mix_columns_inv_fg_output_data_flatten) begin
                $display("\[PASS] cnt=%0d | out=%h | exp=%h", cnt+1, uut_mix_columns_inv_fg_output_data_flatten, ref_inv_mix);
            end else begin
                $display("[FAIL] cnt=%0d | out=%h | exp=%h", cnt+1, uut_mix_columns_inv_fg_output_data_flatten, ref_inv_mix);
            end
        end

    end
end

endmodule
