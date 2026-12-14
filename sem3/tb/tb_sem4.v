`timescale 1ns/1ps

module tb_sem4 #(
    parameter X_WIDTH = 8,
    parameter Y_WIDTH = 32
);

localparam OUT_WIDTH = 2 * Y_WIDTH;

// DUT signals

reg clk;
reg rst;

reg  signed [X_WIDTH-1:0]   x_in;
wire signed [OUT_WIDTH-1:0] y_out;

// DUT

sem4 #(
    .X_WIDTH(X_WIDTH),
    .Y_WIDTH(Y_WIDTH)
) dut (
    .clk   (clk),
    .rst   (rst),
    .x_in  (x_in),
    .y_out (y_out)
);

// Clock

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// VCD

initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_sem4);
end

// Reference model

integer cycle;

reg signed [OUT_WIDTH-1:0] expected_y;
reg signed [OUT_WIDTH-1:0] expected [0:31];

integer write_index;
integer read_index;

// y(n+1) = 3*y(n) + 2*x(n)

task calculate_expected;

    input signed [X_WIDTH-1:0] x;

    reg signed [OUT_WIDTH-1:0] x_ext;

    begin

        x_ext = {
            {(OUT_WIDTH-X_WIDTH){x[X_WIDTH-1]}},
            x
        };

        expected_y =
            3 * expected_y +
            2 * x_ext;

        expected[write_index] = expected_y;

        $display(
            "EXPECTED: x=%0d -> y=%0d",
            $signed(x),
            $signed(expected_y)
        );

        write_index = write_index + 1;

    end

endtask

// Подать следующий x
 
task send_x;

    input signed [X_WIDTH-1:0] value;

    begin

        @(negedge clk);

        x_in = value;

        calculate_expected(value);

    end

endtask

task reset_dut;
    begin
        @(negedge clk);
        rst = 1;
        x_in = 0;

        cycle = 0;
        expected_y = 0;

        write_index = 0;
        read_index = 0;

        repeat (2)
            @(posedge clk);

        @(negedge clk);
        rst = 0;
    end
endtask

// Проверка DUT

always @(posedge clk) begin

    if (!rst) begin

        cycle = cycle + 1;

        // x принят на cycle 1
        // результат появляется на cycle 3

        if ((cycle >= 3) && (read_index < write_index)) begin

            #1;

            if ($signed(y_out) === $signed(expected[read_index])) begin

                $display(
                    "PASS: cycle=%0d | y_out=%0d expected=%0d",
                    cycle,
                    $signed(y_out),
                    $signed(expected[read_index])
                );

            end
            else begin

                $display(
                    "FAIL: cycle=%0d | y_out=%0d expected=%0d",
                    cycle,
                    $signed(y_out),
                    $signed(expected[read_index])
                );

            end

            read_index = read_index + 1;
        end
    end
end

reg signed [Y_WIDTH-1:0] expected_state;
reg signed [OUT_WIDTH-1:0] expected_wide;

task calculate_expected_overflow;

    input signed [X_WIDTH-1:0] x;

    reg signed [OUT_WIDTH-1:0] x_ext;

    begin

        x_ext = {
            {(OUT_WIDTH-X_WIDTH){x[X_WIDTH-1]}},
            x
        };

        // Результат до обрезания
        expected_wide =
            3 * expected_state +
            2 * x_ext;

        expected_state =
            expected_wide[Y_WIDTH-1:0];

        $display(
            "OVERFLOW MODEL: x=%0d | wide=%0d | wrapped=%0d",
            $signed(x),
            $signed(expected_wide),
            $signed(expected_state)
        );
    end
endtask

task send_x_overflow;

    input signed [X_WIDTH-1:0] value;

    begin

        @(negedge clk);

        x_in = value;

        calculate_expected_overflow(value);

    end
endtask

// Test
 
initial begin

    $display("----------------------------------------");
    $display("SEM4 TEST");
    $display("X_WIDTH   = %0d", X_WIDTH);
    $display("Y_WIDTH   = %0d", Y_WIDTH);
    $display("OUT_WIDTH = %0d", OUT_WIDTH);
    $display("----------------------------------------");


    rst  = 1;
    x_in = 0;

    cycle = 0;

    expected_y = 0;

    write_index = 0;
    read_index  = 0;

    // Reset

    repeat (2)
        @(posedge clk);

    @(negedge clk);

    rst  = 0;
    x_in = 1;

    calculate_expected(1);
    // Остальные x
    send_x(2);
    send_x(3);
    send_x(4);
    send_x(5);
    send_x(6);
    send_x(7);
    send_x(8);
    send_x(9);
    send_x(10);

    // Даём последним данным выйти

    repeat (10)
        @(posedge clk);

    reset_dut();

    x_in = -1;
    calculate_expected(-1);

    send_x(-2);
    send_x(-3);
    send_x(-4);
    send_x(-5);
    send_x(-6);
    send_x(-7);
    send_x(-8);
    send_x(-9);
    send_x(-10);

    repeat (10)
        @(posedge clk);

    reset_dut();

    x_in = 5;
    calculate_expected(5);

    send_x(-2);
    send_x(3);
    send_x(4);
    send_x(-5);
    send_x(-6);
    send_x(7);
    send_x(8);
    send_x(-9);
    send_x(-10);

    repeat (10)
        @(posedge clk);

    reset_dut();
    x_in = 1;
    calculate_expected_overflow(1);

    send_x_overflow(2);
    send_x_overflow(3);
    send_x_overflow(4);
    send_x_overflow(5);
    send_x_overflow(6);
    send_x_overflow(7);
    send_x_overflow(8);
    send_x_overflow(9);
    send_x_overflow(10);
    send_x_overflow(2);
    send_x_overflow(3);
    send_x_overflow(4);
    send_x_overflow(5);
    send_x_overflow(6);
    send_x_overflow(7);
    send_x_overflow(8);
    send_x_overflow(9);
    send_x_overflow(10);
    $finish;
end
endmodule