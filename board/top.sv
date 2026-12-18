module top (
    input  logic clk,
    input  logic reset,
    output logic STB,
    output logic TM_CLK,
    inout wire  DIO
);
    logic [7:0] cpu_out;
    logic [7:0] seg_data;
    logic [7:0] cpu_in;
    logic halted;

    top_cpu cpu (
        .clk      (clk),
        .reset    (reset),
        .in_data  (cpu_in),
        .out_data (cpu_out),
        .seg_data (seg_data),
        .halted   (halted)
    );

    top_tm1638 display (
        .clk    (clk),
        .reset  (reset),
        .tx_data   (cpu_out),
        .seg_data  (seg_data),
        .rx_data   (cpu_in),
        .STB    (STB),
        .TM_CLK (TM_CLK),
        .DIO    (DIO)
    );
endmodule
