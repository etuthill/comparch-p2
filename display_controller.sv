module display_controller (
    input  logic clk,
    input  logic reset,
    input  logic [63:0] cells,
    input  logic display_refresh,
    output logic serial_in,
    output logic transmit,
    input  logic shift
);

    typedef enum logic [2:0] {
        IDLE,
        LOAD_PIXEL,
        SEND_PIXEL,
        WAIT_BIT,
        NEXT_PIXEL,
        FRAME_END_WAIT,
        RESET_WAIT
    } state_t;

    state_t state;

    logic [63:0] display_cells;
    logic [23:0] pixel_data;
    logic [23:0] rainbow_color;
    logic [5:0] pixel_index;
    logic [4:0] bit_index;
    logic [31:0] wait_counter;

    localparam logic [31:0] RESET_CYCLES = 12000;

    function automatic logic [23:0] rainbow(input logic [5:0] index);
        case (index[5:3])
            3'd0: rainbow = 24'h140009; // Pink
            3'd1: rainbow = 24'h140000; // Red
            3'd2: rainbow = 24'h140600; // Orange
            3'd3: rainbow = 24'h121400; // Yellow
            3'd4: rainbow = 24'h001400; // Green
            3'd5: rainbow = 24'h001414; // Teal
            3'd6: rainbow = 24'h000014; // Blue
            3'd7: rainbow = 24'h070014; // Purple
            default: rainbow = 24'h000000;
        endcase
    endfunction

    always_comb begin
        rainbow_color = rainbow(pixel_index);
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            display_cells <= 64'd0;
            pixel_data <= 24'd0;
            pixel_index <= 6'd0;
            bit_index <= 5'd0;
            serial_in <= 1'b0;
            transmit <= 1'b0;
            wait_counter <= 32'd0;
        end else begin
            case (state)

                IDLE: begin
                    transmit <= 1'b0;

                    if (display_refresh) begin
                        display_cells <= cells;
                        pixel_index <= 6'd0;
                        state <= LOAD_PIXEL;
                    end
                end

                LOAD_PIXEL: begin
                    if (display_cells[pixel_index]) begin
                        pixel_data <= {
                            rainbow_color[15:8],
                            rainbow_color[23:16],
                            rainbow_color[7:0]
                        };
                    end else begin
                        pixel_data <= 24'd0;
                    end

                    bit_index <= 5'd0;
                    state <= SEND_PIXEL;
                end

                SEND_PIXEL: begin
                    serial_in <= pixel_data[23 - bit_index];
                    transmit <= 1'b1;
                    state <= WAIT_BIT;
                end

                WAIT_BIT: begin
                    if (shift) begin
                        if (bit_index == 5'd23) begin
                            if (pixel_index == 6'd63) begin
                                wait_counter <= 32'd0;
                                state <= FRAME_END_WAIT;
                            end else begin
                                state <= NEXT_PIXEL;
                            end
                        end else begin
                            bit_index <= bit_index + 1'b1;
                            state <= SEND_PIXEL;
                        end
                    end
                end

                NEXT_PIXEL: begin
                    pixel_index <= pixel_index + 1'b1;
                    state <= LOAD_PIXEL;
                end

                FRAME_END_WAIT: begin
                    if (wait_counter == 32'd13) begin
                        transmit <= 1'b0;
                        wait_counter <= 32'd0;
                        state <= RESET_WAIT;
                    end else begin
                        wait_counter <= wait_counter + 1'b1;
                    end
                end

                RESET_WAIT: begin
                    transmit <= 1'b0;

                    if (wait_counter >= RESET_CYCLES) begin
                        state <= IDLE;
                    end else begin
                        wait_counter <= wait_counter + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    transmit <= 1'b0;
                end

            endcase
        end
    end

endmodule