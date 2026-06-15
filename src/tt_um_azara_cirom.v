// TinyTapeout analog-tile top for the Azara CiROM read demonstrator.
// Wraps cirom_tt_ctrl (digital) + cirom_tt_afe (the analog array+SAs+VREF),
// in the analog template's port convention (VGND/VDPWR/ua). Full-parallel
// single-strobe read (signoff architecture, no mux); the captured hits stream
// out as bytes on uo_out. ua[0]=VREF override/probe, ua[1:2]=BLP/BLN probes.
`default_nettype none

module tt_um_azara_cirom (
    input  wire       VGND,
    input  wire       VDPWR,
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    inout  wire [7:0] ua,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    localparam N_COLS = 16;

    wire [5:0] row_addr = ui_in[5:0];
    wire       start    = ui_in[6];
    wire       cfg_mode = ui_in[7];
    wire       cfg_in   = uio_in[0];

    wire [63:0]        wl;
    wire               pre_n, strobe;
    wire [N_COLS-1:0]  pos_hit, neg_hit;
    wire [7:0]         result;
    wire [1:0]         result_byte;
    wire               result_valid, busy, done;

    cirom_tt_ctrl #(.N_ROWS(64), .N_COLS(N_COLS)) u_ctrl (
        .clk(clk), .rst_n(rst_n),
        .row_addr(row_addr), .start(start),
        .cfg_mode(cfg_mode), .cfg_in(cfg_in),
        .wl(wl), .pre_n(pre_n), .strobe(strobe),
        .pos_hit(pos_hit), .neg_hit(neg_hit),
        .result(result), .result_byte(result_byte),
        .result_valid(result_valid), .busy(busy), .done(done)
    );

    cirom_tt_afe #(.N_ROWS(64), .N_COLS(N_COLS)) u_afe (
        .wl(wl), .pre_n(pre_n), .strobe(strobe),
        .pos_hit(pos_hit), .neg_hit(neg_hit),
        .VREF(ua[0]), .BLP_PROBE(ua[1]), .BLN_PROBE(ua[2]),
        .VDPWR(VDPWR), .VGND(VGND)
    );

    assign uo_out  = result;
    assign uio_out = {2'b00, done, busy, result_valid, result_byte, 1'b0};
    assign uio_oe  = 8'b0011_1110;

    wire _unused = &{ena, uio_in[7:1], ua[7:3], 1'b0};
endmodule

`default_nettype wire
