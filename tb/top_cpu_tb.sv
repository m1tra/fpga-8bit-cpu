`timescale 1ns/1ps

module top_cpu_tb;

    logic       clk = 0;
    logic       reset = 1;

    logic [7:0] in_data = 0;
    logic [7:0] out_data;

    logic       halted;

    string rom_file;
    logic [7:0] expected_acc;

    top_cpu TOP_CPU (
        .clk      (clk),
        .reset    (reset),
        .in_data  (in_data),
        .out_data (out_data),
        .halted   (halted)
    );
    always #5 clk = ~clk;

    initial begin

        if (!$value$plusargs("ROM=%s", rom_file))
            $fatal(1, "Missing +ROM=<file>");
        if (!$value$plusargs("EXPECT_ACC=%h", expected_acc))
            $fatal(1, "Missing +EXPECT_ACC=<hex>");

        #1;
        $readmemh(rom_file, TOP_CPU.u_rom.memory);

        $dumpfile("cpu.vcd");
        $dumpvars(0, top_cpu_tb);

        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;

        repeat (200) begin
            @(posedge clk);
            #1;

            if (halted === 1'b1) begin
                if (TOP_CPU.acc !== expected_acc)
                    $fatal(1, "Wrong ACC: expected %h, got %h",
                           expected_acc, TOP_CPU.acc);
                
                $display("PASS: ACC = %h, CPU halted", TOP_CPU.acc);
                $finish;
            end
        end

        $fatal(1, "Timeout: CPU did not halt");
    end

endmodule