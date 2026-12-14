// Изучить Round Robin double grant base/req???
module arbitr #(
    parameter W = 4
)(
    input wire clk,
    input wire rst,
    input [W-1:0] req;
    output [W-1:0] grant;
);

reg [1:0] p; // указатель на самый высокий приоритет
wire [W-1:0] round_req;

always @(*) begin 
    case(p)
        2'd0: round_req = req; // ptr=0: [3 2 1 0]
        2'd1: round_req = {req[2:1], req[0:3]}; // ptr=1: [2 1 0 3]
        2'd2: round_req = {req[1:0], req[3:2]}; // ptr=2:  [1 0 3 2]
        2'd3: round_req = {req[0], req[3:1]}; // ptr=3:  [0 3 2 1]
    endcase
end

always @(posedge clk) begin
    if (rst) begin

    end
    else begin

    end
end

endmodule
