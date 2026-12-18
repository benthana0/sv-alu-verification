`timescale 1ns/1ps

module adder_tb;

    logic [7:0] a;
    logic [7:0] b;
    logic       cin;

    logic [7:0] sum;
    logic       cout;

    int pass_count;
    int fail_count;
    int property_fail_count;
    localparam bit RANDOM_MODE = 1;
    localparam int RANDOM_TESTS = 10000;
    localparam int DIRECTED_TESTS = 2;
    localparam int TOTAL_TESTS = RANDOM_MODE ? RANDOM_TESTS + DIRECTED_TESTS : 131072;

    int cov_carry;
    int cov_no_carry;
    int cov_cin_high;
    int cov_cin_low;
    int cov_zero_result;
    int cov_max_result;
    int cov_zero_inputs;
    int cov_max_inputs;

    int covered_bins;
    real coverage_percentage;
    localparam int TOTAL_BINS = 8;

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

    task automatic sample_coverage();

        if (cout == 1'b1)
            cov_carry++;

        if (cout == 1'b0)
            cov_no_carry++;

        if (cin == 1'b1)
            cov_cin_high++;

        if (cin == 1'b0)
            cov_cin_low++;

        if ({cout, sum} === 9'd0)
            cov_zero_result++;
        
        if ({cout, sum} === 9'd511)
            cov_max_result++;
        
        if (a == 8'd0 && b == 8'd0)
            cov_zero_inputs++;

        if (a == 8'd255 && b == 8'd255)
            cov_max_inputs++;

    endtask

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

        sample_coverage();

        // Check arithmetic result
        check_result: assert ({cout, sum} === expected) begin
            pass_count++;
        end
        else begin
            fail_count++;
            if (fail_count <= 10)
                $display("FAIL: A=%0d B=%0d Cin=%0d Expected=%0d Actual=%0d",
                        a, b, cin, expected, {cout, sum});
        end

        // Check for unknown outputs
        check_known_outputs: assert (!$isunknown({cout, sum}))
        else begin
            property_fail_count++;
            if (property_fail_count <= 10)
                $error("Unknown output detected");
        end

        // Check addition identity property
        if (b == 0 && cin == 0) begin
            check_add_zero: assert ({cout, sum} === {1'b0, a})
            else begin
                property_fail_count++;
                if (property_fail_count <= 10)
                    $error("Addition identity failed: A=%0d Result=%0d",
                        a, {cout, sum});
            end
        end

        // Check least significant bit
        check_lsb: assert (sum[0] === (a[0] ^ b[0] ^ cin))
        else begin
            property_fail_count++;
            if (property_fail_count <= 10)
                $error("LSB mismatch: A=%0d B=%0d Cin=%0d", a, b, cin);
        end

    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;
        property_fail_count = 0;

        cov_carry       = 0;
        cov_no_carry    = 0;
        cov_cin_high    = 0;
        cov_cin_low     = 0;
        cov_zero_result = 0;
        cov_max_result  = 0;
        cov_zero_inputs = 0;
        cov_max_inputs  = 0;

        if (RANDOM_MODE) begin

            $display("Starting randomized verification...");

            repeat (RANDOM_TESTS) begin
                check_adder(
                    $urandom_range(255, 0),
                    $urandom_range(255, 0),
                    $urandom_range(1, 0)
                );
            end

            check_adder(0, 0, 0);
            check_adder(255, 255, 1);

        end
        else begin

            $display("Starting exhaustive verification...");

            for (int i = 0; i < 256; i++) begin

                for (int j = 0; j < 256; j++) begin
                    
                    for (int k = 0; k < 2; k++) begin
                        check_adder(i[7:0], j[7:0], k[0]);
                    end

                end 

            end

        end

        covered_bins = 0;

        if (cov_carry > 0)       covered_bins++;
        if (cov_no_carry > 0)    covered_bins++;
        if (cov_cin_high > 0)    covered_bins++;
        if (cov_cin_low > 0)     covered_bins++;
        if (cov_zero_result > 0) covered_bins++;
        if (cov_max_result > 0)  covered_bins++;
        if (cov_zero_inputs > 0) covered_bins++;
        if (cov_max_inputs > 0)  covered_bins++;

        coverage_percentage = 100.0 * covered_bins / TOTAL_BINS;

        $display("================================");
        $display("      VERIFICATION SUMMARY      ");
        $display("================================");
        $display("Total tests:       %0d", pass_count + fail_count);
        $display("Passed:            %0d", pass_count);
        $display("Failed:            %0d", fail_count);
        $display("Property failures: %0d", property_fail_count);
        $display("================================");

        $display("================================");
        $display("      FUNCTIONAL COVERAGE       ");
        $display("================================");
        $display("Carry generated:    %0d", cov_carry);
        $display("No carry:           %0d", cov_no_carry);
        $display("Cin high:           %0d", cov_cin_high);
        $display("Cin low:            %0d", cov_cin_low);
        $display("Zero result:        %0d", cov_zero_result);
        $display("Maximum result:     %0d", cov_max_result);
        $display("Both inputs zero:   %0d", cov_zero_inputs);
        $display("Both inputs max:    %0d", cov_max_inputs);
        $display("================================");
        $display("Bins covered: %0d/%0d", covered_bins, TOTAL_BINS);
        $display("Coverage: %.2f%%", coverage_percentage);
        $display("================================");

        if (pass_count + fail_count != TOTAL_TESTS)
        $fatal(1, "Incomplete verification");

        if (fail_count > 0 || property_fail_count > 0)
            $fatal(1, "Verification failed");

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule