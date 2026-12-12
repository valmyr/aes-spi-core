// CPOL = 0 clock IDLE LOW. Rising () low-to-high)
// CPHA = 0 Data is sampled on the first (leading) clock edge
module spi_slave(
    input  logic sck,
    input  logic pico,
    output logic poci,
    input  logic cs,
    input  logic nreset,
    output logic [39:0] spi_slave_frame_rx,
    input  logic [39:0] spi_slave_frame_tx,
    input  logic  [7:0]  frame_size
);

typedef enum logic [2:0]{
    IDLE,
    DATA,
    DONE
} state_t;
state_t current,next;

logic [39:0] spi_slave_frame_rx_reg;
logic [39:0] spi_slave_frame_tx_reg;

logic cs_reg;
logic [7:0]counter;
always_ff@(posedge sck, negedge nreset)begin
    if(!nreset)begin
        counter <= 0;
        spi_slave_frame_tx_reg <=0;
        spi_slave_frame_rx_reg <=0;
        cs_reg<=1;
    end else begin
        spi_slave_frame_rx_reg[counter] <= pico;
        poci <= spi_slave_frame_tx_reg[counter];
        cs_reg <= cs;
        if(current == DATA)begin
            counter <= (counter == frame_size-1) || cs ? 1'b0 : counter +1'b1;
        end
        if(current == DONE)begin
            spi_slave_frame_tx_reg <= spi_slave_frame_tx;
            spi_slave_frame_rx <= spi_slave_frame_rx_reg;

        end
    end

end
always_ff@(posedge sck, negedge nreset)begin
    if(!nreset)begin
        current <= IDLE;
    end else begin
        current <= next;
    end
end


always_comb begin
    case(current)
        IDLE:begin
            next = !cs ? DATA : IDLE;
        end
        DATA:begin
            next = cs || (counter == frame_size-1)  ? DONE : DATA;
        end
        DONE:begin
            next = IDLE;
        end
        default:begin
            next = IDLE;
        end
    endcase
end
endmodule