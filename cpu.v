module cpu(
    input clk,
    input reset
);
    wire [31:0] pc_out, instr, rdata1, rdata2, wdata;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] alu_op;
    wire we, imm, valid, mem_read, mem_write;
    wire branch, branch_ne, alu_zero, take_branch;
    wire [31:0] b_imm, branch_target;
    wire mem_addr_ok, dmem_we;
    wire [31:0] i_imm, s_imm, inst_ext, b_inp;
    wire [31:0] alu_out, mem_out;

    assign i_imm = {{20{instr[31]}}, instr[31:20]};
    assign s_imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign inst_ext = mem_write ? s_imm : i_imm;
    assign b_inp = imm ? inst_ext : rdata2;

    // B-type offset
    assign b_imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    assign branch_target = pc_out + b_imm;
    // B(ranch)EQ(ual)  takes when rs1 - rs2 is zero, BNE when it is not.
    assign take_branch = valid && branch && (alu_zero ^ branch_ne);

    assign mem_addr_ok = (alu_out[31:8] == 24'd0) && (alu_out[1:0] == 2'b00);
    assign dmem_we = valid && mem_write && mem_addr_ok && !reset;
    assign we = valid && !mem_write && !branch && (!mem_read || mem_addr_ok) && !reset;
    assign wdata = mem_read ? mem_out : alu_out;

    pc inst_pc(.clk(clk), .reset(reset), .pc(pc_out), .take_branch(take_branch), .branch_target(branch_target));
    imem inst_imem(.addr(pc_out), .instr(instr));
    decoder inst_dec(.instr(instr), .opcode(), .rd(rd), .rs1(rs1), .rs2(rs2), .funct3(), .funct7(), .alu_op(alu_op), .use_imm(imm), .valid(valid), .mem_read(mem_read), .mem_write(mem_write), .branch(branch), .branch_ne(branch_ne));
    regfile inst_rf(.clk(clk), .we(we), .waddr(rd), .wdata(wdata), .raddr1(rs1), .raddr2(rs2), .rdata1(rdata1), .rdata2(rdata2));
    alu inst_alu(.a(rdata1), .b(b_inp), .op(alu_op), .result(alu_out), .zero(alu_zero));
    dmem inst_dmem(.clk(clk), .we(dmem_we), .addr(alu_out), .wdata(rdata2), .rdata(mem_out));
endmodule