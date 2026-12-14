module top (
    input  logic clk,
    input  logic BOOT,
    input  logic SW,
    output logic LED,
    output logic RGB_R,
    output logic RGB_G,
    output logic RGB_B,
    output logic _48b
);

    logic reset;

    logic [63:0] cells;
    logic display_refresh;

    logic [63:0] display_cells;
    logic [23:0] pixel_data;
    logic [5:0] pixel_index;
    logic [4:0] bit_index;

    logic serial_in;
    logic transmit;
    logic shift;
    logic ws2812b_out;

    assign reset = ~BOOT;


    cpu #(
        .IMEM_INIT_FILE_PREFIX("program")
    ) cpu_inst (
        .clk(clk),
        .reset(reset),

        .pc_debug(),
        .instr_debug(),
        .state_debug(),

        .led(LED),
        .red(RGB_R),
        .green(RGB_G),
        .blue(RGB_B),

        .cells(cells),
        .display_refresh(display_refresh)
    );


    display_controller display_inst (
        .clk(clk),
        .reset(reset),
        .cells(cells),
        .display_refresh(display_refresh),
        .serial_in(serial_in),
        .transmit(transmit),
        .shift(shift)
    );


    ws2812b led_driver (
        .clk(clk),
        .serial_in(serial_in),
        .transmit(transmit),
        .shift(shift),
        .ws2812b_out(ws2812b_out)
    );

    assign _48b = ws2812b_out;

endmodule
