module ram (
    input  logic       clk,
    input  logic       mem_req,
    input  logic       mem_we,
    input  logic [7:0] addr,
    input  logic [7:0] data_in,

    output logic [7:0] data_out,
    output logic mem_ready
);

    logic [7:0] memory [0:255];

    initial begin
        $readmemh("programs/ram.hex", memory);
    end
    
    always_ff @(posedge clk) begin

        if (mem_req) begin
 
            if (mem_we) begin
                memory[addr] <= data_in;
            end else begin
                data_out <= memory[addr];
            end

            mem_ready <= 1'b1;

        end else begin
            mem_ready <= 1'b0;
        end

    end

endmodule