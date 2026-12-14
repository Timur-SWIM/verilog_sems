`timescale 1ns/1ps

module tb_sem2;

reg clk;
reg rst;
reg data_in;
reg first;
reg last;

wire divisible;

integer tests_passed;
integer tests_failed;

sem2 dut (
    .clk(clk),
    .rst(rst),
    .data_in(data_in),
    .first(first),
    .last(last),
    .divisible(divisible)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

task test_number;

    input integer number;
    input integer bit_count;

    integer i;
    reg expected;

    begin

        expected = ((number % 3) == 0);

        $display("--------------------------------");
        $display("Test number: %0d", number);

        for (i = bit_count - 1; i >= 0; i = i - 1) begin

            @(negedge clk);

            data_in = (number >> i) & 1;

            if (i == bit_count - 1)
                first = 1;
            else
                first = 0;

            if (i == 0)
                last = 1;
            else
                last = 0;

        end

        @(posedge clk);

        #1;

        first = 0;
        last = 0;

        if (divisible == expected) begin

            $display(
                "PASS: number=%0d expected=%b result=%b",
                number,
                expected,
                divisible
            );

            tests_passed = tests_passed + 1;

        end else begin

            $display(
                "FAIL: number=%0d expected=%b result=%b",
                number,
                expected,
                divisible
            );

            tests_failed = tests_failed + 1;

        end

    end

endtask


initial begin

    $dumpfile("wave.vcd");
    $dumpvars(0, tb_sem2);

    rst = 1;
    data_in = 0;
    first = 0;
    last = 0;

    tests_passed = 0;
    tests_failed = 0;

    repeat (2)
        @(posedge clk);

    @(negedge clk);
    rst = 0;

    test_number(0, 1);
    test_number(1, 1);
    test_number(2, 2);
    test_number(3, 2);
    test_number(4, 3);
    test_number(5, 3);
    test_number(6, 3);
    test_number(7, 3);
    test_number(8, 4);
    test_number(9, 4);

    test_number(12, 4);
    test_number(15, 4);
    test_number(21, 5);
    test_number(31, 5);


    $display("");
    $display("==============================");
    $display("TEST SUMMARY");
    $display("Passed: %0d", tests_passed);
    $display("Failed: %0d", tests_failed);
    $display("==============================");

    #20;

    $finish;

end

endmodule