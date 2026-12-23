module ecc_decoder (
    input  wire [6:0] codeword_in,
    output reg  [3:0] data_out,
    output reg        error_detected,
    output reg        error_corrected,
    output reg  [2:0] syndrome
);

    reg [6:0] corrected_code;

    always @(*) begin

        corrected_code = codeword_in;

        // Calculate syndrome
        syndrome[0] = codeword_in[0] ^
                      codeword_in[2] ^
                      codeword_in[4] ^
                      codeword_in[6];

        syndrome[1] = codeword_in[1] ^
                      codeword_in[2] ^
                      codeword_in[5] ^
                      codeword_in[6];

        syndrome[2] = codeword_in[3] ^
                      codeword_in[4] ^
                      codeword_in[5] ^
                      codeword_in[6];

        error_detected = (syndrome != 3'b000);
        error_corrected = 1'b0;

        // Correct single-bit error
        if (syndrome != 3'b000) begin
            corrected_code[syndrome - 1'b1] =
                ~corrected_code[syndrome - 1'b1];

            error_corrected = 1'b1;
        end

        // Extract original data
        data_out[0] = corrected_code[2];
        data_out[1] = corrected_code[4];
        data_out[2] = corrected_code[5];
        data_out[3] = corrected_code[6];

    end

endmodule
