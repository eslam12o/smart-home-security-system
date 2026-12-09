# Smart Home Security System

A combinational Verilog access-control system for a four-room smart home.
Entry is authorized by a numeric keypad code or a keycard; the grant signal
is routed to exactly one room's door lock. There is no clock and no
software — every output is a pure function of the current inputs, so the
behavior is deterministic and exhaustively testable.

## Architecture

```mermaid
flowchart LR
    keypad["Keypad<br/>10 key lines"] --> enc["Priority encoder<br/>10-to-4 (BCD)"]
    card["Keycard reader<br/>4-bit ID"] --> mux
    enc -->|"4-bit code + valid"| mux["Quad 2×1 mux<br/>SEL: keypad / card"]
    mux -->|presented code| cmp["XNOR comparator<br/>+ AND gate"]
    stored["Stored access code"] --> cmp
    cmp -->|grant| demux["1-to-4 demux"]
    roomsel["Room selector<br/>2 bits"] --> demux
    roomsel --> dec["2-to-4 decoder"]
    demux --> doors["Door locks<br/>Room 0–3"]
    dec --> onehot["Room indicator<br/>(one-hot)"]
```

Signal flow: a key press is compressed to a 4-bit BCD word by the priority
encoder (or the card reader supplies its 4-bit ID); the multiplexer forwards
the selected credential to the comparator; four XNOR gates check it bit by
bit against the stored code; and the demultiplexer routes the resulting
grant onto the chosen room's lock line only.

## Blocks

| File | Block | Role |
| --- | --- | --- |
| `priority_encoder_10to4.v` | 10-to-4 priority encoder | Compresses keypad lines to BCD; highest pressed key wins; `valid` flags any press |
| `mux2to1_4bit.v` | Quad 2×1 multiplexer | Selects keypad code (`sel_card=0`) or card ID (`sel_card=1`) |
| `equality_comparator_4bit.v` | XNOR + AND comparator | `eq = (a3⊙b3)·(a2⊙b2)·(a1⊙b1)·(a0⊙b0)` |
| `decoder_2to4.v` | 2-to-4 decoder | Room selector → one-hot room indicator |
| `demux_1to4.v` | 1-to-4 demultiplexer | Routes `grant` to the selected door lock |
| `smart_home_security.v` | Top level | Wires the blocks together |
| `tb_smart_home_security.v` | Testbench | Self-checking verification |

## Interface

| Signal | Dir | Width | Description |
| --- | --- | --- | --- |
| `keypad` | in | 10 | One line per key, `keypad[9]` = key 9 |
| `card_id` | in | 4 | Keycard identifier |
| `sel_card` | in | 1 | Credential source: 0 = keypad, 1 = keycard |
| `stored_code` | in | 4 | House access code to match against |
| `room_sel` | in | 2 | Target room, 0–3 |
| `grant` | out | 1 | Credential accepted |
| `door_unlock` | out | 4 | One-hot door lock lines (all zero when denied) |
| `room_onehot` | out | 4 | Selected room as a one-hot word |

## Truth tables

Priority encoder (highest pressed key wins; `valid = |keypad|`):

| Pressed keys | Code | Valid |
| --- | --- | --- |
| none | 0000 | 0 |
| 0 | 0000 | 1 |
| 7 | 0111 | 1 |
| 7 and 3 | 0111 | 1 |
| 9 and 7 | 1001 | 1 |

Room routing (`door_unlock` is non-zero only when `grant = 1`):

| `room_sel` | `room_onehot` | Unlocked door |
| --- | --- | --- |
| 00 | 0001 | Room 0 |
| 01 | 0010 | Room 1 |
| 10 | 0100 | Room 2 |
| 11 | 1000 | Room 3 |

## Simulate

With [Icarus Verilog](https://steveicarus.github.io/iverilog/):

```bash
iverilog -o security_tb smart_home_security.v priority_encoder_10to4.v \
    mux2to1_4bit.v equality_comparator_4bit.v decoder_2to4.v \
    demux_1to4.v tb_smart_home_security.v
vvp security_tb
```

The testbench verifies correct/wrong keypad codes, encoder priority with
simultaneous presses, keycard acceptance through the mux, grant routing to
each of the four rooms, an exhaustive sweep of all 16 card IDs (only the
stored code passes), and the idle-keypad safety case below. It prints
`PASS` when every check succeeds.

## Design decisions

- **Idle-keypad guard.** An untouched keypad encodes as 0, so without a
  guard a stored code of 0 would unlock a door with nobody present. Grant
  therefore also requires the encoder's `valid` signal when the keypad is
  the selected source — pressing key 0 works, pressing nothing doesn't.
- **Demux instead of four AND gates.** Routing grant through a 1-to-4
  demultiplexer keeps one wire from the comparator to the doors and scales
  cleanly: eight rooms need only a 1-to-8 demux and one more selector bit,
  with the encoder, mux, and comparator untouched.
- **One-hot safety.** The decoder/demux pair makes it structurally
  impossible to select or unlock two rooms at once.
- **Future extension:** a sequential lockout/alarm after repeated wrong
  attempts would add a small counter and FSM in front of `grant`; the
  combinational core needs no changes.
