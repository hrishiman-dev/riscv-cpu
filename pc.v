module pc(
    input clk,
    input reset,
    output reg [31:0] pc,
    input take_branch,
    input [31:0] branch_target
);
    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 32'd0;
        else if (take_branch) pc <= branch_target;
        else pc <= pc + 32'd4;
    end
endmodule