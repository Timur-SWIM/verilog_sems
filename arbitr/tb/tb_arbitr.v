`timescale 1ns/1ps

module tb_arbitr;

reg clk;
reg rst;

arbitr dut (
    .clk(clk),
    .rst(rst)
);


// Clock: 100 MHz
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end


// Test scenario
initial begin

    $dumpfile("wave.vcd");
    $dumpvars(0, tb_arbitr);

    rst = 1;

    #20;
    rst = 0;

    #200;

    $finish;
end

endmodule
