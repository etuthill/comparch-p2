
// RV32I memory module with Game of Life display registers.

module memory #(
    parameter IMEM_INIT_FILE_PREFIX = "",
    parameter DMEM_INIT_FILE_PREFIX = "",
    parameter CLK_FREQ = 12000000
)(
    input logic clk,
    input logic [2:0] funct3,
    input logic dmem_wren,
    input logic [31:0] dmem_address,
    input logic [31:0] dmem_data_in,
    input logic [31:0] imem_address,
    output logic [31:0] imem_data_out,
    output logic [31:0] dmem_data_out,
    output logic reset,
    output logic led,
    output logic red,
    output logic green,
    output logic blue,

    // Game of Life display interface
    output logic [63:0] cells,
    output logic display_refresh
);

    localparam TICKS_PER_MILLISECOND = CLK_FREQ / 1000;
    localparam TICKS_PER_MICROSECOND = CLK_FREQ / 1000000;

    // Existing memory-mapped peripherals
    logic [31:0] leds = 32'd0;
    logic [31:0] millis = 32'd0;
    logic [31:0] micros = 32'd0;

    // Game of Life cell registers
    // One bit per cell: 0 = dead, 1 = alive.
    logic [63:0] cell_registers = 64'd0;

    logic [7:0] pwm_counter = 8'd0;
    logic [$clog2(TICKS_PER_MILLISECOND)-1:0] millis_counter = '0;
    logic [$clog2(TICKS_PER_MICROSECOND)-1:0] micros_counter = '0;

    // Instruction memory outputs
    logic [7:0] imem_data_out0;
    logic [7:0] imem_data_out1;
    logic [7:0] imem_data_out2;
    logic [7:0] imem_data_out3;

    // Data memory write enables
    logic dmem_wren0;
    logic dmem_wren1;
    logic dmem_wren2;
    logic dmem_wren3;

    logic [7:0] dmem_data_in0;
    logic [7:0] dmem_data_in1;
    logic [7:0] dmem_data_in2;
    logic [7:0] dmem_data_in3;

    logic [7:0] dmem_data_out0;
    logic [7:0] dmem_data_out1;
    logic [7:0] dmem_data_out2;
    logic [7:0] dmem_data_out3;

    logic dmem_address0 = 1'b0;
    logic dmem_address1 = 1'b0;
    logic dmem_word = 1'b1;
    logic dmem_halfword = 1'b0;
    logic dmem_unsigned = 1'b0;

    logic is_leds;
    logic is_millis;
    logic is_micros;
    logic is_dmem;
    logic is_cells;
    logic is_refresh;

    logic [31:0] dmem_data_value = 32'd0;
    logic [31:0] dmem_dout;

    logic [15:0] dmem_dout10;
    logic [15:0] dmem_dout32;

    logic [7:0] dmem_dout0;
    logic [7:0] dmem_dout1;
    logic [7:0] dmem_dout2;
    logic [7:0] dmem_dout3;

    logic sign_bit0;
    logic sign_bit1;
    logic sign_bit2;
    logic sign_bit3;

    logic [7:0] dmem_din0;
    logic [7:0] dmem_din1;
    logic [7:0] dmem_din2;
    logic [7:0] dmem_din3;

    logic dmem_addr0;
    logic dmem_addr1;

    logic dmem_write_enable;
    logic dmem_write_word;
    logic dmem_write_halfword;

    // Instruction memory
    memory_array #(
        .INIT_FILE((IMEM_INIT_FILE_PREFIX != "") ? {IMEM_INIT_FILE_PREFIX, "0.txt"} : "")
    ) imem0 (
        .clk(clk),
        .write_enable(1'b0),
        .address(imem_address[11:2]),
        .data_in(8'd0),
        .data_out(imem_data_out0)
    );

    memory_array #(
        .INIT_FILE((IMEM_INIT_FILE_PREFIX != "") ? {IMEM_INIT_FILE_PREFIX, "1.txt"} : "")
    ) imem1 (
        .clk(clk),
        .write_enable(1'b0),
        .address(imem_address[11:2]),
        .data_in(8'd0),
        .data_out(imem_data_out1)
    );

    memory_array #(
        .INIT_FILE((IMEM_INIT_FILE_PREFIX != "") ? {IMEM_INIT_FILE_PREFIX, "2.txt"} : "")
    ) imem2 (
        .clk(clk),
        .write_enable(1'b0),
        .address(imem_address[11:2]),
        .data_in(8'd0),
        .data_out(imem_data_out2)
    );

    memory_array #(
        .INIT_FILE((IMEM_INIT_FILE_PREFIX != "") ? {IMEM_INIT_FILE_PREFIX, "3.txt"} : "")
    ) imem3 (
        .clk(clk),
        .write_enable(1'b0),
        .address(imem_address[11:2]),
        .data_in(8'd0),
        .data_out(imem_data_out3)
    );

    assign imem_data_out =
        (imem_address[31:12] == 20'd1)
        ? {imem_data_out3, imem_data_out2, imem_data_out1, imem_data_out0}
        : 32'd0;

    // Data memory
    memory_array #(
        .INIT_FILE((DMEM_INIT_FILE_PREFIX != "") ? {DMEM_INIT_FILE_PREFIX, "0.txt"} : "")
    ) dmem0 (
        .clk(clk),
        .write_enable(dmem_wren0),
        .address(dmem_address[11:2]),
        .data_in(dmem_data_in0),
        .data_out(dmem_data_out0)
    );

    memory_array #(
        .INIT_FILE((DMEM_INIT_FILE_PREFIX != "") ? {DMEM_INIT_FILE_PREFIX, "1.txt"} : "")
    ) dmem1 (
        .clk(clk),
        .write_enable(dmem_wren1),
        .address(dmem_address[11:2]),
        .data_in(dmem_data_in1),
        .data_out(dmem_data_out1)
    );

    memory_array #(
        .INIT_FILE((DMEM_INIT_FILE_PREFIX != "") ? {DMEM_INIT_FILE_PREFIX, "2.txt"} : "")
    ) dmem2 (
        .clk(clk),
        .write_enable(dmem_wren2),
        .address(dmem_address[11:2]),
        .data_in(dmem_data_in2),
        .data_out(dmem_data_out2)
    );

    memory_array #(
        .INIT_FILE((DMEM_INIT_FILE_PREFIX != "") ? {DMEM_INIT_FILE_PREFIX, "3.txt"} : "")
    ) dmem3 (
        .clk(clk),
        .write_enable(dmem_wren3),
        .address(dmem_address[11:2]),
        .data_in(dmem_data_in3),
        .data_out(dmem_data_out3)
    );

    // Address decoding
    assign is_leds    = (dmem_address[31:2] == 30'h3FFFFFFF);
    assign is_millis  = (dmem_address[31:2] == 30'h3FFFFFFE);
    assign is_micros  = (dmem_address[31:2] == 30'h3FFFFFFD);
    assign is_dmem    = (dmem_address[31:12] == 20'd0);

    assign is_cells =
        (dmem_address >= 32'hFFFFFF00) &&
        (dmem_address <= 32'hFFFFFF3F);

    assign is_refresh = (dmem_address == 32'hFFFFFF40);

    // Preserve read controls across the synchronous memory read.
    always_ff @(posedge clk) begin
        dmem_address1 <= dmem_address[1];
        dmem_address0 <= dmem_address[0];
        dmem_word <= funct3[1];
        dmem_halfword <= funct3[0];
        dmem_unsigned <= funct3[2];
    end

    // Existing peripheral read registers
    always_ff @(posedge clk) begin
        if (is_leds)
            dmem_data_value <= leds;
        else if (is_millis)
            dmem_data_value <= millis;
        else if (is_micros)
            dmem_data_value <= micros;
        else if (is_refresh)
            dmem_data_value <= 32'd0;
        else if (is_cells)
            dmem_data_value <=
                {24'd0, cell_registers[dmem_address[5:0]]}
                << (8 * dmem_address[1:0]);
        else
            dmem_data_value <= 32'd0;
    end

    assign dmem_dout =
        is_dmem
        ? {dmem_data_out3, dmem_data_out2, dmem_data_out1, dmem_data_out0}
        : dmem_data_value;

    assign dmem_dout10 = dmem_dout[15:0];
    assign dmem_dout32 = dmem_dout[31:16];

    assign dmem_dout0 = dmem_dout[7:0];
    assign dmem_dout1 = dmem_dout[15:8];
    assign dmem_dout2 = dmem_dout[23:16];
    assign dmem_dout3 = dmem_dout[31:24];

    assign sign_bit0 = dmem_dout[7];
    assign sign_bit1 = dmem_dout[15];
    assign sign_bit2 = dmem_dout[23];
    assign sign_bit3 = dmem_dout[31];

    // Word, halfword, and byte reads
    always_comb begin
        if (dmem_word) begin
            dmem_data_out = dmem_dout;
        end
        else if (dmem_halfword && !dmem_unsigned) begin
            dmem_data_out = dmem_address1
                ? {{16{sign_bit3}}, dmem_dout32}
                : {{16{sign_bit1}}, dmem_dout10};
        end
        else if (dmem_halfword && dmem_unsigned) begin
            dmem_data_out = dmem_address1
                ? {16'd0, dmem_dout32}
                : {16'd0, dmem_dout10};
        end
        else if (!dmem_halfword && !dmem_unsigned) begin
            case ({dmem_address1, dmem_address0})
                2'b00: dmem_data_out = {{24{sign_bit0}}, dmem_dout0};
                2'b01: dmem_data_out = {{24{sign_bit1}}, dmem_dout1};
                2'b10: dmem_data_out = {{24{sign_bit2}}, dmem_dout2};
                2'b11: dmem_data_out = {{24{sign_bit3}}, dmem_dout3};
                default: dmem_data_out = 32'd0;
            endcase
        end
        else begin
            case ({dmem_address1, dmem_address0})
                2'b00: dmem_data_out = {24'd0, dmem_dout0};
                2'b01: dmem_data_out = {24'd0, dmem_dout1};
                2'b10: dmem_data_out = {24'd0, dmem_dout2};
                2'b11: dmem_data_out = {24'd0, dmem_dout3};
                default: dmem_data_out = 32'd0;
            endcase
        end
    end

    // Data memory write data
    assign dmem_din0 = dmem_data_in[7:0];
    assign dmem_din1 = dmem_data_in[15:8];
    assign dmem_din2 = dmem_data_in[23:16];
    assign dmem_din3 = dmem_data_in[31:24];

    assign dmem_addr0 = dmem_address[0];
    assign dmem_addr1 = dmem_address[1];

    assign dmem_write_enable = is_dmem && dmem_wren;
    assign dmem_write_word = funct3[1];
    assign dmem_write_halfword = funct3[0];

    // Byte, halfword, and word writes to data memory
    always_comb begin
        if (dmem_write_word) begin
            dmem_wren0 = dmem_write_enable;
            dmem_wren1 = dmem_write_enable;
            dmem_wren2 = dmem_write_enable;
            dmem_wren3 = dmem_write_enable;
            dmem_data_in0 = dmem_din0;
            dmem_data_in1 = dmem_din1;
            dmem_data_in2 = dmem_din2;
            dmem_data_in3 = dmem_din3;
        end
        else if (dmem_write_halfword && !dmem_addr1) begin
            dmem_wren0 = dmem_write_enable;
            dmem_wren1 = dmem_write_enable;
            dmem_wren2 = 1'b0;
            dmem_wren3 = 1'b0;
            dmem_data_in0 = dmem_din0;
            dmem_data_in1 = dmem_din1;
            dmem_data_in2 = 8'd0;
            dmem_data_in3 = 8'd0;
        end
        else if (dmem_write_halfword && dmem_addr1) begin
            dmem_wren0 = 1'b0;
            dmem_wren1 = 1'b0;
            dmem_wren2 = dmem_write_enable;
            dmem_wren3 = dmem_write_enable;
            dmem_data_in0 = 8'd0;
            dmem_data_in1 = 8'd0;
            dmem_data_in2 = dmem_din0;
            dmem_data_in3 = dmem_din1;
        end
        else begin
            case ({dmem_addr1, dmem_addr0})
                2'b00: begin
                    dmem_wren0 = dmem_write_enable;
                    dmem_wren1 = 1'b0;
                    dmem_wren2 = 1'b0;
                    dmem_wren3 = 1'b0;
                    dmem_data_in0 = dmem_din0;
                    dmem_data_in1 = 8'd0;
                    dmem_data_in2 = 8'd0;
                    dmem_data_in3 = 8'd0;
                end
                2'b01: begin
                    dmem_wren0 = 1'b0;
                    dmem_wren1 = dmem_write_enable;
                    dmem_wren2 = 1'b0;
                    dmem_wren3 = 1'b0;
                    dmem_data_in0 = 8'd0;
                    dmem_data_in1 = dmem_din0;
                    dmem_data_in2 = 8'd0;
                    dmem_data_in3 = 8'd0;
                end
                2'b10: begin
                    dmem_wren0 = 1'b0;
                    dmem_wren1 = 1'b0;
                    dmem_wren2 = dmem_write_enable;
                    dmem_wren3 = 1'b0;
                    dmem_data_in0 = 8'd0;
                    dmem_data_in1 = 8'd0;
                    dmem_data_in2 = dmem_din0;
                    dmem_data_in3 = 8'd0;
                end
                2'b11: begin
                    dmem_wren0 = 1'b0;
                    dmem_wren1 = 1'b0;
                    dmem_wren2 = 1'b0;
                    dmem_wren3 = dmem_write_enable;
                    dmem_data_in0 = 8'd0;
                    dmem_data_in1 = 8'd0;
                    dmem_data_in2 = 8'd0;
                    dmem_data_in3 = dmem_din0;
                end
                default: begin
                    dmem_wren0 = 1'b0;
                    dmem_wren1 = 1'b0;
                    dmem_wren2 = 1'b0;
                    dmem_wren3 = 1'b0;
                    dmem_data_in0 = 8'd0;
                    dmem_data_in1 = 8'd0;
                    dmem_data_in2 = 8'd0;
                    dmem_data_in3 = 8'd0;
                end
            endcase
        end
    end

    // Existing PWM LED register
    always_ff @(posedge clk) begin
        if (dmem_wren && is_leds) begin
            if (funct3[1]) begin
                leds <= dmem_data_in;
            end
            else if (funct3[0]) begin
                if (dmem_address[1])
                    leds[31:16] <= dmem_data_in[15:0];
                else
                    leds[15:0] <= dmem_data_in[15:0];
            end
            else begin
                case (dmem_address[1:0])
                    2'b00: leds[7:0] <= dmem_data_in[7:0];
                    2'b01: leds[15:8] <= dmem_data_in[7:0];
                    2'b10: leds[23:16] <= dmem_data_in[7:0];
                    2'b11: leds[31:24] <= dmem_data_in[7:0];
                endcase
            end
        end
    end

    // Game of Life cell writes and refresh pulse
    integer cell_index;

    always_ff @(posedge clk) begin
        display_refresh <= 1'b0;

        if (dmem_wren && is_cells) begin
            if (funct3[1]) begin
                // Word write: four consecutive cells
                for (cell_index = 0; cell_index < 4; cell_index = cell_index + 1)
                    cell_registers[dmem_address[5:0] + cell_index] <=
                        dmem_data_in[cell_index * 8];
            end
            else if (funct3[0]) begin
                // Halfword write: two consecutive cells
                for (cell_index = 0; cell_index < 2; cell_index = cell_index + 1)
                    cell_registers[dmem_address[5:0] + cell_index] <=
                        dmem_data_in[cell_index * 8];
            end
            else begin
                // Byte write: one cell
                cell_registers[dmem_address[5:0]] <= dmem_data_in[0];
            end
        end

        if (dmem_wren && is_refresh)
            display_refresh <= 1'b1;
    end

    assign cells = cell_registers;

    // PWM control
    always_ff @(posedge clk)
        pwm_counter <= pwm_counter + 1'b1;

    assign led = ~(pwm_counter < leds[31:24]);
    assign red = ~(pwm_counter < leds[23:16]);
    assign green = ~(pwm_counter < leds[15:8]);
    assign blue = ~(pwm_counter < leds[7:0]);

    // Millisecond timer
    always_ff @(posedge clk) begin
        if (millis_counter == TICKS_PER_MILLISECOND - 1) begin
            millis_counter <= '0;
            millis <= millis + 1'b1;
        end
        else begin
            millis_counter <= millis_counter + 1'b1;
        end
    end

    // Microsecond timer
    always_ff @(posedge clk) begin
        if (micros_counter == TICKS_PER_MICROSECOND - 1) begin
            micros_counter <= '0;
            micros <= micros + 1'b1;
        end
        else begin
            micros_counter <= micros_counter + 1'b1;
        end
    end

endmodule


module memory_array #(
    parameter INIT_FILE = ""
)(
    input logic clk,
    input logic write_enable,
    input logic [9:0] address,
    input logic [7:0] data_in,
    output logic [7:0] data_out
);

    logic [7:0] memory [0:1023];

    integer i;

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, memory);
        end
        else begin
            for (i = 0; i < 1024; i = i + 1)
                memory[i] = 8'd0;
        end
    end

    always_ff @(posedge clk) begin
        if (write_enable)
            memory[address] <= data_in;
        else
            data_out <= memory[address];
    end

endmodule
