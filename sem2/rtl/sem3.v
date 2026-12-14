/* Задача 3.
Реализовать матричный умножитель: (A + Bj) * (C + Dj) = 
В алгоритме умножитель есть только 1,
Каждые 3 такта по шине valid передается очередной элемент матрицы A, B, C, D. 
Где A, B, C, D - знаковые 8-битные числа.
Результат умножения можно вывести на шину result
Результат можно выводить с некотроым опозданием, например, 
через 3 такта после передачи последнего элемента матрицы.
*/

module signed_mult (
    input  wire signed [8:0] a,
    input  wire signed [8:0] b,
    output wire signed [17:0] result
);

assign result = a * b;

endmodule

module sem3 (
    input wire clk,
    input wire rst,
    input signed [7:0] A,
    input signed [7:0] B,
    input signed [7:0] C,
    input signed [7:0] D,
    input valid,
    output reg signed [16:0] result_re,
    output reg signed [16:0] result_im
);

reg signed [8:0] reg_A, reg_B, reg_C, reg_D;
reg signed [17:0] P1, P2;

reg signed [8:0] mul_a;
reg signed [8:0] mul_b;
wire signed [17:0] mul_result;

signed_mult mult0 (
    .a(mul_a),
    .b(mul_b),
    .result(mul_result)
);

reg [1:0] state;

localparam MUL1 = 2'b00;
localparam MUL2 = 2'b01;
localparam MUL3 = 2'b10;

always @(*) begin
    case (state)
        MUL1: begin
            mul_a = {A[7], A};
            mul_b = {C[7], C};
        end
        MUL2: begin
            mul_a = reg_B;
            mul_b = reg_D;
        end
        MUL3: begin
            mul_a = reg_A + reg_B;
            mul_b = reg_C + reg_D;
        end
        default: begin
            mul_a = 9'sd0;
            mul_b = 9'sd0;           
        end
    endcase
end

always @(posedge clk) begin
    if (rst) begin
        state <= MUL1;

        P1 <= 0;
        P2 <= 0;

        result_re <= 0;
        result_im <= 0;

        reg_A <= 0;
        reg_B <= 0;
        reg_C <= 0;
        reg_D <= 0;
    end
    else begin
        case (state)
            MUL1: begin
                if (valid) begin
                    reg_A <= {A[7], A};
                    reg_B <= {B[7], B};
                    reg_C <= {C[7], C};
                    reg_D <= {D[7], D};

                    P1 <= mul_result;

                    state <= MUL2;
                end
            end
            MUL2: begin
                P2 <= mul_result;

                state <= MUL3;
            end
            MUL3: begin
                result_re <= P1 - P2;
                result_im <= mul_result - P1 - P2;

                state <= MUL1;
            end
            default: begin
                state <= MUL1;
            end
        endcase
    end
end

endmodule

