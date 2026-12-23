module cpu(
    input clk,
    input reset
);
    wire [31:0] pc_out, instr, rdata1, rdata2, wdata;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] alu_op;
    wire we, imm, valid, mem_read, mem_write;
    wire mem_addr_ok, dmem_we;
    wire [31:0] i_imm, s_imm, inst_ext, b_inp;
    wire [31:0] alu_out, mem_out;

    assign i_imm = {{20{instr[31]}}, instr[31:20]};
    assign s_imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign inst_ext = mem_write ? s_imm : i_imm;
    assign b_inp = imm ? inst_ext : rdata2;

    assign mem_addr_ok = (alu_out[31:8] == 24'd0) && (alu_out[1:0] == 2'b00);
    assign dmem_we = valid && mem_write && mem_addr_ok && !reset;
    assign we = valid && !mem_write && (!mem_read || mem_addr_ok) && !reset;
    assign wdata = mem_read ? mem_out : alu_out;

    pc inst_pc(.clk(clk), .reset(reset), .pc(pc_out));
    imem inst_imem(.addr(pc_out), .instr(instr));
    decoder inst_dec(.instr(instr), .opcode(), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op), .use_imm(imm), .valid(valid), .mem_read(mem_read), .mem_write(mem_write));
    regfile inst_rf(.clk(clk), .we(we), .waddr(rd), .wdata(wdata), .raddr1(rs1), .raddr2(rs2), .rdata1(rdata1), .rdata2(rdata2));
    alu inst_alu(.a(rdata1), .b(b_inp), .op(alu_op), .result(alu_out), .zero());
    dmem inst_dmem(.clk(clk), .we(dmem_we), .addr(alu_out), .wdata(rdata2), .rdata(mem_out));
endmodule
