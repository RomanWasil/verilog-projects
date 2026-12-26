`timescale 1ns/1ps
module tb_traffic_light;
    reg  clk = 0;
    reg  rst = 1;
    wire green, yellow, red;
    integer tick = 0;
    integer errors = 0;
    integer phase;

    traffic_light dut (.clk(clk), .rst(rst), .green(green), .yellow(yellow), .red(red));

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!rst) begin
            phase = tick % 9;
            if (phase < 4) begin
                if ({green, yellow, red} !== 3'b100) errors = errors + 1;
            end else if (phase < 6) begin
                if ({green, yellow, red} !== 3'b010) errors = errors + 1;
            end else begin
                if ({green, yellow, red} !== 3'b001) errors = errors + 1;
            end
            tick = tick + 1;
        end
    end

    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);
        #22 rst = 0;
        #270;
        if (errors == 0 && tick == 27) $display("PASS: 27 ticks, 0 errors");
        else $display("FAIL: %0d errors in %0d ticks", errors, tick);
        $finish;
    end
endmodule
