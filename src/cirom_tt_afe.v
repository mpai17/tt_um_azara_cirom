// Analog front-end blackbox for the Azara CiROM TT tile (signoff-mirror, no
// mux): a slice of the mask-programmed array + 2*N_COLS single-ended StrongARM
// sense amps vs a shared VREF, latched by the shared STROBE. pos_hit[c]/
// neg_hit[c] = BLP_c/BLN_c discharged. VREF is exposed on a ua analog pin
// (override/probe) along with BLP/BLN probes. Implemented by the hardened
// analog macros (array + 2 sa_se_band16 + VREF divider/decap) at tile flow.
`default_nettype none

module cirom_tt_afe #(
    parameter N_ROWS = 64,
    parameter N_COLS = 16
)(
    input  wire [N_ROWS-1:0] wl,
    input  wire              pre_n,
    input  wire              strobe,
    output wire [N_COLS-1:0] pos_hit,
    output wire [N_COLS-1:0] neg_hit,
    inout  wire              VREF,
    inout  wire              BLP_PROBE,
    inout  wire              BLN_PROBE,
    inout  wire              VDPWR,
    inout  wire              VGND
);
endmodule

`default_nettype wire
