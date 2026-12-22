module alu(
    input  [31:0] a,
    input  [31:0] b,
    input  [2:0]  op,
    output reg [31:0] result,
    output zero
);
    always @(*) begin
        case (op)
            3'd0: result=a+b;
            3'd1: result=a-b;
            3'd2: result=a&b;
            3'd3: result=a|b;
            3'd4: result=a^b;
            default: result=32'd0;
        endcase
    end

    assign zero=(result == 32'd0);
endmodule
