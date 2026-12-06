`timescale 1ns/1ps

module top_tm1638_tb;

    logic clk = 0;
    logic reset = 1;
    logic [7:0] data = 8'hA5;

    wire STB, tm_clk, DIO;

    top_tm1638 dut (
        .clk    (clk),
        .reset  (reset),
        .data   (data),
        .STB    (STB),
        .TM_CLK (tm_clk),
        .DIO    (DIO)
    );

    always #10 clk = ~clk;

    task automatic check_byte(input logic [7:0] expected);
        logic [7:0] received;

        for (int i = 0; i < 8; i++) begin
            @(posedge tm_clk);

            if (STB !== 1'b0)
                $fatal(1, "STB must be 0 during transmission");

            received[i] = DIO;
        end

        if (received !== expected)
            $fatal(1, "Expected %h, got %h", expected, received);
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset = 0;

        @(negedge STB);
        check_byte(8'h44);
        @(posedge STB);

        for (int led = 0; led < 8; led++) begin
            @(negedge STB);
            check_byte(8'hC1 + 2 * led);
            check_byte({7'b0, data[led]});
            @(posedge STB);
        end

        @(negedge STB);
        check_byte(8'h8F);
        @(posedge STB);

        $display("PASS: all 8 LEDs received correctly");
        $finish;
    end

    initial begin
        #10ms;
        $fatal(1, "TIMEOUT");
    end

endmodule