/* 
Модуль долгого умножителя за 2 такта
один такт тратится на запись в регистр
*/
module long_mult #(
    parameter WIDTH = 32
)(
    input wire clk,
    input wire rst,
    input wire signed [WIDTH - 1:0] a,
    input wire signed [WIDTH - 1:0] b,
    output reg signed [(2*WIDTH) - 1:0] res
);

reg signed [WIDTH - 1:0] reg_a;
reg signed [WIDTH - 1:0] reg_b;
reg signed [(2*WIDTH) - 1:0] reg_mul;

always @(posedge clk) begin
    if (rst) begin
        reg_a <= 0;
        reg_b <= 0;
        reg_mul <= 0;
        res <= 0;
    end
    else begin
        reg_a <= a;
        reg_b <= b;

        reg_mul <= reg_a * reg_b;

        res <= reg_mul;
    end
end
endmodule


module sem4  #(
    parameter X_WIDTH = 8,
    parameter Y_WIDTH = 32
)(
    input wire clk,
    input wire rst,
    input wire signed [X_WIDTH-1:0] x_in,
    output wire signed [(2*Y_WIDTH)-1:0] y_out
);

// Коэффициенты
localparam signed [Y_WIDTH-1:0] C27 = 27;
localparam signed [Y_WIDTH-1:0] C18 = 18;
localparam signed [Y_WIDTH-1:0] C6  = 6;
localparam signed [Y_WIDTH-1:0] C2  = 2;

wire signed [Y_WIDTH-1:0] x_current;

assign x_current = {{(Y_WIDTH-X_WIDTH){x_in[X_WIDTH-1]}},
                    x_in};

reg signed [Y_WIDTH-1:0] x_d1, x_d2;

always @(posedge clk) begin
    if (rst) begin
        x_d1 <= 0;
        x_d2 <= 0;
    end
    else begin
        x_d2 <= x_d1;
        x_d1 <= x_current;
    end
end

wire signed [(2*Y_WIDTH)-1:0] mul_27;
wire signed [(2*Y_WIDTH)-1:0] mul_18;
wire signed [(2*Y_WIDTH)-1:0] mul_6;
wire signed [(2*Y_WIDTH)-1:0] mul_2;

wire signed [(2*Y_WIDTH)-1:0] y_sum;
wire signed [Y_WIDTH-1:0] y_feedback;
assign y_feedback = y_sum[Y_WIDTH-1:0];


// 27 * y_feedback
long_mult #(.WIDTH(Y_WIDTH)) mult_27 (
    .clk(clk),
    .rst(rst),
    .a(y_feedback),
    .b(C27),
    .res(mul_27)
);

// 18 * x[n-2]
long_mult #(.WIDTH(Y_WIDTH)) mult_18 (
    .clk(clk),
    .rst(rst),
    .a(x_d2),
    .b(C18),
    .res(mul_18)
);

// 6 * x[n-1]
long_mult #(.WIDTH(Y_WIDTH)) mult_6 (
    .clk(clk),
    .rst(rst),
    .a(x_d1),
    .b(C6),
    .res(mul_6)
);

// 2 * x[n]
long_mult #(.WIDTH(Y_WIDTH)) mult_2 (
    .clk(clk),
    .rst(rst),
    .a(x_current),
    .b(C2),
    .res(mul_2)
);

assign y_sum = mul_27 + mul_18 + mul_6 + mul_2;
assign y_out = y_sum;

endmodule