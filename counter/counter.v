// Timescale directive: sets the time unit and resolution for simulation.
// Format: `timescale <unit> / <resolution>
// Here: 1ns unit, 1ps resolution (so we can model delays down to 1 picosecond)
`timescale 1ns / 1ps

module counter (
    input  clock,   // clock signal -- drives the flip flop
    input  reset,   // active-high synchronous reset
    input  enable,
    output reg [7:0] count    // registered output -- "count" because it holds state
);

// Always block -- this is the hardware behaviour description.
// "posedge clock" means: trigger this block on every rising edge of clock.
// "posedge reset" means: also trigger on a rising edge of reset.
// Together they describe an asynchronous reset flip flop -- reset can
// fire at any time, not just on a clock edge.
always @(posedge clock or posedge reset) begin

    if (reset) begin
        // When reset is asserted, force count to 0 regardless of inputs.
        // This is the reset condition of the flip flop.
        count <= 0;

    end else begin
        if (enable) begin
            count <= count + 1;
        end
    end

end

endmodule