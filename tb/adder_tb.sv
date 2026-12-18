`timescale 1ns/1ps

module adder_tb;

    logic [7:0] a;
    logic [7:0] b;
    logic       cin;

    logic [7:0] sum;
    logic       cout;

    adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        //test case 1 -- expected sum 8 cout 0 -- addition
        a = 8'd5;
        b = 8'd3;
        cin = 1'b0;

        #10;

        $display("A = %0d | B = %0d | Cin = %0d, Sum = %0d | Cout = %0d", a, b, cin, sum, cout);

        //test case 2 -- expected sum 9 cout 0 -- carry in
        a = 8'd5;
        b = 8'd3;
        cin = 1'b1;

        #10;

        $display("A = %0d | B = %0d | Cin = %0d, Sum = %0d | Cout = %0d", a, b, cin, sum, cout);

        //test case 3 -- expected sum 0 cout 1 -- carry out
        a = 8'd255;
        b = 8'd1;
        cin = 1'b0;

        #10;

        $display("A = %0d | B = %0d | Cin = %0d, Sum = %0d | Cout = %0d", a, b, cin, sum, cout);

        //test case 4 -- expected sum 0 cout 0 -- clear carry
        a = 8'd0;
        b = 8'd0;
        cin = 1'b0;

        #10;

        $display("A = %0d | B = %0d | Cin = %0d, Sum = %0d | Cout = %0d", a, b, cin, sum, cout);

        //test case 5 -- expected sum 255 cout 1 -- max addition
        a = 8'd255;
        b = 8'd255;
        cin = 1'b1;

        #10;

        $display("A = %0d | B = %0d | Cin = %0d, Sum = %0d | Cout = %0d", a, b, cin, sum, cout);

        $finish;
    end

endmodule