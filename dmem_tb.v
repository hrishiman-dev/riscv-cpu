`timescale 1ns/1ps

module dmem_tb;
    reg clk = 0, we = 0;
    reg [31:0] addr = 0, wdata = 0;
    wire [31:0] rdata;
    integer errors = 0;

    dmem inst1 (.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));
    always #5 clk = ~clk;

    task check(input [31:0] want, input [127:0] what);
        if (rdata !== want) begin
            errors = errors + 1;
            $display("FAIL %0s: got %0d, want %0d", what, rdata, want);
        end
    endtask

    initial begin
        @(negedge clk);
        we = 1; addr = 4; wdata = 42;
        @(posedge clk); #1;
        check(42, "write 42 at addr 4");

        @(negedge clk);
        we = 0; wdata = 99;
        @(posedge clk); #1;
        check(42, "we=0 keeps 42");

        @(negedge clk);
        we = 1; addr = 8; wdata = 17;
        @(posedge clk); #1;
        check(17, "write 17 at addr 8");

        @(negedge clk);
        we = 0; addr = 4; #1;
        check(42, "addr 4 still reads 42");

        if (errors == 0) $display("PASS: dmem");
        $finish;
    end
endmodule