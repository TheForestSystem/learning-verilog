`timescale 1ns / 1ps
module example_tb ();

// Regs for signals driven by the testbench into the DUT.
// These must be reg because they are assigned inside procedural blocks.
reg clk;
reg reset;
reg mode;
reg in_a;
reg in_b;

// Wire for the output coming back from the DUT.
// We cannot drive a wire procedurally -- it just carries whatever
// the DUT puts on it.
wire out_q;

// Instantiate the DUT using named port connections.
// Each .port(signal) pair connects a DUT port to a testbench signal.
example_design dut (
    .clock (clk),
    .reset (reset),
    .mode  (mode),
    .a     (in_a),
    .b     (in_b),
    .q     (out_q)
);

// Clock generation.
// Starts at 0 and inverts every 1ns, giving a 2ns period (500MHz).
// The forever loop keeps it running for the entire simulation.
// This initial block never exits -- it runs until $finish is called
// from another initial block.
initial begin
    clk = 1'b0;
    forever #1 clk = ~clk;
end

// Reset generation.
// Holds reset high for 10ns then releases it.
// This runs concurrently with the clock and stimulus blocks, starting
// at time 0 alongside them.
initial begin
    reset = 1'b1;
    #10
    reset = 1'b0;
end

// Task definition: check
// A task is a reusable block of procedural code, similar to a void
// function in C. This one compares out_q against an expected value
// and prints PASS or FAIL.
//
// "input expected" declares a 1-bit argument passed in by the caller.
// Tasks can read signals from the surrounding module scope directly,
// which is how it accesses out_q, in_a, in_b, and $time without
// them being passed as arguments.
task check;
    input expected;
    begin
        if (out_q === expected) begin
            // === is case equality. Unlike ==, it correctly handles
            // x (unknown) and z (high impedance) values. Using ==
            // in simulation checks can silently pass when a signal
            // is x because x == 0 and x == 1 both evaluate to x,
            // which is treated as false -- but x === 0 is false and
            // x === 1 is also false, making bad states visible.
            $display("PASS | time=%3d | mode=%b in_a=%b in_b=%b | q=%b (expected %b)",
         $time, mode, in_a, in_b, out_q, expected);
        end else begin
            $display("FAIL | time=%3d | mode=%b in_a=%b in_b=%b | q=%b (expected %b)",
         $time, mode, in_a, in_b, out_q, expected);
        end
    end
endtask 

initial begin

    $dumpfile("test.vcd");
    $dumpvars(0, dut);

    // Initialize all inputs before reset releases.
    in_a = 1'b0;
    in_b = 1'b0;
    mode = 1'b0;    // mode=0 selects AND

    #20

    // AND mode tests (mode=0)
    // All four input combinations, q should match a & b.

    @(posedge clk) #1;
    check(1'b0);        // a=0 b=0 -> AND=0

    in_a = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b0);        // a=1 b=0 -> AND=0

    in_a = 1'b0;
    in_b = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b0);        // a=0 b=1 -> AND=0

    in_a = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b1);        // a=1 b=1 -> AND=1

    // Reset the DUT before switching modes.
    // Pulse reset high for 10ns then release, same as the initial reset.
    // This clears q back to 0 so OR mode starts from a known state.
    reset = 1'b1;
    #10
    reset = 1'b0;

    // Switch to OR mode and reset inputs.
    mode = 1'b1;        // mode=1 selects OR
    in_a = 1'b0;
    in_b = 1'b0;

    #20

    // OR mode tests (mode=1)
    // All four input combinations, q should match a | b.

    @(posedge clk) #1;
    check(1'b0);        // a=0 b=0 -> OR=0

    in_a = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b1);        // a=1 b=0 -> OR=1

    in_a = 1'b0;
    in_b = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b1);        // a=0 b=1 -> OR=1

    in_a = 1'b1;
    #20
    @(posedge clk) #1;
    check(1'b1);        // a=1 b=1 -> OR=1

    $finish;
end

endmodule