module decoder_tb;
    reg [31:0] instr;
    wire [6:0] opcode, funct7;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire [1:0] alu_op;

    decoder inst(instr, opcode, rd, rs1, rs2, funct3, funct7, alu_op);

    initial begin
        instr = 32'h003100B3; #10;
        if (rd == 1 && rs1 == 2 && rs2 == 3 && alu_op == 2'b00) $display("PASS add"); else $display("FAIL add");

        instr = 32'h40628233; #10;
        $display("funct7=%b funct3=%b rd=%d rs1=%d rs2=%d alu_op=%b", funct7, funct3, rd, rs1, rs2, alu_op);
        if (rd == 4 && rs1 == 5 && rs2 == 6 && alu_op == 2'b01) $display("PASS sub"); else $display("FAIL sub");

        $finish;
    end
endmodule