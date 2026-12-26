module decoder(
    input [31:0] instr,
    output [6:0] opcode,
    output [4:0] rd, rs1, rs2,
    output [2:0] funct3,
    output [6:0] funct7,
    output reg[2:0] alu_op,
    output use_imm,
    output reg valid,
    output reg mem_read, mem_write,
    output reg branch, branch_ne
);
    assign opcode = instr[6:0];
    assign rd = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign funct7 = instr[31:25];
    assign use_imm = (opcode == 7'h13 || opcode == 7'h03 || opcode == 7'h23);

    always @(*) begin
        alu_op = 3'd0;
        valid  = 1'b1;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        branch    = 1'b0;
        branch_ne = 1'b0;
        case (opcode)
            7'h33: begin
                case ({funct7, funct3})
                    {7'h00, 3'b000}: alu_op = 3'd0; // ADD
                    {7'h20, 3'b000}: alu_op = 3'd1; // SUB
                    {7'h00, 3'b111}: alu_op = 3'd2; // AND
                    {7'h00, 3'b110}: alu_op = 3'd3; // OR
                    {7'h00, 3'b100}: alu_op = 3'd4; // XOR
                    default: valid = 1'b0;
                endcase
            end
            7'h13: begin
                case (funct3)
                    3'b000: alu_op = 3'd0; // ADDI
                    3'b111: alu_op = 3'd2; // ANDI
                    3'b110: alu_op = 3'd3; // ORI
                    3'b100: alu_op = 3'd4; // XORI
                    default: valid = 1'b0;
                endcase
            end
            7'h03: begin
                case (funct3)
                    3'b010: mem_read = 1'b1; // LW: ALU adds base + offset
                    default: valid = 1'b0;
                endcase
            end
            7'h23: begin
                case (funct3)
                    3'b010: mem_write = 1'b1; // SW: ALU adds base + offset
                    default: valid = 1'b0;
                endcase
            end
            7'h63: begin
                case (funct3)
                    3'b000: begin branch = 1'b1; alu_op = 3'd1; end // BEQ: rs1 - rs2
                    3'b001: begin branch = 1'b1; branch_ne = 1'b1; alu_op = 3'd1; end // BNE
                    default: valid = 1'b0;
                endcase
            end
            default: valid = 1'b0;
        endcase
    end
endmodule