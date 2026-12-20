`timescale 1ns/1ps

module alu_tb #(
    parameter int WIDTH = 8
);

    localparam longint signed MAX_SIGNED =
        (64'sd1 << (WIDTH-1)) - 1;

    localparam longint signed MIN_SIGNED =
        -(64'sd1 << (WIDTH-1));

    localparam longint unsigned MAX_UNSIGNED =
        (64'd1 << WIDTH) - 1;

    class alu_transaction;

        rand bit [WIDTH-1:0] a;
        rand bit [WIDTH-1:0] b;
        rand bit [2:0] opcode;

    endclass

    alu_transaction tx;

    localparam int RANDOM_TESTS = 1000;

    logic [WIDTH-1:0] a;
    logic [WIDTH-1:0] b;
    logic [2:0] opcode;
    logic [WIDTH-1:0] result;

    logic zero;
    logic negative;
    logic carry;
    logic overflow;

    int pass_count;
    int fail_count;

    covergroup alu_coverage;

        cp_opcode: coverpoint opcode {
            bins add_op = {3'b000};
            bins sub_op = {3'b001};
            bins and_op = {3'b010};
            bins or_op  = {3'b011};
            bins xor_op = {3'b100};
            bins not_op = {3'b101};
            bins sll_op = {3'b110};
            bins srl_op = {3'b111};
        }

        cp_zero: coverpoint zero {
            bins zero_result    = {1};
            bins nonzero_result = {0};
        }

        cp_negative: coverpoint negative;

        cp_carry: coverpoint carry;

        cp_overflow: coverpoint overflow;

        opcode_x_zero: cross cp_opcode, cp_zero;

    endgroup

    alu_coverage cov = new();

    alu #(
        .WIDTH(WIDTH)
    ) dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    task automatic check_alu(
        input logic [WIDTH-1:0] test_a,
        input logic [WIDTH-1:0] test_b,
        input logic [2:0] test_opcode,
        input logic [WIDTH-1:0] expected_result,
        input logic [3:0] expected_flags
    );

        a = test_a;
        b = test_b;
        opcode = test_opcode;

        #10;

        cov.sample();

        check_result: assert (
            {result, zero, negative, carry, overflow}
            === {expected_result, expected_flags}
        )
            pass_count++;
        else begin
            fail_count++;

            $display("FAIL: A=%h B=%h OP=%b Expected=%h ZNCV=%b Actual=%h ZNCV=%b",
                     a, b, opcode, expected_result, expected_flags,
                     result, {zero, negative, carry, overflow});
        end

    endtask
    
    function automatic logic [WIDTH+3:0] reference_alu(
        input logic [WIDTH-1:0] ref_a,
        input logic [WIDTH-1:0] ref_b,
        input logic [2:0] ref_opcode
    );

        logic [WIDTH-1:0] ref_result;
        logic ref_zero;
        logic ref_negative;
        logic ref_carry;
        logic ref_overflow;

        longint signed signed_result;
        longint unsigned unsigned_result;

        ref_carry = 1'b0;
        ref_overflow = 1'b0;

        case (ref_opcode)

            //add
            3'b000: begin
                unsigned_result = $unsigned(ref_a) + $unsigned(ref_b);
                signed_result = $signed(ref_a) + $signed(ref_b);

                ref_result = unsigned_result[WIDTH-1:0];

                ref_carry = (unsigned_result > MAX_UNSIGNED);

                ref_overflow = (signed_result > MAX_SIGNED) ||
                               (signed_result < MIN_SIGNED);
            end

            //sub
            3'b001: begin
                unsigned_result = $unsigned(ref_a) - $unsigned(ref_b);
                signed_result = $signed(ref_a) - $signed(ref_b);

                ref_result = unsigned_result[WIDTH-1:0];

                ref_carry = (ref_a >= ref_b);

                ref_overflow = (signed_result > MAX_SIGNED) ||
                               (signed_result < MIN_SIGNED);
            end

            //and
            3'b010: ref_result = ref_a & ref_b;

            //or
            3'b011: ref_result = ref_a | ref_b;

            //xor
            3'b100: ref_result = ref_a ^ ref_b;

            //not
            3'b101: ref_result = ~ref_a;

            //sll
            3'b110: begin
                ref_result = {ref_a[WIDTH-2:0], 1'b0};
                ref_carry = ref_a[WIDTH-1];
            end

            //srl
            3'b111: begin
                ref_result = {1'b0, ref_a[WIDTH-1:1]};
                ref_carry = ref_a[0];
            end

            default: ref_result = '0;

        endcase

        ref_zero = (ref_result == '0);
        ref_negative = ref_result[WIDTH-1];

        return {ref_result, ref_zero, ref_negative,
                ref_carry, ref_overflow};

    endfunction

    task automatic check_transaction();

        logic [WIDTH+3:0] expected;

        expected = reference_alu(tx.a, tx.b, tx.opcode);

        check_alu(
            tx.a,
            tx.b,
            tx.opcode,
            expected[WIDTH+3:4],
            expected[3:0]
        );

    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        tx = new();

        // Current directed tests require WIDTH = 8
        if (WIDTH != 8)
            $fatal(1, "Directed tests require WIDTH = 8");

        //add
        check_alu(8'h05, 8'h03, 3'b000, 8'h08, 4'b0000);
        check_alu(8'hFF, 8'h01, 3'b000, 8'h00, 4'b1010);
        check_alu(8'h7F, 8'h01, 3'b000, 8'h80, 4'b0101);
        check_alu(8'h80, 8'h80, 3'b000, 8'h00, 4'b1011);

        //sub
        check_alu(8'h05, 8'h03, 3'b001, 8'h02, 4'b0010);
        check_alu(8'h05, 8'h05, 3'b001, 8'h00, 4'b1010);
        check_alu(8'h00, 8'h01, 3'b001, 8'hFF, 4'b0100);
        check_alu(8'h80, 8'h01, 3'b001, 8'h7F, 4'b0011);
        check_alu(8'h7F, 8'hFF, 3'b001, 8'h80, 4'b0101);

        //and
        check_alu(8'hAA, 8'h55, 3'b010, 8'h00, 4'b1000);

        //or
        check_alu(8'hAA, 8'h55, 3'b011, 8'hFF, 4'b0100);

        //xor
        check_alu(8'hAA, 8'hAA, 3'b100, 8'h00, 4'b1000);

        //not
        check_alu(8'hAA, 8'h00, 3'b101, 8'h55, 4'b0000);

        //sll
        check_alu(8'h81, 8'h00, 3'b110, 8'h02, 4'b0010);

        //srl
        check_alu(8'h81, 8'h00, 3'b111, 8'h40, 4'b0010);

        //random verification
        repeat (RANDOM_TESTS) begin

            if (!tx.randomize())
                $fatal(1, "Randomization failed!");

            check_transaction();

        end

        $display("Initial cross coverage: %0.2f%%",
                cov.opcode_x_zero.get_coverage());

        //targeted randomization
        //and
        if (!tx.randomize() with {
            opcode == 3'b010;
            (a & b) != 0;
        })
            $fatal(1, "AND randomization failed!");

        check_transaction();

        //or
        if (!tx.randomize() with {
            opcode == 3'b011;
            a == 0;
            b == 0;
        })
            $fatal(1, "OR randomization failed!");

        check_transaction();

        //xor
        if (!tx.randomize() with {
            opcode == 3'b100;
            a != b;
        })
            $fatal(1, "XOR randomization failed!");

        check_transaction();

        //not
        if (!tx.randomize() with {
            opcode == 3'b101;
            a == '1;
        })
            $fatal(1, "NOT randomization failed!");

        check_transaction();

        //sll
        if (!tx.randomize() with {
            opcode == 3'b110;
            a == {1'b1, {(WIDTH-1){1'b0}}};
        })
            $fatal(1, "SLL randomization failed!");

        check_transaction();

        //srl
        if (!tx.randomize() with {
            opcode == 3'b111;
            a == 1;
        })
            $fatal(1, "SRL randomization failed!");

        check_transaction();

        $display("================================");
        $display("       ALU TEST SUMMARY");
        $display("================================");
        $display("ALU Width: %0d", WIDTH);
        $display("Passed:    %0d", pass_count);
        $display("Failed:    %0d", fail_count);
        $display("Total:     %0d", pass_count + fail_count);
        $display("================================");

        $display("================================");
        $display("       FUNCTIONAL COVERAGE");
        $display("================================");
        $display("Opcode:      %0.2f%%", cov.cp_opcode.get_coverage());
        $display("Zero:        %0.2f%%", cov.cp_zero.get_coverage());
        $display("Negative:    %0.2f%%", cov.cp_negative.get_coverage());
        $display("Carry:       %0.2f%%", cov.cp_carry.get_coverage());
        $display("Overflow:    %0.2f%%", cov.cp_overflow.get_coverage());
        $display("Opcode x Z:  %0.2f%%", cov.opcode_x_zero.get_coverage());
        $display("Overall:     %0.2f%%", cov.get_coverage());
        $display("================================");

        if (fail_count != 0 || (pass_count + fail_count) != (21 + RANDOM_TESTS))
            $fatal(1, "ALU verification failed!");

        $display("All ALU tests passed!");

        $finish;

    end

endmodule