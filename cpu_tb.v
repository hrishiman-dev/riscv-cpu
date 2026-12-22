module cpu_tb;
    reg clk = 0;
    reg reset;
    always #5 clk = ~clk;

    cpu inst_cpu(.clk(clk), .reset(reset));

    initial begin
        reset = 1;
        #12; reset = 0;

        repeat (3) @(posedge clk);
        #1;

        if (inst_cpu.inst_rf.regs[1] === 32'd1024 &&
            inst_cpu.inst_rf.regs[2] === 32'd1019 &&
            inst_cpu.inst_rf.regs[3] === 32'd5)
            $display("PASS: ADDI, ADDI, SUB");
        else
            $display("FAIL: x1=%0d x2=%0d x3=%0d",
                    inst_cpu.inst_rf.regs[1],
                    inst_cpu.inst_rf.regs[2],
                    inst_cpu.inst_rf.regs[3]);
        $finish;
    end
endmodule