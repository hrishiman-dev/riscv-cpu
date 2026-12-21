module alu_tb;
    reg[31:0] a,b;
    reg[1:0] op;
    wire [31:0] result;
    wire zero;

    alu inst1(.a(a),.b(b),.op(op),.result(result),.zero(zero));
    
    initial begin
        a=5;
        b=3;
        op=0;
        #10;
        $display("add 5+3 = %d", result);
        op=1;
        #10;
        $display("sub 5-2 = %d", result);
        //1010&0101=0000, also, zero flag
        a=10;
        b=5;
        op=2;
        #10;
        $display("and 10&5 = %d, zero flag: %d", result, zero);
        //or 1010|0101 = 1111;
        op=3;
        #10;
        $display("and 10|5 = %d, zero flag: %d", result, zero);
        $finish;
    end
endmodule