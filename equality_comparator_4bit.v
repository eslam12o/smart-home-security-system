// 4-bit equality comparator built from XNOR gates and an AND gate:
// each XNOR outputs 1 exactly when its two bits match, so `eq` is high
// only when all four bit pairs match simultaneously.
//   eq = (a3 ~^ b3) & (a2 ~^ b2) & (a1 ~^ b1) & (a0 ~^ b0)
module equality_comparator_4bit (
    input  wire [3:0] a,    // presented code
    input  wire [3:0] b,    // stored code
    output wire       eq
);
    wire [3:0] bit_match = ~(a ^ b);   // bitwise XNOR
    assign eq = &bit_match;            // 4-input AND
endmodule
