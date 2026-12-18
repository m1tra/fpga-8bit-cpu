`timescale 1ns/1ps

module seven_segment_tb;
    logic [7:0] value;
    wire [7:0] hundreds, tens, ones;

    seven_segment dut (
        .value    (value),
        .hundreds (hundreds),
        .tens     (tens),
        .ones     (ones)
    );

    function automatic integer decode(input logic [7:0] mask);
        case (mask)
            8'h3F: decode = 0;
            8'h06: decode = 1;
            8'h5B: decode = 2;
            8'h4F: decode = 3;
            8'h66: decode = 4;
            8'h6D: decode = 5;
            8'h7D: decode = 6;
            8'h07: decode = 7;
            8'h7F: decode = 8;
            8'h6F: decode = 9;
            8'h00: decode = -1;
            default: decode = -2;
        endcase
    endfunction

    initial begin
        for (int i = 0; i < 256; i++) begin
            value = i;
            #1;
            if (decode(hundreds) != (i < 100 ? -1 : i / 100) ||
                decode(tens) != (i < 10 ? -1 : (i / 10) % 10) ||
                decode(ones) != i % 10)
                $fatal(1, "Value %0d: invalid masks %h %h %h", i, hundreds, tens, ones);
        end
        $display("PASS: all 256 decimal values and leading blanks");
        $finish;
    end
endmodule
