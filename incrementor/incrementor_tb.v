`timescale 1ns / 1ps
module incrementor_tb ();

// Regs for signals driven by the testbench into the DUT.
// These must be reg because they are assigned inside procedural blocks.
reg clk;
reg reset;
reg enable;
reg load;
reg [7:0] int_in;

// Wire for the output coming back from the DUT.
// We cannot drive a wire procedurally -- it just carries whatever
// the DUT puts on it.
wire [7:0] int_out;

incrementor dut (
    .clock   (clk),
    .reset   (reset),
    .enable  (enable),
    .load    (load),
    .int_in  (int_in),
    .int_out (int_out)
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

task t_check;
    input [7:0] expected;
    begin
        if (int_out === expected) begin
            $display("PASS | time=%3d | enable=%b | count=%3d (expected %3d)",
            $time, enable, int_out, expected);
        end else begin
            $display("FAIL | time=%3d | enable=%b | count=%3d (expected %3d)",
            $time, enable, int_out, expected);
        end
    end
endtask

task t_count;
    input [7:0] to_count;
    reg [7:0] prev;
    begin
        prev = int_out;

        enable = 1'b1;
        repeat(to_count) @(posedge clk) #1;
        enable = 1'b0;
        t_check(to_count + prev);
    end
endtask

task t_load;
    input [7:0] to_load;
    begin
        int_in = to_load;

        load = 1'b1;
        @(posedge clk) #1;
        load = 1'b0;

        t_check(to_load);
    end
endtask

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, dut);

    // init input before reset
    enable = 1'b0;
    load   = 1'b0;
    int_in = 8'd0;

    #20    // Wait for reset

    // verify count starts at 0 after reset
    @(posedge clk) #1;
    t_check(0);
    #1

    // load starting value
    t_load(50);

    // now count 10 from 50
    t_count(10);

    // give some padding
    #2
    $finish;
end

endmodule