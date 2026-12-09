// Smart home access-control system (purely combinational, no clock).
//
// A credential arrives one of two ways: a key press on the 0-9 keypad
// (compressed to BCD by a priority encoder) or a 4-bit keycard ID. A
// multiplexer picks the active source, an XNOR comparator checks it
// against the stored access code, and a demultiplexer routes the grant
// signal to exactly one of four room door locks. A decoder exposes the
// selected room as a one-hot word for indicators/verification.
//
// Safety detail: when the keypad is the selected source, grant also
// requires an actual key press (`valid`), so an idle keypad reading
// code 0 can never match a stored code of 0 and open a door by itself.
module smart_home_security (
    input  wire [9:0] keypad,       // one line per key 0-9
    input  wire [3:0] card_id,      // 4-bit keycard identifier
    input  wire       sel_card,     // 0 = keypad, 1 = keycard
    input  wire [3:0] stored_code,  // house access code
    input  wire [1:0] room_sel,     // target room 0-3
    output wire       grant,        // credential accepted
    output wire [3:0] door_unlock,  // one-hot door lock lines
    output wire [3:0] room_onehot   // selected room, one-hot
);
    wire [3:0] keypad_code;
    wire       key_valid;
    priority_encoder_10to4 u_encoder (
        .keypad (keypad),
        .code   (keypad_code),
        .valid  (key_valid)
    );

    wire [3:0] presented;
    mux2to1_4bit u_mux (
        .d0  (keypad_code),
        .d1  (card_id),
        .sel (sel_card),
        .y   (presented)
    );

    wire code_match;
    equality_comparator_4bit u_compare (
        .a  (presented),
        .b  (stored_code),
        .eq (code_match)
    );

    assign grant = code_match && (sel_card || key_valid);

    decoder_2to4 u_decoder (
        .b (room_sel),
        .y (room_onehot)
    );

    demux_1to4 u_demux (
        .din (grant),
        .sel (room_sel),
        .y   (door_unlock)
    );
endmodule
