module ecc_memory_controller (

    input wire clk,
    input wire reset,

    input wire write_en,
    input wire read_en,

    input wire [3:0] address,
    input wire [3:0] write_data,

    output reg [3:0] read_data,

    output reg error_detected,
    output reg error_corrected,

    output reg valid

);

    // Memory stores 7-bit ECC encoded data
    reg [6:0] memory [0:15];

    wire [6:0] encoded_data;

    wire [3:0] decoded_data;
    wire [2:0] syndrome;

    wire dec_error_detected;
    wire dec_error_corrected;

    // ECC Encoder
    ecc_encoder encoder (
        .data_in(write_data),
        .codeword(encoded_data)
    );

    // ECC Decoder
    ecc_decoder decoder (
        .codeword_in(memory[address]),
        .data_out(decoded_data),
        .error_detected(dec_error_detected),
        .error_corrected(dec_error_corrected),
        .syndrome(syndrome)
    );

    // Memory control logic
    always @(posedge clk or posedge reset) begin

        if (reset) begin

            read_data <= 4'b0000;
            error_detected <= 1'b0;
            error_corrected <= 1'b0;
            valid <= 1'b0;

        end

        else begin

            valid <= 1'b0;

            if (write_en && !read_en) begin

                memory[address] <= encoded_data;

                error_detected <= 1'b0;
                error_corrected <= 1'b0;

            end

            else if (read_en && !write_en) begin

                read_data <= decoded_data;

                error_detected <= dec_error_detected;
                error_corrected <= dec_error_corrected;

                valid <= 1'b1;

            end

        end

    end

endmodule
