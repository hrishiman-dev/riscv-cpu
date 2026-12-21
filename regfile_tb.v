module regfile_tb;

    reg we;
    reg [4:0] waddr;
    reg [31:0] wdata; 
    reg [4:0] raddr1; 
    reg [4:0] raddr2;
    wire [31:0] rdata1; 
    wire [31:0] rdata2;

    reg clk=0;
    always #5 clk=~clk;
    regfile inst1(clk, we, waddr, wdata, raddr1, raddr2, rdata1, rdata2);
    initial begin
    we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;

    we = 1; waddr = 5'd1; wdata = 32'd42;
    @(posedge clk); #1; we = 0;

    raddr1 = 5'd1; #1;
    if (rdata1 == 42) $display("PASS write/read"); else $display("FAIL");

    we = 1; waddr = 5'd0; wdata = 32'd42;
    @(posedge clk); #1; we = 0;

    raddr1 = 5'd0; #1;
    if (rdata1 == 0) $display("PASS write/read"); else $display("FAIL");
    $finish;
    end

endmodule