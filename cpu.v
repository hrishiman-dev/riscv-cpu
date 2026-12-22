module cpu(
    input clk,
    input reset
);
    wire [31:0] pc_out, instr, rdata1, rdata2, wdata;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] alu_op;
    wire we, imm, valid;
    wire [31:0] b_inp, inst_ext;

    assign inst_ext = {{20{instr[31]}}, instr[31:20]};
    assign b_inp = imm ? inst_ext : rdata2;
    assign we = valid && !reset;

    pc inst_pc(.clk(clk), .reset(reset), .pc(pc_out));
    imem inst_imem(.addr(pc_out), .instr(instr));
    decoder inst_dec(.instr(instr), .opcode(), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op), .use_imm(imm), .valid(valid));
    regfile inst_rf(.clk(clk), .we(we), .waddr(rd), .wdata(wdata), .raddr1(rs1), .raddr2(rs2), .rdata1(rdata1), .rdata2(rdata2));
    alu inst_alu(.a(rdata1), .b(b_inp), .op(alu_op), .result(wdata), .zero());
endmodule
