`timescale 1ns/1ps

module top_cpu_tb;

    logic       clk = 0;
    logic       reset = 1;

    logic [7:0] in_data = 8'b1010_0101;
    logic [7:0] out_data;
    logic [7:0] seg_data;

    logic       halted;

    string rom_file;

    top_cpu TOP_CPU (
        .clk      (clk),
        .reset    (reset),
        .in_data  (in_data),
        .out_data (out_data),
        .seg_data (seg_data),
        .halted   (halted)
    );
    always #5 clk = ~clk;

    initial begin

        if (!$value$plusargs("ROM=%s", rom_file))
            $fatal(1, "Missing +ROM=<file>");

        #1;
        $readmemh(rom_file, TOP_CPU.u_rom.memory);

        $dumpfile("cpu.vcd");
        $dumpvars(0, top_cpu_tb);

        repeat (2) @(posedge clk);

        @(negedge clk);
        if ({out_data, seg_data} !== 16'h0000)
            $fatal(1, "Both output ports must reset to zero");
        reset = 0;

        repeat (200) begin
            @(posedge clk);
            #1;

            if (halted === 1'b1) begin
                if (out_data !== in_data || seg_data !== 8'd42)
                    $fatal(1, "Expected LEDs=A5, display=42, got %h and %0d", out_data, seg_data);
                
                $display("PASS, CPU halted");
                $finish;
            end
        end

        $fatal(1, "Timeout: CPU did not halt");
    end

endmodule
