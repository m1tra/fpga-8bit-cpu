module cu (
    input  logic       clk,
    input  logic       reset,

    input  logic [7:0] ir,
    input  logic       mem_ready,

    input  logic       V,
    input  logic       N,
    input  logic       C,
    input  logic       Z,

    output logic       mem_we,
    output logic       mem_req,

    output logic [2:0] operation,

    output logic       ld_pc,
    output logic       ld_acc,
    output logic       ld_ir,
    output logic       ld_operand,
    output logic       ld_flags,
    output logic       ld_in,
    output logic       ld_out,

    output logic [1:0] sel_acc,
    output logic       sel_pc
);

    

endmodule