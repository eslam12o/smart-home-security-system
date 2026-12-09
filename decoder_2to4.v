// 2-to-4 decoder: converts the room selector into a one-hot word.
// Exactly one output is high at any time, which is what guarantees two
// doors can never be selected simultaneously.
//   y0 = ~b1 & ~b0   y1 = ~b1 & b0   y2 = b1 & ~b0   y3 = b1 & b0
module decoder_2to4 (
    input  wire [1:0] b,
    output wire [3:0] y
);
    assign y = 4'b0001 << b;
endmodule
