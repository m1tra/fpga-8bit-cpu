module seven_segment (
    input  logic [7:0] value,
    output logic [7:0] hundreds,
    output logic [7:0] tens,
    output logic [7:0] ones
);

    function automatic logic [7:0] encode(input logic [3:0] digit);
        case (digit)
            4'd0: encode = 8'h3F;
            4'd1: encode = 8'h06;
            4'd2: encode = 8'h5B;
            4'd3: encode = 8'h4F;
            4'd4: encode = 8'h66;
            4'd5: encode = 8'h6D;
            4'd6: encode = 8'h7D;
            4'd7: encode = 8'h07;
            4'd8: encode = 8'h7F;
            4'd9: encode = 8'h6F;
            default: encode = 8'h00;
        endcase
    endfunction

    function automatic logic [11:0] to_bcd(input logic [7:0] binary);
        logic [11:0] digits;
        digits = '0;
        for (int i = 7; i >= 0; i--) begin
            if (digits[3:0] >= 5)
                digits[3:0] = digits[3:0] + 4'd3;
            if (digits[7:4] >= 5)
                digits[7:4] = digits[7:4] + 4'd3;
            digits = {digits[10:0], binary[i]};
        end
        to_bcd = digits;
    endfunction

    logic [11:0] bcd;
    assign bcd = to_bcd(value);
    assign hundreds = (bcd[11:8] == 0) ? 8'h00 : encode(bcd[11:8]);
    assign tens = (bcd[11:4] == 0) ? 8'h00 : encode(bcd[7:4]);
    assign ones = encode(bcd[3:0]);
endmodule
