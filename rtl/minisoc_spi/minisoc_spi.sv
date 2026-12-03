module spi_slave(
    input  logic sck,
    input  logic pico,
    output logic poci,
    input  logic cs,
    input  logic nreset,
    output logic [39:0] spi_slave_frame_rx,
    input  logic [39:0] spi_slave_frame_tx,
    input logic  [7:0]  frame_size
);

typedef enum logic [2:0]{
    IDLE,
    DATA_RX,
    DATA_TX,
    DONE
} state_t;
state_t current, next_rx,next_tx;


logic [7:0]counter_tx;
logic [7:0]counter_rx;
always_ff@(posedge sck, negedge nreset)begin
    if(!nreset)begin
        current_rx <= IDLE;
        current_tx <= IDLE;
        counter_tx <= 0;
        counter_rx <= 0;
    end else begin
        spi_slave_frame_rx[current_rx] <= pico;
        poci <= spi_slave_frame_tx[current_tx];


        if(current_rx == DATA_RX)begin
            counter_rx <= (counter_rx == frame_size-1) ? 1'b0 : counter_rx +1'b1;
        end


        if(current_tx == DATA_TX)begin
            counter_tx <= (counter_tx == frame_size-1) ? 1'b0 : counter_tx +1'b1;
        end
        


        if(current_rx == DONE)begin
            spi_slave_spi_frame_data_in <= spi_slave_frame_rx;
        end
        if(current_tx == DONE)begin
            spi_slave_frame_tx <= spi_slave_spi_frame_data_out;
        end
    end

end

always_comb begin
    case(current_rx)
        IDLE:begin
            next_rx = !cs ? DATA_RX : IDLE;
        end
        DATA_RX:begin
            next_rx = !cs ? DONE : DATA_RX;
        end
        DONE:begin
            next_rx = IDLE;
        end
        default:begin
            next_rx = IDLE;
        end
    endcase
end

always_comb begin
    case(current_tx)
        IDLE:begin
            next_tx = !cs ? DATA_TX : IDLE;
        end
        DATA_RX:begin
            next_tx = !cs ? DONE : DATA_TX;
        end
        DONE:begin
            next_tx = IDLE;
        end
        default:begin
            next_tx = IDLE;
        end
    endcase
end
endmodule