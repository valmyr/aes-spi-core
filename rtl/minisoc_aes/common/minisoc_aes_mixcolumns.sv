module mix_columns#(parameter STAGES_XTIMES_SERIAL = 2, STAGES_XTIMES_PARALLEL = 4)(
    input  logic        clock,
    input  logic        nreset,
    output logic        done,
    input  logic [7:0]  gf_input_data[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1],
    input  logic [7:0]  op_input_data[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1], 
    output logic [7:0]  fg_output_data[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1],
    output logic [7:0]  fg_output_data_transposed[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1],
    output logic [127:0]fg_output_data_flatten,
    input   logic       valid_i,
    output  logic       ready_o ,
    output  logic       rvalid_o,
    input   logic       rready_i
);
logic [2:0] counter;
logic [2:0] counter_nt;

logic [7:0]  op_input_data_intern[0:STAGES_XTIMES_PARALLEL-1];
logic [7:0]  fg_output_data_intern[0:STAGES_XTIMES_PARALLEL-1];
//logic [7:0]  fg_output_data_transposed[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1];
logic [7:0]  op_input_data_intern_transposed[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1];


logic [7:0]  gf_input_data_transposed[0:STAGES_XTIMES_PARALLEL-1][0:STAGES_XTIMES_PARALLEL-1];
 
typedef enum logic [2:0] {
    IDLE,
    SHIFTS,
    EXEC,
    DONE
} state_t;


state_t current, next;

logic ena_fsm;
logic clean;
generate
    genvar i, j;
    for(i = 0; i < 4; i++)begin
                gf_256#(.STAGES_XTIMES_SERIAL(STAGES_XTIMES_SERIAL), .STAGES_XTIMES_PARALLEL(STAGES_XTIMES_PARALLEL)) gf_256_ut(
                .clock(clock),
                .nreset(nreset),
                .ena(ena_fsm),
                .gf_input_data(gf_input_data_transposed[i]),
                .op_input_data(op_input_data_intern), 
                .fg_output_data(fg_output_data_intern[i]),
                .clean(clean)
            );
        for(j = 0; j < 4; j++)begin
            assign gf_input_data_transposed[i][j] = gf_input_data[i][j];
            assign fg_output_data_transposed[i][j] = fg_output_data[j][i];
            assign op_input_data_intern_transposed[i][j] =op_input_data[i][j];
        end
    end
endgenerate


assign done = current == DONE;

always_comb op_input_data_intern = op_input_data_intern_transposed[counter_nt];
always_ff@(posedge clock, negedge nreset) begin
    if(!nreset)begin
        counter <= 0;
        counter_nt <= 0;
        fg_output_data <= '{default:0};
        //op_input_data_intern <= '{default:0};
    end else begin
        case(current)
            SHIFTS:begin
                counter <= counter +1;
                counter_nt <= 0;
                fg_output_data <= '{default:0};
            end
            EXEC:begin
                counter <= 0;
                counter_nt <= counter_nt +1;
                fg_output_data[counter_nt] <= fg_output_data_intern;
            end
            IDLE:begin
                counter <= 0;
                counter_nt <= 0;
                fg_output_data <= '{default:0};               
            end
            DONE:begin
                counter <= 0;
                counter_nt <= 0;
            end

        endcase
    end
end

always_ff@(posedge clock, negedge nreset) begin
    if(!nreset)begin
        current <= IDLE;
    end else begin
        current <= next;
    end
end



logic [127:0]debug;

matrix2vec#(.MATRIX_LEN(4)) matrix2vec_debug(
    .data_in(fg_output_data_transposed),
    .data_out(fg_output_data_flatten)
);

always_comb
    case(current)
        IDLE:begin
            ready_o = 1;
            rvalid_o = 0;
            next = (valid_i && ready_o) ? SHIFTS: IDLE;
            ena_fsm = 0;
            clean = 1;
        end
        SHIFTS:begin
            ready_o = 0;
            rvalid_o = 0;
            next = (counter == STAGES_XTIMES_SERIAL-1) ? EXEC : SHIFTS;
            ena_fsm = 1;
            clean = 0;
        end
        EXEC:begin
            ready_o = 0;
            rvalid_o = 0;
            next = (counter_nt == 3) ? DONE: EXEC;
            ena_fsm = 0;
            clean = 0;

        end
        DONE:begin
            ready_o = 0;
            rvalid_o = 1;
            next = (rready_i && rvalid_o) ? IDLE:DONE;
            ena_fsm = 0;
            clean = 0;

        end
        default:begin
            next = IDLE;    
            ena_fsm =0;
            ready_o = 0;
            rvalid_o = 0;
            clean = 0;

        end
    endcase
endmodule