`timescale 1ns / 1ps
module counter_tb ();

// Regs for signals driven by the testbench into the DUT.
// These must be reg because they are assigned inside procedural blocks.
reg clk;
reg reset;
reg enable;

// Wire for the output coming back from the DUT.
// We cannot drive a wire procedurally -- it just carries whatever
// the DUT puts on it.
wire [7:0] out_counter;

counter dut (
    .clock (clk),
    .reset (reset),
    .enable(enable),
    .count (out_counter)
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

task check;
    input [7:0] expected;
    begin
        if (out_counter === expected) begin
            $display("PASS | time=%3d | enable=%b | count=%3d (expected %3d)",
            $time, enable, out_counter, expected);
        end else begin
            $display("FAIL | time=%3d | enable=%b | count=%3d (expected %3d)",
            $time, enable, out_counter, expected);
        end
    end
endtask

task t_count;
    input [7:0] to_count;
    begin
        enable = 1'b1;
        repeat(to_count) @(posedge clk) #1;
        enable = 1'b0;
    end
endtask

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, dut);

    // init input before reset
    enable = 1'b0;

    #20    // Wait for reset

    // verify count starts at 0 after reset
    @(posedge clk) #1;
    check(0);

    // single step -- enable for one cycle
    t_count(1);
    check(1);

    // another single step
    t_count(1);
    check(2);

    // hold enable high for several cycles and watch it run
    t_count(3)
    check(5);   // was at 2, ran 3 more cycles

    reset = 1'b1;
    #5
    reset = 1'b0;
    #5

    // run up to 255 from current count of 5
    t_count(255);
    check(255);

    // one more step -- should roll over to 0
    t_count(1);
    check(0);

    // give some padding
    #2
    $finish;
end

endmodule