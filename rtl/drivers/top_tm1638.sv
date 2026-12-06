module top_tm1638(
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] data,
    output logic       STB,
    output logic       TM_CLK,
    output logic       DIO
);

    localparam logic [1:0]
        PH_MODE    = 2'd0,
        PH_ADDR    = 2'd1,
        PH_DATA    = 2'd2,
        PH_DISPLAY = 2'd3;

    logic [1:0] phase;

    localparam logic [2:0]
        SEND = 2'b00,
        WAIT = 2'b01,
        IDLE = 2'b10,
        WAIT_NEW_DATA = 2'b11;
    

    logic [2:0] led_index;
    logic [1:0] state;
    logic [7:0] byte_reg;

    logic [7:0] tx_data;
    logic       tx_start;
    logic       tx_end_tr;
    logic       tx_done;

    TM1638 tm1638 (
        .clk    (clk),
        .rst    (reset),
        .data   (tx_data),
        .start  (tx_start),
        .end_tr (tx_end_tr),
        .STB    (STB),
        .CLK    (TM_CLK),
        .DIO    (DIO),
        .done   (tx_done)
    );

    always_ff @( posedge clk ) begin
        if (reset) begin
            byte_reg <= data;
            state <= SEND;
            phase <= PH_MODE;
            led_index <= 'b0;
            tx_start <= 1'b0;
        end
        else begin
            case (state)

                IDLE: begin
                    byte_reg  <= data;
                    led_index <= 3'd0;
                    phase     <= PH_MODE;
                    state     <= SEND;
                end

                SEND: begin
                    tx_start <= 1'b1;
                    state    <= WAIT;
                end

                WAIT: begin
                    if (tx_done) begin
                        case (phase)
                            PH_MODE: begin
                                phase <= PH_ADDR;
                                state <= SEND;
                            end

                            PH_ADDR: begin
                                phase <= PH_DATA;
                                state <= SEND;
                            end

                            PH_DATA: begin

                                if (led_index == 3'd7) begin
                                    phase <= PH_DISPLAY;
                                end else begin
                                    led_index <= led_index + 3'd1;
                                    phase <= PH_ADDR;
                                end

                                state <= SEND;
                            end

                            PH_DISPLAY: begin
                                state <= WAIT_NEW_DATA;
                            end
                        endcase
                    end
                end

                WAIT_NEW_DATA: begin
                    if (byte_reg != data)
                        state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

    always_comb begin
        tx_data = 8'b0;
        tx_end_tr = 1'b1;
        case (phase)

            PH_MODE: begin
                tx_data = 8'h44;
            end

            PH_ADDR: begin
                tx_data = 8'hC1 + {4'b0, led_index, 1'b0};
                tx_end_tr = 1'b0;
            end
            
            PH_DATA: begin
                tx_data = {7'b0, byte_reg[led_index]};
            end

            PH_DISPLAY: begin
                tx_data = 8'h8F;
            end

        endcase
        
    end



endmodule