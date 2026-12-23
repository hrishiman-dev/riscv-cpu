module cpu_lw_sw_tb;
    reg clk = 0;
    reg reset = 1;
    always #5 clk = ~clk;

    cpu inst1(.clk(clk), .reset(reset));

    task check_reg(input [4:0] num, input [31:0] expected);
        begin
            if (inst1.inst_rf.regs[num] !== expected)
                $fatal(1, "x%0d: expected %0d, got %0d",
                       num, expected, inst1.inst_rf.regs[num]);
        end
    endtask

    initial begin
        #1;
        inst1.inst_imem.mem[ 0] = 32'h01000093; // addi x1, x0, 16
        inst1.inst_imem.mem[ 1] = 32'h02a00113; // addi x2, x0, 42
        inst1.inst_imem.mem[ 2] = 32'h01100193; // addi x3, x0, 17
        inst1.inst_imem.mem[ 3] = 32'h40310233; // sub  x4, x2, x3      # 25
        inst1.inst_imem.mem[ 4] = 32'h07b00413; // addi x8, x0, 123     # must survive bad loads
        inst1.inst_imem.mem[ 5] = 32'h04d00c13; // addi x24, x0, 77     # must survive SW
        inst1.inst_imem.mem[ 6] = 32'hfe20ac23; // sw   x2, -8(x1)      # byte address 8 gets 42
        inst1.inst_imem.mem[ 7] = 32'h0040a623; // sw   x4, 12(x1)      # byte address 28 gets 25
        inst1.inst_imem.mem[ 8] = 32'hff80a283; // lw   x5, -8(x1)
        inst1.inst_imem.mem[ 9] = 32'h00c0a303; // lw   x6, 12(x1)
        inst1.inst_imem.mem[10] = 32'h006283b3; // add  x7, x5, x6      # 67
        inst1.inst_imem.mem[11] = 32'h0e202e23; // sw   x2, 252(x0)     # last word
        inst1.inst_imem.mem[12] = 32'h0fc02483; // lw   x9, 252(x0)
        inst1.inst_imem.mem[13] = 32'h00301423; // sh   x3, 8(x0)       # unsupported
        inst1.inst_imem.mem[14] = 32'h00801403; // lh   x8, 8(x0)       # unsupported
        inst1.inst_imem.mem[15] = 32'h003024a3; // sw   x3, 9(x0)       # misaligned
        inst1.inst_imem.mem[16] = 32'h00902403; // lw   x8, 9(x0)       # misaligned
        inst1.inst_imem.mem[17] = 32'h10302423; // sw   x3, 264(x0)     # outside RAM
        inst1.inst_imem.mem[18] = 32'h10802403; // lw   x8, 264(x0)     # outside RAM
        inst1.inst_imem.mem[19] = 32'h00802503; // lw   x10, 8(x0)      # must still read 42

        // Run one instruction per rising edge, then let writes settle.
        @(negedge clk); reset = 0;
        repeat (20) @(posedge clk);
        #1;
        check_reg(4, 25);
        check_reg(5, 42);
        check_reg(6, 25);
        check_reg(7, 67);
        check_reg(8, 123);
        check_reg(9, 42);
        check_reg(10, 42);
        check_reg(24, 77);
        if (inst1.inst_dmem.mem[2] !== 32'd42 ||
            inst1.inst_dmem.mem[7] !== 32'd25 ||
            inst1.inst_dmem.mem[63] !== 32'd42)
            $fatal(1, "unexpected contents at byte address 8, 28, or 252");
            
        @(negedge clk); reset = 1;
        inst1.inst_imem.mem[0] = 32'h00302423; // sw x3, 8(x0)
        @(posedge clk); #1;
        if (inst1.inst_dmem.mem[2] !== 32'd42)
            $fatal(1, "SW changed memory during reset");
        @(negedge clk);
        inst1.inst_imem.mem[0] = 32'h00802403; // lw x8, 8(x0)
        @(posedge clk); #1;
        check_reg(8, 123);

        $display("PASS: LW/SW program, address bounds, and reset");
        $finish;
    end
endmodule
