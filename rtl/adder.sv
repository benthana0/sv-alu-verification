module adder (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic cin,

    output logic [7:0] sum,
    output logic cout
);

    logic [8:0] temp;

    always_comb begin : add
        
        temp = a + b + cin;
        cout = temp[8];
        sum = temp[7:0];

    end
    
endmodule