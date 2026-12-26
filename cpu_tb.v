module cpu_tb;
    reg clk = 0;
    reg reset;
    always #5 clk = ~clk;

    cpu inst_cpu(.clk(clk), .reset(reset));

    initial begin
        reset = 1;

        #1;
        inst_cpu.inst_imem.mem[0] = 32'h40000093; // addi x1, x0, 1024
        inst_cpu.inst_imem.mem[1] = 32'hffb08113; // addi x2, x1, -5
        inst_cpu.inst_imem.mem[2] = 32'h402081b3; // sub  x3, x1, x2
        #11; reset = 0;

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