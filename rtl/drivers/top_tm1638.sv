module top_tm1638 (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] tx_data,
    input  logic [7:0] seg_data,

    output logic [7:0] rx_data,
    output logic       STB,
    output logic       TM_CLK,
    inout  wire        DIO
);

    localparam logic [2:0]
        PH_MODE     = 3'd0,
        PH_ADDR     = 3'd1,
        PH_DATA     = 3'd2,
        PH_DISPLAY  = 3'd3,
        PH_READ_CMD = 3'd4,
        PH_READ     = 3'd5;

    localparam logic [1:0]
        SEND  = 2'd0,
        WAIT  = 2'd1,
        CHECK = 2'd2;

    logic [2:0] phase;
    logic [1:0] state;

    logic [3:0] display_addr;
    logic [1:0] rx_index;

    logic [7:0] led_frame, seg_frame;
    logic [7:0] hundreds, tens, ones;
    wire led_address = display_addr[0];
    wire led_on = led_frame[display_addr[3:1]];
    logic [7:0] send_byte;
    logic [7:0] received_byte;

    logic [7:0] key_bytes [0:3];

    logic tx_start;
    logic tx_end_tr;
    logic tx_done;
    logic read_mode;

    seven_segment digits (
        .value    (seg_frame),
        .hundreds (hundreds),
        .tens     (tens),
        .ones     (ones)
    );

    TM1638 tm1638 (
        .clk     (clk),
        .rst     (reset),
        .tx_data    (send_byte),
        .read    (read_mode),
        .rx_data (received_byte),
        .start   (tx_start),
        .end_tr  (tx_end_tr),
        .STB     (STB),
        .CLK     (TM_CLK),
        .DIO     (DIO),
        .done    (tx_done)
    );

    always_ff @(posedge clk) begin
        if (reset) begin
            led_frame <= '0;
            seg_frame <= '0;
            state     <= SEND;
            phase     <= PH_MODE;
            display_addr <= '0;
            rx_index  <= '0;
            tx_start  <= 1'b0;
            rx_data   <= '0;

            for (int i = 0; i < 4; i++)
                key_bytes[i] <= '0;
        end
        else begin
            tx_start <= 1'b0;

            case (state)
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
                                display_addr <= '0;
                                phase <= PH_DATA;
                                state <= SEND;
                            end

                            PH_DATA: begin
                                if (display_addr == 4'hF) begin
                                    phase <= PH_DISPLAY;
                                end
                                else begin
                                    display_addr <= display_addr + 4'd1;
                                end

                                state <= SEND;
                            end

                            PH_DISPLAY: begin
                                phase <= PH_READ_CMD;
                                state <= SEND;
                            end

                            PH_READ_CMD: begin
                                rx_index <= '0;
                                phase    <= PH_READ;
                                state    <= SEND;
                            end

                            PH_READ: begin
                                key_bytes[rx_index] <= received_byte;

                                if (rx_index == 2'd3) begin
                                    rx_data <= {
                                        received_byte[4], // кнопка 7
                                        key_bytes[2][4],  // кнопка 6
                                        key_bytes[1][4],  // кнопка 5
                                        key_bytes[0][4],  // кнопка 4
                                        received_byte[0], // кнопка 3
                                        key_bytes[2][0],  // кнопка 2
                                        key_bytes[1][0],  // кнопка 1
                                        key_bytes[0][0]   // кнопка 0
                                    };
                                    state   <= CHECK;
                                end
                                else begin
                                    rx_index <= rx_index + 2'd1;
                                    state    <= SEND;
                                end
                            end

                            default: state <= CHECK;
                        endcase
                    end
                end

                CHECK: begin
                    if (led_frame != tx_data || seg_frame != seg_data) begin
                        led_frame <= tx_data;
                        seg_frame <= seg_data;
                        phase     <= PH_MODE;
                    end
                    else begin
                        phase <= PH_READ_CMD;
                    end

                    state <= SEND;
                end

                default: state <= CHECK;
            endcase
        end
    end

    always_comb begin
        send_byte = 8'h00;
        tx_end_tr = 1'b1;
        read_mode = 1'b0;

        case (phase)
            PH_MODE: begin
                send_byte = 8'h40;
            end

            PH_ADDR: begin
                send_byte = 8'hC0;
                tx_end_tr = 1'b0;
            end

            PH_DATA: begin
                tx_end_tr = (display_addr == 4'hF);
                if (led_address) begin
                    send_byte = {7'b0, led_on};
                end
                else begin
                    case (display_addr)
                        4'hA: send_byte = hundreds;
                        4'hC: send_byte = tens;
                        4'hE: send_byte = ones;
                        default: send_byte = 8'h00;
                    endcase
                end
            end

            PH_DISPLAY: begin
                send_byte = 8'h8F;
            end

            PH_READ_CMD: begin
                send_byte = 8'h42;
                tx_end_tr = 1'b0;
            end

            PH_READ: begin
                read_mode = 1'b1;

                tx_end_tr = (rx_index == 2'd3);
            end

            default: begin
            end
        endcase
    end

endmodule
