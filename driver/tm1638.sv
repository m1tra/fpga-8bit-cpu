module TM1638(
    input  logic       clk,
    input  logic       rst,
    input  logic [7:0] data,
    input  logic       start,

    output logic       STB,
    output logic       CLK,
    output logic       DIO
);

    localparam logic [1:0]
        START_TRANSACTION = 2'b00,
        CLK_LOW = 2'b01,
        CLK_HIGH = 2'b10,
        END_TRANSACTION = 2'b11;

    logic [2:0] length;
    logic UPDATE_LEN;

    logic [1:0] state;
    logic [1:0] next_state;


    always_ff @(posedge clk) begin
        if (rst) begin 
            state<= START_TRANSACTION;
            length <= 2'b0;
        end
        else begin
            state<=next_state;
            if (UPDATE_LEN)
                length <= length + 3'd1;
        end
    end
    
    always_comb begin
        STB        = 1'b1;
        CLK        = 1'b0;
        DIO        = data[length];
        next_state = state;
        UPDATE_LEN = 1'b0;

        case (state)
            START_TRANSACTION: begin
                next_state = CLK_LOW;
            end

            CLK_LOW: begin
                STB = 1'b0;
                CLK = 1'b0;
                next_state = CLK_HIGH;
            end

            CLK_HIGH: begin
                STB = 1'b0;
                CLK = 1'b1;

                if (length == 3'd7)
                    next_state = END_TRANSACTION;
                else begin
                    UPDATE_LEN = 1'b1;
                    next_state = CLK_LOW;
                end
            end

            END_TRANSACTION: begin
                STB = 1'b1;
                CLK = 1'b1;
                if (start)
                    next_state = START_TRANSACTION;
            end
        endcase
    end


endmodule