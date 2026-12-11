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
    output logic       sel_pc,

    output logic       halted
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

    assign halted = (state == HALTED);
    

    always_comb begin 

        next_state = state;

        mem_we     = 1'b0;
        mem_req    = 1'b0;
        operation  = 3'b000;

        ld_pc      = 1'b0;
        ld_acc     = 1'b0;
        ld_ir      = 1'b0;
        ld_operand = 1'b0;
        ld_flags   = 1'b0;
        ld_in      = 1'b0;
        ld_out     = 1'b0;

        sel_acc    = 2'b00;
        sel_pc     = 1'b0;
        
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

                ld_operand = 1'b1;
                sel_pc = 1'b1;
                ld_pc = 1'b1;

                next_state = EXECUTION;

            end

            EXECUTION: begin 
                case (ir)

                    ADD: 
                        begin
                            mem_req = 1'b1;
                            mem_we = 1'b0;
                            operation = 3'b000;
                            sel_acc = 2'b11; // линия из алу

                            if (mem_ready) begin
                                ld_acc = 1'b1;
                                ld_flags = 1'b1;
                                next_state = IN_FETCH;
                            end
                                
                        end

                    SUB: 
                        begin
                            mem_req = 1'b1;
                            mem_we = 1'b0;
                            operation = 3'b001;
                            sel_acc = 2'b11;

                            if (mem_ready) begin
                                ld_acc = 1'b1;
                                ld_flags = 1'b1;
                                next_state = IN_FETCH;
                            end
                                
                        end

                    LOAD: 
                        begin
                            mem_req = 1'b1;
                            mem_we = 1'b0;
                            sel_acc = 2'b00; // mem линия

                            if (mem_ready) begin
                                ld_acc = 1'b1;
                                next_state = IN_FETCH;
                            end
                                
                        end

                    STORE: 
                        begin
                            mem_req = 1'b1;
                            mem_we = 1'b1;

                            if (mem_ready) begin
                                
                                next_state = IN_FETCH;
                            end
                                
                        end

                    LDI: 
                        begin
                            
                            sel_acc = 2'b10;
                            ld_acc = 1'b1;
                                
                            next_state = IN_FETCH;
                                
                        end

                    JUMP: 
                        begin
                            
                            sel_pc = 1'b0;
                            ld_pc = 1'b1;
                                
                            next_state = IN_FETCH;
                                
                        end

                    BEC:
                        begin
                                                    
                            if (C == 1) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;

                        end

                    BENC:
                        begin
                            if (C == 0) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BEV:
                        begin
                            if (V == 1) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BENV:
                        begin
                            if (V == 0) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BEZ:
                        begin
                            if (Z == 1) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BENZ:
                        begin
                            if (Z == 0) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BEN:
                        begin
                            if (N == 1) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    BENN:
                        begin
                            if (N == 0) begin
                                sel_pc = 1'b0;
                                ld_pc = 1'b1;
                                
                            end
                            
                            next_state = IN_FETCH;
                        end

                    IN: 
                        begin
                            
                            ld_in = 1'b1;
                            sel_acc =2'b01;
                            ld_acc = 1'b1;
                            operation = 3'b011;
                            ld_flags = 1'b1;

                            next_state = IN_FETCH;
                                
                        end
                        
                    OUT: 
                        begin
                            
                            ld_out = 1'b1;

                            next_state = IN_FETCH;
                                
                        end
                    NOP: 
                        begin
                            
                            next_state = IN_FETCH;
                                
                        end

                    HALT: 
                        begin

                            next_state = HALTED;
                                
                        end

                    default: next_state = HALTED;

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