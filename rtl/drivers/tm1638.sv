module TM1638 #(
    parameter integer HALF_PERIOD = 250
)(
    input  logic       clk,
    input  logic       rst,
    input  logic [7:0] tx_data,
    input  logic       start,
    input  logic       end_tr,
    input  logic       read,

    inout  logic       DIO,

    output logic       STB,
    output logic       CLK,
    output logic       done,
    output logic [7:0] rx_data
);

    localparam logic [2:0]
        START_TRANSACTION = 3'b000,
        CLK_LOW = 3'b001,
        CLK_HIGH = 3'b010,
        END_TRANSACTION = 3'b011,
        STB_HIGH = 3'b100,
        PREPARE  = 3'b101;

    logic [3:0] state;
    logic [2:0] bit_index;
    logic [7:0] byte_reg;
    logic       end_tr_reg;

    logic read_reg;

    logic dio_out;

    assign DIO = read_reg ? 1'bz : dio_out;
    
    localparam integer TIMER_WIDTH = $clog2(HALF_PERIOD);
    logic [TIMER_WIDTH-1:0] timer;
    logic tick;

    always_ff @( posedge clk ) begin
        if (rst == 1'b1) begin
            tick <= 1'b0;
            timer <= 'b0;
        end
        else begin
            if (timer == HALF_PERIOD) begin
                timer <= 'b0;
                tick <= 1'b1;
            end
            else begin
                timer <= timer + 1'b1;
                tick <= 1'b0;
            end
        end
    end

    always_ff @( posedge clk ) begin
        if (rst == 1'b1) begin
            state <= START_TRANSACTION;
            bit_index <= 3'b0;
            byte_reg <= 8'b0;
            end_tr_reg <= 1'b0;

            read_reg <= 1'b1;
            rx_data  <= '0;

            STB <= 1'b1;
            CLK <= 1'b0;
            dio_out <= 1'b0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            case (state)
                START_TRANSACTION: begin
                    if (start) begin
                        byte_reg <= tx_data;
                        end_tr_reg <= end_tr;
                        bit_index <= 'b0;
                        
                        read_reg <= read;

                        STB <= 1'b0;
                        dio_out <= tx_data[0];
                        state <= PREPARE;                      
                    end
                end
                PREPARE: begin
                    if (tick) begin
                        CLK   <= 1'b0;
                        state <= CLK_LOW;
                    end
                end
                CLK_LOW: begin
                    if (tick) begin
                        if (read_reg)
                            rx_data[bit_index] <= DIO;

                        CLK <= 1'b1;
                        state <= CLK_HIGH;
                    end
                end
                CLK_HIGH: begin
                    if (tick) begin
        
                        if (bit_index == 3'd7) begin
                            state <= END_TRANSACTION;
                        end
                        else begin
                            CLK<=1'b0;
                            bit_index <= bit_index + 3'd1;
                            
                            if (!read_reg)
                                dio_out <= byte_reg[bit_index + 3'd1];
                            state <= CLK_LOW;
                        end
                    end
                end
                END_TRANSACTION: begin
                    if (tick) begin
                        if (end_tr_reg) begin
                            STB <= 1'b1;
                            state <= STB_HIGH;
                        end

                        else begin
                            STB <= 1'b0;
                            done <= 1'b1;
                            state <= START_TRANSACTION;
                        end
                    end
                end
                STB_HIGH: begin
                    if (tick) begin
                        done  <= 1'b1;
                        state <= START_TRANSACTION;
                    end
                end
                default: begin
                    STB   <= 1'b1;
                    CLK   <= 1'b0;
                    state <= START_TRANSACTION;
                end
            endcase
        end
    end
    



endmodule