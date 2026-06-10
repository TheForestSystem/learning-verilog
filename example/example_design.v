// Timescale directive: sets the time unit and resolution for simulation.
// Format: `timescale <unit> / <resolution>
// Here: 1ns unit, 1ps resolution (so we can model delays down to 1 picosecond)
`timescale 1ns / 1ps

// Module declaration. This is the actual hardware being described.
// Think of the port list like function parameters -- these are the
// signals that connect this module to the outside world.
module example_design (
    input  clock,   // clock signal -- drives the flip flop
    input  reset,   // active-high synchronous reset
    input  mode,
    input  a,       // first input to the AND gate
    input  b,       // second input to the AND gate
    output reg q    // registered output -- "reg" because it holds state
                    // (i.e. it is driven by an always block, not a wire)
);

// Always block -- this is the hardware behaviour description.
// "posedge clock" means: trigger this block on every rising edge of clock.
// "posedge reset" means: also trigger on a rising edge of reset.
// Together they describe an asynchronous reset flip flop -- reset can
// fire at any time, not just on a clock edge.
always @(posedge clock or posedge reset) begin

    if (reset) begin
        // When reset is asserted, force q to 0 regardless of inputs.
        // This is the reset condition of the flip flop.
        q <= 1'b0;

    end else begin
        if (~mode) begin
            q <= a & b;
        end else begin
            q <= a | b;
        end
    end

end

endmodule