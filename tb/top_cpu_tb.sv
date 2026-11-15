`timescale 1ns/1ps

module top_cpu_tb;

    logic       clk = 0;
    logic       reset = 1;

    logic [7:0] in_data = 0;
    logic [7:0] out_data;

    logic       halted;

    top_cpu TOP_CPU (
        .clk      (clk),
        .reset    (reset),
        .in_data  (in_data),
        .out_data (out_data),
        .halted   (halted)
    );
    always #5 clk = ~clk;

    initial begin

        $dumpfile("cpu.vcd");
        $dumpvars(0, top_cpu_tb);

        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;

        repeat (200) begin
            @(posedge clk);
            #1;

            if (halted === 1'b1) begin
                if (TOP_CPU.acc !== 8'd12)
                    $fatal(1, "Wrong ACC: expected 12, got %h",
                           TOP_CPU.acc);

                $display("PASS: ACC = 12, CPU halted");
                $finish;
            end
        end

        $fatal(1, "Timeout: CPU did not halt");
    end

endmodule