`timescale 1ns/1ns
module tb_spi_master;
    reg clk = 0, rst = 1, start = 0, cpol = 0, cpha = 0, miso = 0;
    reg [7:0] tx_data = 0;
    wire sclk, mosi, cs_n, busy, done;
    wire [7:0] rx_data;

    spi_master dut (.clk(clk), .rst(rst), .start(start), .cpol(cpol), .cpha(cpha),
        .tx_data(tx_data), .miso(miso), .sclk(sclk), .mosi(mosi), .cs_n(cs_n),
        .rx_data(rx_data), .busy(busy), .done(done));

    always #5 clk = ~clk;

    // pretend slave
    reg [7:0] slave_byte = 0, slave_out = 0, slave_in = 0;

    always @(negedge cs_n) begin
        slave_out = slave_byte;
        if (cpha == 0) begin
            miso = slave_out[7];
            slave_out = slave_out << 1;
        end
    end

    always @(sclk) if (!cs_n) begin
        if ((sclk != cpol) ^ cpha)
            slave_in = {slave_in[6:0], mosi};
        else begin
            miso = slave_out[7];
            slave_out = slave_out << 1;
        end
    end

    integer mode, errors = 0;

    task transfer(input [7:0] from_master, input [7:0] from_slave);
        begin
            tx_data = from_master;
            slave_byte = from_slave;
            @(negedge clk) start = 1;
            @(negedge clk) start = 0;
            @(posedge done);
            @(negedge clk);
            if (rx_data !== from_slave || slave_in !== from_master) begin
                errors = errors + 1;
                $display("FAIL mode %0d: master got %h, slave got %h", mode, rx_data, slave_in);
            end else
                $display("ok   mode %0d: master got %h, slave got %h", mode, rx_data, slave_in);
        end
    endtask

    initial begin
        $dumpfile("spi.vcd");
        $dumpvars(0, tb_spi_master);
        repeat (3) @(negedge clk);
        rst = 0;
        for (mode = 0; mode < 4; mode = mode + 1) begin
            {cpol, cpha} = mode;
            repeat (3) @(negedge clk);
            transfer(8'hA5, 8'h3C);
            transfer(8'h81, 8'h7E);
        end
        if (errors == 0) $display("PASS: all 4 modes");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        #100000 $display("FAIL: timeout");
        $finish;
    end
endmodule
