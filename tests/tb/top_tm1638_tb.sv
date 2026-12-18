`timescale 1ns/1ps

module top_tm1638_tb;

    logic clk = 0;
    logic reset = 1;
    logic key_bit = 1'bz;

    wire STB, tm_clk, DIO;
    assign DIO = key_bit;

    top dut (
        .clk    (clk),
        .reset  (reset),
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

    task automatic check_frame(input logic [7:0] leds, input logic [23:0] digits);
        @(negedge STB);
        check_byte(8'h40);
        @(posedge STB);

        @(negedge STB);
        check_byte(8'hC0);
        for (int i = 0; i < 8; i++) begin
            case (i)
                5: check_byte(digits[23:16]);
                6: check_byte(digits[15:8]);
                7: check_byte(digits[7:0]);
                default: check_byte(8'h00);
            endcase
            check_byte({7'b0, leds[i]});
        end
        @(posedge STB);

        @(negedge STB);
        check_byte(8'h8F);
        @(posedge STB);

        $display("PASS: LEDs=%h masks=%h", leds, digits);
    endtask

    task automatic send_keys(input logic [7:0] keys);
        logic [7:0] reply;
        @(negedge STB);
        check_byte(8'h42);
        for (int i = 0; i < 4; i++) begin
            reply = {3'b0, keys[i+4], 3'b0, keys[i]};
            for (int bit_idx = 0; bit_idx < 8; bit_idx++) begin
                @(negedge tm_clk);
                if (STB !== 0 || DIO !== 1'bz)
                    $fatal(1, "Expected active STB and released DIO during key read");
                key_bit = reply[bit_idx];
                @(posedge tm_clk);
                #1;
                key_bit = 1'bz;
            end
        end
        @(posedge STB);
    endtask

    task automatic press(input logic [7:0] keys, input logic [23:0] digits);
        send_keys(keys);
        send_keys(keys);
        check_frame(keys, digits);
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset = 0;

        check_frame(0, 24'h00_00_3F);
        press(42,  24'h00_66_5B);
        press(105, 24'h06_3F_6D);
        press(255, 24'h5B_6D_6D);
        press(9,   24'h00_00_6F);
        press(0,   24'h00_00_3F);

        force dut.seg_data = 8'd100;
        send_keys(0);
        fork
            check_frame(0, 24'h06_3F_3F);
            begin
                @(negedge STB);
                @(negedge STB);
                repeat (96) @(posedge tm_clk);
                force dut.seg_data = 8'd8;
            end
        join
        send_keys(0);
        check_frame(0, 24'h00_00_7F);
        release dut.seg_data;
        $finish;
    end

    initial begin
        #30ms;
        $fatal(1, "TIMEOUT");
    end

endmodule
