`timescale 1ns/1ps

module alu_tb;

    logic [7:0] a;
    logic [7:0] b;
    logic [2:0] opcode;
    logic [7:0] result;

    int pass_count;
    int fail_count;

    alu dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result)
    );

    task automatic check_alu(
        input logic [7:0] test_a,
        input logic [7:0] test_b,
        input logic [2:0] test_opcode,
        input logic [7:0] expected
    );

        a = test_a;
        b = test_b;
        opcode = test_opcode;

        #10;

        assert (result === expected)
            pass_count++;
        else
            begin
                fail_count++;
                $display("FAIL: A=%h B=%h OP=%b Expected=%h Actual=%h",
                a, b, opcode, expected, result);
            end

    endtask

    initial begin
        
        pass_count = 0;
        fail_count = 0;

        //add
        check_alu(8'h05, 8'h03, 3'b000, 8'h08);
        check_alu(8'hFF, 8'h01, 3'b000, 8'h00);
        //sub
        check_alu(8'h05, 8'h03, 3'b001, 8'h02);
        check_alu(8'h00, 8'h01, 3'b001, 8'hFF);
        //and
        check_alu(8'hAA, 8'h55, 3'b010, 8'h00);
        //or
        check_alu(8'hAA, 8'h55, 3'b011, 8'hFF);
        //xor
        check_alu(8'hAA, 8'hAA, 3'b100, 8'h00);
        //not
        check_alu(8'hAA, 8'h00, 3'b101, 8'h55);
        //sll
        check_alu(8'h81, 8'h00, 3'b110, 8'h02);
        //srl
        check_alu(8'h81, 8'h00, 3'b111, 8'h40);

        $display("================================");
        $display("       ALU TEST SUMMARY");
        $display("================================");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("Total:  %0d", pass_count + fail_count);
        $display("================================");

        if (fail_count != 0 || (pass_count + fail_count) != 10)
            $fatal(1, "ALU verification failed!");

        $display("All ALU tests passed!");

        $finish;

    end

endmodule