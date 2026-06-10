module incrementor (
    input            clock,
    input            reset,
    input            enable,
    input            load,
    input  [7:0]     int_in,
    output reg [7:0] int_out
);

always @(posedge clock or posedge reset) begin
    if (reset) begin
        int_out <= 0;
    end else begin
        if (load) begin
            int_out <= int_in;
        end else if (enable) begin
            int_out <= int_out + 1;
        end
    end
end

endmodule