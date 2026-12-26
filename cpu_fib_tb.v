module cpu_fib_tb;
    reg clk = 0;
    reg reset = 1;
    always #5 clk = ~clk;

    cpu inst1(.clk(clk), .reset(reset));

    reg [31:0] expected [0:9];
    integer k;
    integer errors = 0;
    integer stores = 0;
    always @(posedge clk) if (inst1.dmem_we) stores = stores + 1;

    initial begin
        expected[0] = 1;  expected[1] = 1;  expected[2] = 2;  expected[3] = 3;
        expected[4] = 5;  expected[5] = 8;  expected[6] = 13; expected[7] = 21;
        expected[8] = 34; expected[9] = 55;
        @(negedge clk); reset = 0;
        repeat (200) @(posedge clk);
        #1;

        for (k = 0; k < 10; k = k + 1) begin
            $display("dmem byte %2d = %0d", k*4, inst1.inst_dmem.mem[k]);
            if (inst1.inst_dmem.mem[k] !== expected[k]) begin
                $display("  wrong, expected %0d", expected[k]);
                errors = errors + 1;
            end
        end
        if (stores != 10) begin
            $display("expected 10 stores, saw %0d", stores);
            errors = errors + 1;
        end
        if (inst1.pc_out !== 32'h2c) begin
            $display("expected PC to halt at 0x2c, got 0x%0h", inst1.pc_out);
            errors = errors + 1;
        end

        if (errors == 0) $display("PASS: first 10 Fibonacci numbers in dmem, CPU halted");
        else $fatal(1, "FAIL: %0d error(s)", errors);
        $finish;
    end
endmodule