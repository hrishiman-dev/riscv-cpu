module cpu(
    input clk,
    input reset
);
    wire [31:0] pc_out, instr, rdata1, rdata2, wdata;
    wire [6:0] opcode;
    wire [4:0] rd, rs1, rs2;
    wire [1:0] alu_op;
    wire we;

    assign we = (opcode==7'b0110011);

    pc inst_pc(.clk(clk), .reset(reset), .pc(pc_out));
    imem inst_imem(.addr(pc_out), .instr(instr));
    decoder inst_dec(.instr(instr), .opcode(opcode), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op));
    regfile inst_rf(.clk(clk), .we(we), .waddr(rd), .wdata(wdata), .raddr1(rs1), .raddr2(rs2), .rdata1(rdata1), .rdata2(rdata2));
    alu inst_alu(.a(rdata1), .b(rdata2), .op(alu_op), .result(wdata), .zero());

endmodule