// на вход поступает число в двоичном коде от старшего бита к младшему
// на выходе выдать делится ли число на 3, когда пришел последний бит

module sem2 (
    input wire clk,  
    input wire rst,  

    input wire data_in,   
    input wire first,    
    input wire last,       

    output reg divisible 
);

reg [1:0] state;
reg [1:0] next_state;

localparam S0 = 2'b00; 
localparam S1 = 2'b01;
localparam S2 = 2'b10;

always @(*) begin
    if (first) begin
        next_state = data_in ? S1 : S0;
    end else begin 
        case (state) 
            S0: next_state = data_in ? S1 : S0;
            S1: next_state = data_in ? S0 : S2;
            S2: next_state = data_in ? S2 : S1; 
            default: next_state = S0; 
        endcase 
    end
end

always @(posedge clk) begin
    if (rst) begin
        state <= S0;
        divisible <= 1'b0; 
    end else begin
        state <= next_state;
        if (last)
            divisible <= (next_state == S0);
    end
end

endmodule
