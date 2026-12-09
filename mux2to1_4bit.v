// Quad 2-to-1 multiplexer: selects one of two 4-bit credential words.
// sel = 0 -> keypad code, sel = 1 -> keycard ID.
module mux2to1_4bit (
    input  wire [3:0] d0,
    input  wire [3:0] d1,
    input  wire       sel,
    output wire [3:0] y
);
    assign y = sel ? d1 : d0;
endmodule
