module top (
    input  logic clk,
    input  logic reset,
    output logic STB,
    output logic TM_CLK,
    output logic DIO
);
    logic [7:0] cpu_out;
    logic [7:0] cpu_in;
    logic halted;

    assign cpu_in = 8'h00;

    top_cpu cpu (
        .clk      (clk),
        .reset    (reset),
        .in_data  (cpu_in),
        .out_data (cpu_out),
        .halted   (halted)
    );

    top_tm1638 display (
        .clk    (clk),
        .reset  (reset),
        .data   (cpu_out),
        .STB    (STB),
        .TM_CLK (TM_CLK),
        .DIO    (DIO)
    );
endmodule