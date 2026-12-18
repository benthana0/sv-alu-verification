`timescale 1ns/1ps

module adder_tb;

    logic [7:0] a;
    logic [7:0] b;
    logic       cin;

    logic [7:0] sum;
    logic       cout;

    int pass_count;
    int fail_count;

    adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    function automatic logic [8:0] reference_adder(
    input logic [7:0] ref_a,
    input logic [7:0] ref_b,
    input logic       ref_cin
    );

        return ref_a + ref_b + ref_cin;

    endfunction

    task automatic check_adder(
    input logic [7:0] test_a,
    input logic [7:0] test_b,
    input logic       test_cin
    );

        logic [8:0] expected;

        //assign parameters to the adder
        a   = test_a;
        b   = test_b;
        cin = test_cin;

        expected = reference_adder(test_a, test_b, test_cin);

        #10;

        //verify
        if ({cout, sum} === expected) begin
        pass_count++;
        // $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
        //          a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            if (fail_count <= 10)
            $display("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        for (int i = 0; i < 256; i++) begin

            for (int j = 0; j < 256; j++) begin
                
                for (int k = 0; k < 2; k++) begin
                    check_adder(i[7:0], j[7:0], k[0]);
                end

            end 

        end

        $display("============================");
        $display("     VERIFICATION SUMMARY   ");
        $display("============================");
        $display("Total tests: %0d", pass_count + fail_count);
        $display("Passed:      %0d", pass_count);
        $display("Failed:      %0d", fail_count);
        $display("============================");

        if (pass_count + fail_count != 131072)
        $fatal(1, "Incomplete verification");

        if (fail_count > 0)
            $fatal(1, "Verification failed");

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule