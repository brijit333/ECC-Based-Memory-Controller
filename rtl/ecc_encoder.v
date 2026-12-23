
module ecc_encoder (
    input  wire [3:0] data_in,
    output reg  [6:0] codeword
);

    always @(*) begin

        // Data bits
        codeword[2] = data_in[0];
        codeword[4] = data_in[1];
        codeword[5] = data_in[2];
        codeword[6] = data_in[3];

        // Even parity bits
        codeword[0] = data_in[0] ^ data_in[1] ^ data_in[3];

        codeword[1] = data_in[0] ^ data_in[2] ^ data_in[3];

        codeword[3] = data_in[1] ^ data_in[2] ^ data_in[3];

    end

endmodule
