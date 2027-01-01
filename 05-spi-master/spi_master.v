module spi_master #(parameter CLKS_PER_HALF = 4) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       cpol,
    input  wire       cpha,
    input  wire [7:0] tx_data,
    input  wire       miso,
    output reg        sclk,
    output reg        mosi,
    output reg        cs_n,
    output reg  [7:0] rx_data,
    output reg        busy,
    output reg        done
);

    // clock divider: one tick every CLKS_PER_HALF clocks while busy
    reg [7:0] cnt;
    wire tick = (cnt == CLKS_PER_HALF - 1);

    always @(posedge clk) begin
        if (rst || !busy || tick)
            cnt <= 0;
        else
            cnt <= cnt + 1;
    end

    // state machine
    localparam IDLE = 2'd0, TRANSFER = 2'd1, FINISH = 2'd2;
    reg [1:0] state;
    reg [3:0] edge_count;

    always @(posedge clk) begin
        if (rst) begin
            state      <= IDLE;
            sclk       <= 0;
            cs_n       <= 1;
            busy       <= 0;
            done       <= 0;
            edge_count <= 0;
        end else begin
            done <= 0;
            case (state)
                IDLE: begin
                    sclk       <= cpol;
                    cs_n       <= 1;
                    busy       <= 0;
                    edge_count <= 0;
                    if (start) begin
                        cs_n  <= 0;
                        busy  <= 1;
                        state <= TRANSFER;
                    end
                end
                TRANSFER: if (tick) begin
                    sclk       <= ~sclk;
                    edge_count <= edge_count + 1;
                    if (edge_count == 15)
                        state <= FINISH;
                end
                FINISH: if (tick) begin
                    cs_n  <= 1;
                    busy  <= 0;
                    done  <= 1;
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

    // shift registers
    reg [7:0] tx_shift;
    reg [7:0] rx_shift;
    wire sample_edge = (edge_count[0] == cpha);

    always @(posedge clk) begin
        if (rst) begin
            mosi     <= 0;
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data  <= 0;
        end else if (state == IDLE && start) begin
            if (cpha == 0) begin
                mosi     <= tx_data[7];
                tx_shift <= {tx_data[6:0], 1'b0};
            end else begin
                tx_shift <= tx_data;
            end
        end else if (state == TRANSFER && tick) begin
            if (sample_edge) begin
                rx_shift <= {rx_shift[6:0], miso};
            end else begin
                mosi     <= tx_shift[7];
                tx_shift <= {tx_shift[6:0], 1'b0};
            end
        end else if (state == FINISH && tick) begin
            rx_data <= rx_shift;
        end
    end
endmodule
