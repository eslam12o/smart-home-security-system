`timescale 1ns / 1ps
// Self-checking testbench for smart_home_security.
module tb_smart_home_security;
    reg  [9:0] keypad = 0;
    reg  [3:0] card_id = 0;
    reg        sel_card = 0;
    reg  [3:0] stored_code = 4'd7;
    reg  [1:0] room_sel = 0;
    wire       grant;
    wire [3:0] door_unlock, room_onehot;

    integer errors = 0;
    integer i;

    smart_home_security dut (
        .keypad(keypad), .card_id(card_id), .sel_card(sel_card),
        .stored_code(stored_code), .room_sel(room_sel),
        .grant(grant), .door_unlock(door_unlock), .room_onehot(room_onehot)
    );

    task check(input exp_grant, input [3:0] exp_door, input [255:0] label);
        begin
            #10;  // let combinational logic settle
            if (grant !== exp_grant || door_unlock !== exp_door ||
                room_onehot !== (4'b0001 << room_sel)) begin
                errors = errors + 1;
                $display("FAIL %0s: grant=%b (exp %b) door=%b (exp %b) onehot=%b",
                         label, grant, exp_grant, door_unlock, exp_door, room_onehot);
            end else begin
                $display("ok   %0s: grant=%b door=%b", label, grant, door_unlock);
            end
        end
    endtask

    initial begin
        // Keypad entry: correct key 7 unlocks only the selected room.
        sel_card = 0; room_sel = 2; keypad = 10'b0010000000; // key 7
        check(1, 4'b0100, "keypad 7 -> room 2 unlocked");

        // Wrong key: no grant, all doors stay locked.
        keypad = 10'b0001000000;                              // key 6
        check(0, 4'b0000, "keypad 6 -> denied");

        // Priority encoder: highest pressed key wins.
        keypad = (10'b1 << 7) | (10'b1 << 3);
        check(1, 4'b0100, "keys 7+3 -> 7 wins, granted");
        keypad = (10'b1 << 9) | (10'b1 << 7);
        check(0, 4'b0000, "keys 9+7 -> 9 wins, denied");

        // Keycard entry via the multiplexer.
        sel_card = 1; room_sel = 0; card_id = 4'd7;
        check(1, 4'b0001, "card 7 -> room 0 unlocked");
        card_id = 4'd8;
        check(0, 4'b0000, "card 8 -> denied");

        // Every room routes grant to exactly its own door.
        card_id = 4'd7;
        for (i = 0; i < 4; i = i + 1) begin
            room_sel = i[1:0];
            check(1, (4'b0001 << i), "grant routed to selected room only");
        end

        // Exhaustive card sweep: only the stored code is accepted.
        room_sel = 1;
        for (i = 0; i < 16; i = i + 1) begin
            card_id = i[3:0];
            check(i == 7, (i == 7) ? 4'b0010 : 4'b0000, "card sweep");
        end

        // Idle keypad must not match a stored code of 0; pressing 0 must.
        stored_code = 4'd0; sel_card = 0; room_sel = 3; keypad = 10'b0;
        check(0, 4'b0000, "idle keypad vs stored 0 -> denied");
        keypad = 10'b0000000001;                              // key 0
        check(1, 4'b1000, "key 0 pressed -> room 3 unlocked");

        if (errors == 0) $display("PASS: all security system checks passed");
        else             $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule
