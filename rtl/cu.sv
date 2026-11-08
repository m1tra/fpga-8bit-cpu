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

    localparam logic [7:0]
        ADD   = 8'b00000000,
        SUB   = 8'b00000001,
        LOAD  = 8'b00000010,
        STORE = 8'b00000011,
        LDI   = 8'b00000100,
        JUMP  = 8'b00000101,
        BEC   = 8'b00000110,
        BENC  = 8'b00000111,
        BEV   = 8'b00001000,
        BENV  = 8'b00001001,
        BEN   = 8'b00001010,
        BENN  = 8'b00001011,
        BEZ   = 8'b00001100,
        BENZ  = 8'b00001101,
        HALT  = 8'b00001110,
        NOP   = 8'b00001111,
        IN    = 8'b00010000,
        OUT   = 8'b00010001;

    localparam logic [1:0]
        IN_FETCH = 2'b00,
        OP_FETCH = 2'b01,
        EXECUTION = 2'b10,
        HALTED = 2'b11;

    logic [1:0] state;
    logic [1:0] next_state;

    always_comb begin 

        next_state = state;
        
        case (state)
        
            IN_FETCH: begin 
            
            end

            OP_FETCH: begin 
            
            end

            EXECUTION: begin 
                case (ir)

                    ADD: 
                        begin

                        end 

                endcase
            
            end
            
            HALTED: begin 
            
            end    
        endcase

    end

    always_ff @(posedge clk) begin
        if (reset)
            state <= IN_FETCH;
        else begin
            state <= next_state;
        end    
    end


endmodule