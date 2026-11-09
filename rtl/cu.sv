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

    localparam logic [2:0]
        IN_FETCH = 3'b000,
        IN_LATCH = 3'b001,
        OP_FETCH = 3'b010,
        OP_LATCH = 3'b011,
        EXECUTION = 3'b100,
        HALTED = 3'b101;

    logic [2:0] state;
    logic [2:0] next_state;
    

    always_comb begin 

        next_state = state;
        
        case (state)
        
            IN_FETCH: begin 
                next_state = IN_LATCH;
            end

            IN_LATCH: begin 

                ld_ir = 1'b1;
                sel_pc = 1'b1;
                ld_pc = 1'b1;

                next_state = OP_FETCH;

            end

            OP_FETCH: begin 
                case (ir)

                    NOP, HALT: next_state = EXECUTION;
                    default:   next_state = OP_LATCH;

                endcase
            end

            OP_LATCH: begin 

                sel_pc = 1'b1;
                ld_pc = 1'b1;              

                next_state = EXECUTION;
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