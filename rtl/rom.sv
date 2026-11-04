module rom (
    input logic clk,
    input logic [7:0] addr_bus,
    output logic [7:0] data_bus,
);
    
    logic [7:0] memory [0:255];

    initial begin
        $readmemh("programs/demo.hex", memory);
    end

    always_ff @( posedge clk ) begin : get_data
        data_bus <= memory[addr_bus];
    end

endmodule