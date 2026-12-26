`timescale 1ns/1ps
module tb_seq_detect;
    reg  clk = 0;
    reg  rst = 1;
    reg  din = 0;
    wire found;
    integer matches = 0;

    seq_detect dut (.clk(clk), .rst(rst), .din(din), .found(found));

    always #5 clk = ~clk;

    always @(posedge clk)
        if (found) matches = matches + 1;

    task send(input b);
        begin
            din = b;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $dumpfile("seq_detect.vcd");
        $dumpvars(0, tb_seq_detect);
        #22 rst = 0;

        // Test 1: one match (1011)
        send(1); send(0); send(1); send(1);
        send(0); send(0); send(0);

        // Test 2: overlapping, 1011011 gives 2 matches
        send(1); send(0); send(1); send(1); send(0); send(1); send(1);
        send(0); send(0); send(0);

        // Test 3: no match anywhere
        send(1); send(0); send(0); send(1); send(1); send(1);
        send(0); send(1); send(0); send(1); send(0); send(0);

        if (matches === 3) $display("PASS: matches = %0d", matches);
        else               $display("FAIL: matches = %0d (expected 3)", matches);
        $finish;
    end
endmodule
