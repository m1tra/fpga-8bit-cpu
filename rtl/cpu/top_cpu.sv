module top_cpu (
    input  logic       clk,
    input  logic       reset,

    input  logic[7:0]  in_data,
    output logic[7:0]  out_data,
    output logic[7:0]  seg_data,

    output logic       halted
);

    logic [7:0] pc, acc, ir, operand;
    logic [7:0] rom_data, ram_data, alu_result;

    logic V, N, C, Z;
    logic alu_v, alu_n, alu_c, alu_z;

    logic mem_req, mem_we, mem_ready;
    logic [2:0] operation;

    logic ld_pc, ld_acc, ld_ir, ld_operand;
    logic ld_flags, ld_in, ld_out;

    logic [1:0] sel_acc;
    logic sel_pc;

    cu u_cu (
        .clk        (clk),
        .reset      (reset),
        .ir         (ir),
        .mem_ready  (mem_ready),

        .V          (V),
        .N          (N),
        .C          (C),
        .Z          (Z),

        .mem_we     (mem_we),
        .mem_req    (mem_req),
        .operation  (operation),

        .ld_pc      (ld_pc),
        .ld_acc     (ld_acc),
        .ld_ir      (ld_ir),
        .ld_operand (ld_operand),
        .ld_flags   (ld_flags),
        .ld_in      (ld_in),
        .ld_out     (ld_out),

        .sel_acc    (sel_acc),
        .sel_pc     (sel_pc),
        .halted     (halted)
    );

    alu u_alu (
        .left_value  (acc),
        .right_value (ram_data),
        .operation   (operation),
        .result      (alu_result),
        .N           (alu_n),
        .Z           (alu_z),
        .V           (alu_v),
        .C           (alu_c)
    );

    ram u_ram (
        .clk       (clk),
        .mem_req   (mem_req),
        .mem_we    (mem_we),
        .addr      (operand),
        .data_in   (acc),
        .data_out  (ram_data),
        .mem_ready (mem_ready)
    );

    rom u_rom (
        .clk      (clk),
        .addr     (pc),
        .data_out (rom_data)
    );


    always_ff @(posedge clk) begin
        if (reset) begin
            {N,Z,V,C} <= 4'b0000;
        end
        
        else if (ld_flags) begin
            {N,Z,V,C} <= {alu_n, alu_z, alu_v, alu_c};
        end
    end



    always_ff @(posedge clk) begin
        if (reset) begin
            acc <= 8'b00000000;
        end
        else if (ld_acc) begin
            case (sel_acc)

                2'b00: acc <= ram_data;
                2'b01: acc <= in_data;
                2'b10: acc <= operand;
                2'b11: acc <= alu_result;
            endcase    
        end
    end



    always_ff @(posedge clk) begin
        if (reset) begin
            pc <= 8'b00000000;
        end
        else if (ld_pc) begin
            case (sel_pc)

                1'b0: pc <= operand;
                1'b1: pc <= pc + 1'b1;

            endcase    
        end
    end



    always_ff @(posedge clk) begin
        if (reset) begin
            ir <= 8'b00000000;
        end
        else if (ld_ir) begin
            ir <= rom_data;
        end
    end



    always_ff @(posedge clk) begin
        if (reset) begin
            operand <= 8'b00000000;
        end
        else if (ld_operand) begin
            operand <= rom_data;
        end
    end



    always_ff @(posedge clk) begin
        if (reset) begin
            out_data <= '0;
            seg_data <= '0;
        end
        else if (ld_out) begin
            case (operand)
                8'd0: out_data <= acc;
                8'd1: seg_data <= acc;
                default: ;
            endcase
        end
    end


endmodule
