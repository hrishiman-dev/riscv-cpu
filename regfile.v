module regfile(
    input clk, 
    input we, 
    input [4:0] waddr, 
    input [31:0] wdata, 
    input [4:0] raddr1, 
    input [4:0] raddr2, 
    output [31:0] rdata1, 
    output [31:0] rdata2);
    
    reg [31:0] regs [31:0];

    assign rdata1 = (raddr1==0)? '0:regs[raddr1];
    assign rdata2 = (raddr2==0)? '0:regs[raddr2];

    always @(posedge clk) begin
        if(we&&waddr) regs[waddr] <= wdata;
    end

endmodule