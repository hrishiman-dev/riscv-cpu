module decoder_tb;
    reg [31:0] instr;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] alu_op;
    wire use_imm, valid, mem_read, mem_write, branch, branch_ne;

    decoder inst1(.instr(instr), .opcode(), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op), .use_imm(use_imm), .valid(valid), .mem_read(mem_read), .mem_write(mem_write), .branch(branch), .branch_ne(branch_ne));

    task check_control(input [31:0] word, input [8:0] expected);
        begin
            instr = word;
            #1;
            if ({valid, use_imm, mem_read, mem_write, branch, branch_ne, alu_op} !== expected)
                $fatal(1, "wrong decoder control signals for %08h", word);
        end
    endtask

    initial begin
        check_control(32'h003100b3, 9'b100000000); // ADD
        if ({rd, rs1, rs2} !== {5'd1, 5'd2, 5'd3}) $fatal(1, "ADD registers");
        check_control(32'h40628233, 9'b100000001); // SUB
        if ({rd, rs1, rs2} !== {5'd4, 5'd5, 5'd6}) $fatal(1, "SUB registers");
        check_control(32'h003170b3, 9'b100000010); // AND
        check_control(32'h003160b3, 9'b100000011); // OR
        check_control(32'h003140b3, 9'b100000100); // XOR
        check_control(32'h40000093, 9'b110000000); // ADDI
        check_control(32'h00417093, 9'b110000010); // ANDI
        check_control(32'h00416093, 9'b110000011); // ORI
        check_control(32'h00414093, 9'b110000100); // XORI
        check_control(32'h00802403, 9'b111000000); // LW
        check_control(32'h00302423, 9'b110100000); // SW
        check_control(32'h00801403, 9'b010000000); // LH (unsupported)
        check_control(32'h00301423, 9'b010000000); // SH (unsupported)
        check_control(32'h00208463, 9'b100010001); // BEQ x1, x2, +8
        if ({rs1, rs2} !== {5'd1, 5'd2}) $fatal(1, "BEQ registers");
        check_control(32'hfe0214e3, 9'b100011001); // BNE x4, x0, -24
        check_control(32'h0020c463, 9'b000000000); // BLT (unsupported)
        check_control(32'h00000000, 9'b000000000); // invalid opcode

        $display("PASS: decoder arithmetic, LW/SW, BEQ and BNE");
        $finish;
    end
endmodule