module rom (
    input  logic       clk,
    input  logic [7:0] addr,
    output logic [7:0] data_out
);

    logic [7:0] memory [0:255];

    initial begin
        $readmemh("build/counter.hex", memory);
    end

    always_ff @(posedge clk) begin
        data_out <= memory[addr];
    end

endmodule