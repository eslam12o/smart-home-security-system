// 10-line-to-4-line priority encoder (keypad 0-9 -> BCD).
// If several keys are pressed at once, the highest-numbered key wins,
// so the output code is never ambiguous. `valid` is high when any key
// is pressed, distinguishing "key 0" from "no key at all".
module priority_encoder_10to4 (
    input  wire [9:0] keypad,   // one line per key, keypad[9] = key 9
    output reg  [3:0] code,     // BCD code of the winning key
    output wire       valid     // at least one key pressed
);
    assign valid = |keypad;

    always @* begin
        casez (keypad)
            10'b1?????????: code = 4'd9;
            10'b01????????: code = 4'd8;
            10'b001???????: code = 4'd7;
            10'b0001??????: code = 4'd6;
            10'b00001?????: code = 4'd5;
            10'b000001????: code = 4'd4;
            10'b0000001???: code = 4'd3;
            10'b00000001??: code = 4'd2;
            10'b000000001?: code = 4'd1;
            default:        code = 4'd0;
        endcase
    end
endmodule
