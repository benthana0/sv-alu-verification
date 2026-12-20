`timescale 1ns/1ps

module alu_tb #(
    parameter int WIDTH = 16
);

    localparam longint signed MAX_SIGNED =
        (64'sd1 << (WIDTH-1)) - 1;

    localparam longint signed MIN_SIGNED =
        -(64'sd1 << (WIDTH-1));

    localparam longint unsigned MAX_UNSIGNED =
        (64'd1 << WIDTH) - 1;

    localparam logic [WIDTH-1:0] ALL_ONES = '1;
    localparam logic [WIDTH-1:0] ONE = 1;
    localparam logic [WIDTH-1:0] TWO = 2;
    localparam logic [WIDTH-1:0] THREE = 3;
    localparam logic [WIDTH-1:0] FIVE = 5;

    localparam logic [WIDTH-1:0] SIGNED_MAX =
        {1'b0, {(WIDTH-1){1'b1}}};

    localparam logic [WIDTH-1:0] SIGNED_MIN =
        {1'b1, {(WIDTH-1){1'b0}}};

    localparam logic [WIDTH-1:0] PATTERN_A =
        {(WIDTH/2){2'b10}};

    localparam logic [WIDTH-1:0] PATTERN_B =
        {(WIDTH/2){2'b01}};

    localparam logic [WIDTH-1:0] SHIFT_TEST =
        {1'b1, {(WIDTH-2){1'b0}}, 1'b1};

    localparam int DIRECTED_TESTS = 15;
    localparam int RANDOM_TESTS = 1000;
    localparam int TARGETED_TESTS = 6;

    localparam int TOTAL_TESTS =
        DIRECTED_TESTS + RANDOM_TESTS + TARGETED_TESTS;

    class alu_transaction;

        rand bit [WIDTH-1:0] a;
        rand bit [WIDTH-1:0] b;
        rand bit [2:0] opcode;

    endclass

    alu_transaction tx;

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

        opcode_x_negative: cross cp_opcode, cp_negative {
            ignore_bins srl_negative =
                binsof(cp_opcode) intersect {3'b111} &&
                binsof(cp_negative) intersect {1'b1};
        }

        opcode_x_carry: cross cp_opcode, cp_carry {
            ignore_bins logical_carry =
                binsof(cp_opcode) intersect {[3'b010:3'b101]} &&
                binsof(cp_carry) intersect {1'b1};
        }

        opcode_x_overflow: cross cp_opcode, cp_overflow {
            ignore_bins non_arithmetic_overflow =
                binsof(cp_opcode) intersect {[3'b010:3'b111]} &&
                binsof(cp_overflow) intersect {1'b1};
        }

        carry_x_overflow: cross cp_carry, cp_overflow;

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

        if (WIDTH < 4 || WIDTH > 32 || WIDTH % 2 != 0)
            $fatal(1, "Testbench requires an even WIDTH from 4 to 32");

        //add
        check_alu(TWO, THREE, 3'b000, FIVE, 4'b0000);
        check_alu(ALL_ONES, ONE, 3'b000, '0, 4'b1010);
        check_alu(SIGNED_MAX, ONE, 3'b000, SIGNED_MIN, 4'b0101);
        check_alu(SIGNED_MIN, SIGNED_MIN, 3'b000, '0, 4'b1011);

        //sub
        check_alu(FIVE, THREE, 3'b001, TWO, 4'b0010);
        check_alu(FIVE, FIVE, 3'b001, '0, 4'b1010);
        check_alu('0, ONE, 3'b001, ALL_ONES, 4'b0100);
        check_alu(SIGNED_MIN, ONE, 3'b001, SIGNED_MAX, 4'b0011);
        check_alu(SIGNED_MAX, ALL_ONES, 3'b001, SIGNED_MIN, 4'b0101);

        //and
        check_alu(PATTERN_A, PATTERN_B, 3'b010, '0, 4'b1000);

        //or
        check_alu(PATTERN_A, PATTERN_B, 3'b011, ALL_ONES, 4'b0100);

        //xor
        check_alu(PATTERN_A, PATTERN_A, 3'b100, '0, 4'b1000);

        //not
        check_alu(PATTERN_A, '0, 3'b101, PATTERN_B, 4'b0000);

        //sll
        check_alu(SHIFT_TEST, '0, 3'b110, TWO, 4'b0010);

        //srl
        check_alu(SHIFT_TEST, '0, 3'b111, SIGNED_MIN >> 1, 4'b0010);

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

        $display("========================================");
        $display("          FUNCTIONAL COVERAGE");
        $display("========================================");

        $display("Opcode:             %0.2f%%",
                cov.cp_opcode.get_coverage());

        $display("Zero:               %0.2f%%",
                cov.cp_zero.get_coverage());

        $display("Negative:           %0.2f%%",
                cov.cp_negative.get_coverage());

        $display("Carry:              %0.2f%%",
                cov.cp_carry.get_coverage());

        $display("Overflow:           %0.2f%%",
                cov.cp_overflow.get_coverage());

        $display("----------------------------------------");

        $display("Opcode x Zero:      %0.2f%%",
                cov.opcode_x_zero.get_coverage());

        $display("Opcode x Negative:  %0.2f%%",
                cov.opcode_x_negative.get_coverage());

        $display("Opcode x Carry:     %0.2f%%",
                cov.opcode_x_carry.get_coverage());

        $display("Opcode x Overflow:  %0.2f%%",
                cov.opcode_x_overflow.get_coverage());

        $display("Carry x Overflow:   %0.2f%%",
                cov.carry_x_overflow.get_coverage());

        $display("========================================");

        $display("Overall Coverage:   %0.2f%%",
                cov.get_coverage());

        $display("========================================");

        if (fail_count != 0 || (pass_count + fail_count) != TOTAL_TESTS)
            $fatal(1, "ALU verification failed!");

        $display("All ALU tests passed!");

        $finish;

    end

endmodule