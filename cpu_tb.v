module cpu_tb;
    reg clk = 0;
    reg reset;
    always #5 clk = ~clk;

    cpu inst_cpu(.clk(clk), .reset(reset));

    initial begin
        reset = 1;
        inst_cpu.inst_rf.regs[2]=5;
        inst_cpu.inst_rf.regs[3]=3;
        inst_cpu.inst_rf.regs[5]=10;
        inst_cpu.inst_rf.regs[6]=4;
        #12; reset = 0;

        @(posedge clk); #1;
        if (inst_cpu.inst_rf.regs[1]== 8) $display("PASS: add worked, x1 = %d", inst_cpu.inst_rf.regs[1]); else $display("FAIL");

        @(posedge clk); #1;
        if (inst_cpu.inst_rf.regs[4]== 6) $display("PASS: sub worked, x4 = %d", inst_cpu.inst_rf.regs[4]); else $display("FAIL");

        $finish;
    end
endmodule