// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent oracle only. There are deliberately no assumptions on
// the answers, readiness or timing of either embedded engine.
module om_digest #(parameter TAGGED=1'b0)(
    input wire clk, input wire reset, input wire accept, input wire [7:0] data,
    input wire last, output wire ready, output wire done, output wire [255:0] digest);
    assign ready=$anyseq;
    assign done=$anyseq;
    assign digest=$anyseq;
endmodule

module om_stream(
    input wire clk, input wire reset, input wire valid, input wire [7:0] data,
    input wire last, output wire ready, output wire done,
    output wire accepted, output wire [7:0] result);
    assign ready=$anyseq;
    assign done=$anyseq;
    assign accepted=$anyseq;
    assign result=$anyseq;
endmodule
