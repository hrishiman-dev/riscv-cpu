module decoder(
    input [31:0] instr,
    output [6:0] opcode,
    output [4:0] rd, rs1, rs2,
    output [2:0] funct3,
    output [6:0] funct7,
    output reg[1:0] alu_op
);
    assign opcode = instr[6:0];
    assign rd = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign funct7 = instr[31:25];
    
    always @(*) begin
    case (funct3)
        3'b000: alu_op = (funct7 == 7'b0100000) ? 2'b01 : 2'b00;
        3'b111: alu_op = 2'b10; 
        3'b110: alu_op = 2'b11; 
        default: alu_op = 2'b00;
    endcase
    end
endmodule