`timescale 1ns/1ps

module tm1638_tb;

    logic       clk = 0;
    logic       reset = 1;

    logic [7:0] in_data = 8'hA5;

    logic STB, tm_clk, DIO, done;
    logic [7:0] received;
    integer bit_count;

    TM1638 dut (
        .clk   (clk),
        .rst   (reset),
        .tx_data (in_data),
        .read  (1'b0),
        .start (1'b1),
        .end_tr (1'b1),
        .STB   (STB),
        .done (done),
        .CLK   (tm_clk),
        .DIO   (DIO)
    );

    always #5 clk = ~clk;

    initial begin

        received = 8'b0;
        bit_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 0;

        wait (STB == 1'b0);

        while (bit_count < 8) begin
            @(posedge tm_clk);
            received[bit_count] = DIO;
            bit_count = bit_count + 1;
        end

        wait (STB == 1'b1);

        if (received !== in_data)
            $fatal(1, "Wrong: Expected %h, received %h", in_data, received);

        $display("PASS: sent %h", received);
        $finish;
    end


endmodule
