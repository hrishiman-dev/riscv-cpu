module cpu_branch_tb;
    reg clk = 0;
    reg reset = 1;
    always #5 clk = ~clk;

    cpu inst1(.clk(clk), .reset(reset));

    initial begin
        #1;
        inst1.inst_imem.mem[ 0] = 32'h00000513; // addi x10, x0, 0       # counter (registers start unknown)
        inst1.inst_imem.mem[ 1] = 32'h00500093; // addi x1, x0, 5
        inst1.inst_imem.mem[ 2] = 32'h00500113; // addi x2, x0, 5
        inst1.inst_imem.mem[ 3] = 32'h00700193; // addi x3, x0, 7
        inst1.inst_imem.mem[ 4] = 32'h06300413; // addi x8, x0, 99       # x8 should survive
        inst1.inst_imem.mem[ 5] = 32'h00308463; // beq  x1, x3, +8       # not taken
        inst1.inst_imem.mem[ 6] = 32'h00150513; // addi x10, x10, 1      # runs
        inst1.inst_imem.mem[ 7] = 32'h00208463; // beq  x1, x2, +8       # taken (offset bits spell rd = x8)
        inst1.inst_imem.mem[ 8] = 32'h06450513; // addi x10, x10, 100    # skipped
        inst1.inst_imem.mem[ 9] = 32'h00209463; // bne  x1, x2, +8       # not taken
        inst1.inst_imem.mem[10] = 32'h00250513; // addi x10, x10, 2      # runs
        inst1.inst_imem.mem[11] = 32'h00309463; // bne  x1, x3, +8       # taken
        inst1.inst_imem.mem[12] = 32'h06450513; // addi x10, x10, 100    # skipped
        inst1.inst_imem.mem[13] = 32'h00000663; // beq  x0, x0, +12      # forward to 0x40
        inst1.inst_imem.mem[14] = 32'h00450513; // addi x10, x10, 4      # reached by the backward branch
        inst1.inst_imem.mem[15] = 32'h00000463; // beq  x0, x0, +8       # on to 0x44
        inst1.inst_imem.mem[16] = 32'hfe000ce3; // beq  x0, x0, -8       # backward to 0x38
        inst1.inst_imem.mem[17] = 32'h00000063; // beq  x0, x0, 0        # halt

        @(negedge clk); reset = 0;
        repeat (30) @(posedge clk);
        #1;
        if (inst1.inst_rf.regs[10] !== 32'd7)
            $fatal(1, "x10: expected 7, got %0d", inst1.inst_rf.regs[10]);
        if (inst1.inst_rf.regs[8] !== 32'd99)
            $fatal(1, "a branch wrote a register: x8 = %0d", inst1.inst_rf.regs[8]);
        if (inst1.pc_out !== 32'h44)
            $fatal(1, "expected PC 0x44, got 0x%0h", inst1.pc_out);

        $display("PASS: BEQ/BNE taken, not taken, forward and backward");
        $finish;
    end
endmodule