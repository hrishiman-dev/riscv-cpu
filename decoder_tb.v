module decoder_tb;
    reg [31:0] instr;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] alu_op;
    wire use_imm, valid, mem_read, mem_write;

    decoder inst1(.instr(instr), .opcode(), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op), .use_imm(use_imm), .valid(valid), .mem_read(mem_read), .mem_write(mem_write));

    task check_control(input [31:0] word, input [6:0] expected);
        begin
            instr = word;
            #1;
            if ({valid, use_imm, mem_read, mem_write, alu_op} !== expected)
                $fatal(1, "wrong decoder control signals for %08h", word);
        end
    endtask

    initial begin
        check_control(32'h003100b3, 7'b1000000); // ADD
        if ({rd, rs1, rs2} !== {5'd1, 5'd2, 5'd3}) $fatal(1, "ADD registers");
        check_control(32'h40628233, 7'b1000001); // SUB
        if ({rd, rs1, rs2} !== {5'd4, 5'd5, 5'd6}) $fatal(1, "SUB registers");
        check_control(32'h003170b3, 7'b1000010); // AND
        check_control(32'h003160b3, 7'b1000011); // OR
        check_control(32'h003140b3, 7'b1000100); // XOR
        check_control(32'h40000093, 7'b1100000); // ADDI
        check_control(32'h00417093, 7'b1100010); // ANDI
        check_control(32'h00416093, 7'b1100011); // ORI
        check_control(32'h00414093, 7'b1100100); // XORI
        check_control(32'h00802403, 7'b1110000); // LW
        check_control(32'h00302423, 7'b1101000); // SW
        check_control(32'h00801403, 7'b0100000); // LH (unsupported)
        check_control(32'h00301423, 7'b0100000); // SH (unsupported)
        check_control(32'h00000000, 7'b0000000); // invalid opcode

        $display("PASS: decoder arithmetic and LW/SW");
        $finish;
    end
endmodule
