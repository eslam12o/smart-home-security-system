// 1-to-4 demultiplexer: routes the single `grant` signal onto exactly
// one door-lock line, chosen by the room selector. All other lines stay 0.
module demux_1to4 (
    input  wire       din,    // grant signal
    input  wire [1:0] sel,    // room selector
    output reg  [3:0] y       // door lock lines
);
    always @* begin
        y = 4'b0000;
        y[sel] = din;
    end
endmodule
