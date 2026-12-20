module alu #(
    parameter int WIDTH = 8
)(
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [2:0] opcode,
    output logic [WIDTH-1:0] result,
    output logic zero,
    output logic negative,
    output logic carry,
    output logic overflow
);

    typedef enum logic [2:0] {
        ADD = 3'b000,
        SUB = 3'b001,
        AND = 3'b010,
        OR  = 3'b011,
        XOR = 3'b100,
        NOT = 3'b101,
        SLL = 3'b110,
        SRL = 3'b111
    } opcode_t;

    always_comb begin : opcodes

        carry = 1'b0;
        overflow = 1'b0;

        case (opcode)
            ADD: begin
                {carry, result} = {1'b0, a} + {1'b0, b};
                overflow = ~(a[WIDTH-1] ^ b[WIDTH-1]) & (a[WIDTH-1] ^ result[WIDTH-1]);
            end
            SUB: begin
                {carry, result} = {1'b0, a} + {1'b0, ~b} + 1'b1;
                overflow = (a[WIDTH-1] ^ b[WIDTH-1]) & (a[WIDTH-1] ^ result[WIDTH-1]);
            end
            AND: result = a & b;
            OR: result = a | b;
            XOR: result = a ^ b;
            NOT: result = ~a;
            SLL: begin
                result = a << 1;
                carry = a[WIDTH-1];
            end
            SRL: begin
                result = a >> 1;
                carry = a[0];
            end
            default: result = '0;
        endcase

        zero = ~|result;
        negative = result[WIDTH-1];
        


    end
    
endmodule
