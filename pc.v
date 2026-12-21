module pc(
    input clk,
    input reset,
    output reg [31:0] pc
);
    always @(posedge clk or posedge reset) begin
        pc <= reset? '0:pc+4;
    end
endmodule