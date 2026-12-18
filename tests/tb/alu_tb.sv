`timescale 1ns/1ps

module alu_tb;

    logic [7:0] left_value;
    logic [7:0] right_value;
    logic [2:0] operation;

    logic [7:0] result;
    logic N;
    logic Z;
    logic V;
    logic C;

    alu ALU_UT (
        .left_value  (left_value),
        .right_value (right_value),
        .operation   (operation),
        .result      (result),
        .V           (V),
        .C           (C),
        .Z           (Z),
        .N           (N)
    );


    task automatic check(input int op, input int a, input int b);
        int signed_a, signed_b, signed_result;
        logic [7:0] expected;
        logic expected_c, expected_v, expected_n, expected_z;

        operation = op[2:0];
        left_value = a[7:0];
        right_value = b[7:0];

        signed_a = (a >= 128) ? a - 256 : a;
        signed_b = (b >= 128) ? b - 256 : b;
        signed_result = 0;
        expected_c = 0;
        case (op)
            0: begin
                expected = a + b;
                expected_c = (a + b > 255);
                signed_result = signed_a + signed_b;
            end
            1: begin
                expected = a - b;
                expected_c = (a < b);
                signed_result = signed_a - signed_b;
            end
            2: expected = b;
            3: expected = a;
            default: expected = 0;
        endcase
        expected_v = (signed_result < -128 || signed_result > 127);
        expected_n = expected[7];
        expected_z = (expected == 0);

        #1;
        if ({result, N, Z, V, C} !== {expected, expected_n, expected_z, expected_v, expected_c})
            $fatal(1, "op=%b a=%h b=%h: expected %h NZVC=%b%b%b%b, got %h NZVC=%b%b%b%b",
                   operation, left_value, right_value, expected, expected_n, expected_z,
                   expected_v, expected_c, result, N, Z, V, C);
    endtask

    initial begin
        int checked;
        checked = 0;
        for (int op = 0; op < 8; op++) begin
            for (int a = 0; a < 256; a++) begin
                for (int b = 0; b < 256; b++) begin
                    check(op, a, b);
                    checked++;
                end
            end
        end
        $display("PASS: ALU result and NZVC for %0d input combinations", checked);
        $finish;
    end

endmodule
