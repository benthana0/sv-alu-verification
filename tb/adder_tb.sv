`timescale 1ns/1ps

module adder_tb;

    logic [7:0] a;
    logic [7:0] b;
    logic       cin;

    logic [7:0] sum;
    logic       cout;

    logic [8:0] expected;
    int pass_count;
    int fail_count;

    adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin

        pass_count = 0;
        fail_count = 0;

        //test case 1 -- expected sum 8 cout 0 -- addition
        a = 8'd5;
        b = 8'd3;
        cin = 1'b0;
        expected = 9'd8;

        #10;

        if ({cout, sum} === expected) begin
        pass_count++;
        $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
                 a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            $error("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

        //test case 2 -- expected sum 9 cout 0 -- carry in
        a = 8'd5;
        b = 8'd3;
        cin = 1'b1;
        expected = 9'd9;

        #10;

        if ({cout, sum} === expected) begin
        pass_count++;
        $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
                 a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            $error("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

        //test case 3 -- expected sum 0 cout 1 -- carry out
        a = 8'd255;
        b = 8'd1;
        cin = 1'b0;
        expected = 9'd256;

        #10;

        if ({cout, sum} === expected) begin
        pass_count++;
        $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
                 a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            $error("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

        //test case 4 -- expected sum 0 cout 0 -- clear carry
        a = 8'd0;
        b = 8'd0;
        cin = 1'b0;
        expected = 9'd0;

        #10;

        if ({cout, sum} === expected) begin
        pass_count++;
        $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
                 a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            $error("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

        //test case 5 -- expected sum 255 cout 1 -- max addition
        a = 8'd255;
        b = 8'd255;
        cin = 1'b1;
        expected = 9'd511;

        #10;

        if ({cout, sum} === expected) begin
        pass_count++;
        $display("PASS: A=%0d B=%0d Cin=%0d Result=%0d",
                 a, b, cin, {cout, sum});
        end
        else begin
            fail_count++;
            $error("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                a, b, cin, expected, {cout, sum});
        end

        $display("============================");
        $display("     VERIFICATION SUMMARY   ");
        $display("============================");
        $display("Total tests: %0d", pass_count + fail_count);
        $display("Passed:      %0d", pass_count);
        $display("Failed:      %0d", fail_count);
        $display("============================");

        if (fail_count > 0)
            $fatal(1, "Verification failed");
        else
            $display("ALL TESTS PASSED");

        $finish;
    end

endmodule