`timescale 1ns/1ps

module tb_ecc_memory_controller;

reg clk;
reg reset;
reg write_en;
reg read_en;

reg [3:0] address;
reg [3:0] write_data;

wire [3:0] read_data;
wire error_detected;
wire error_corrected;
wire valid;

integer pass_count = 0;
integer fail_count = 0;

// DUT: Design Under Test
ecc_memory_controller dut (
    .clk(clk),
    .reset(reset),
    .write_en(write_en),
    .read_en(read_en),
    .address(address),
    .write_data(write_data),
    .read_data(read_data),
    .error_detected(error_detected),
    .error_corrected(error_corrected),
    .valid(valid)
);

// Clock generation
always #5 clk = ~clk;


// Write task
task write_memory(input [3:0] addr, input [3:0] data);
begin
    @(negedge clk);

    address = addr;
    write_data = data;
    write_en = 1;
    read_en = 0;

    @(posedge clk);
    #1;

    $display("");
    $display("WRITE OPERATION");
    $display("Address       = %04b (%0d)", addr, addr);
    $display("Input Data    = %04b (%0d)", data, data);
    $display("Encoded Data  = %07b", dut.memory[addr]);

    write_en = 0;
end
endtask


// Error injection task
task inject_error(input [3:0] addr, input integer bit_position);
begin
    $display("");
    $display("----- ERROR INJECTION -----");

    $display("Address             = %04b", addr);
    $display("Codeword Before     = %07b", dut.memory[addr]);

    dut.memory[addr][bit_position] =
        ~dut.memory[addr][bit_position];

    #1;

    $display("Changed Bit Index   = %0d", bit_position);
    $display("Codeword After      = %07b", dut.memory[addr]);
    $display("ERROR INJECTED SUCCESSFULLY");
    $display("---------------------------");
end
endtask


// Read task
task read_memory(input [3:0] addr);
begin
    @(negedge clk);

    address = addr;
    read_en = 1;
    write_en = 0;

    @(posedge clk);
    #1;

    $display("");
    $display("READ OPERATION");
    $display("Address            = %04b", addr);
    $display("Corrupted Codeword = %07b", dut.memory[addr]);
    $display("Syndrome           = %03b", dut.decoder.syndrome);
    $display("Corrected Codeword = %07b", dut.decoder.corrected_code);
    $display("Error Detected     = %b", error_detected);
    $display("Error Corrected    = %b", error_corrected);
    $display("Final Output       = %04b (%0d)", read_data, read_data);

    read_en = 0;
end
endtask


// Check task
task check_result(
    input [3:0] expected_data,
    input expected_error,
    input expected_corrected
);
begin
    if ((read_data === expected_data) &&
        (error_detected === expected_error) &&
        (error_corrected === expected_corrected)) begin

        pass_count = pass_count + 1;

        $display("RESULT: PASS");
    end
    else begin

        fail_count = fail_count + 1;

        $display("RESULT: FAIL");
        $display("Expected Data       = %04b", expected_data);
        $display("Actual Data         = %04b", read_data);
        $display("Expected Error      = %b", expected_error);
        $display("Actual Error        = %b", error_detected);
        $display("Expected Corrected  = %b", expected_corrected);
        $display("Actual Corrected    = %b", error_corrected);
    end

    $display("PASS COUNT = %0d", pass_count);
    $display("FAIL COUNT = %0d", fail_count);
end
endtask


// Main test sequence
initial begin

    clk = 0;
    reset = 1;
    write_en = 0;
    read_en = 0;
    address = 0;
    write_data = 0;

    #12;
    reset = 0;

    $display("");
    $display("==================================");
    $display(" ECC MEMORY CONTROLLER TESTBENCH");
    $display("==================================");


    // TEST 1: Normal operation
    $display("");
    $display("TEST 1: NORMAL DATA");

    write_memory(4'd0, 4'd5);
    read_memory(4'd0);
    check_result(4'd5, 0, 0);


    // TEST 2: Single-bit error at bit index 2
    $display("");
    $display("TEST 2: SINGLE BIT ERROR");

    write_memory(4'd1, 4'd13);

    inject_error(4'd1, 2);

    read_memory(4'd1);
    check_result(4'd13, 1, 1);


    // TEST 3: Single-bit error at bit index 6
    $display("");
    $display("TEST 3: DIFFERENT BIT ERROR");

    write_memory(4'd2, 4'd9);

    inject_error(4'd2, 6);

    read_memory(4'd2);
    check_result(4'd9, 1, 1);


    // TEST 4: Normal operation
    $display("");
    $display("TEST 4: NORMAL DATA");

    write_memory(4'd3, 4'd6);
    read_memory(4'd3);
    check_result(4'd6, 0, 0);


    // TEST 5: All ones
    $display("");
    $display("TEST 5: ALL ONES");

    write_memory(4'd4, 4'd15);
    read_memory(4'd4);
    check_result(4'd15, 0, 0);


    // Final summary
    $display("");
    $display("==================================");
    $display("          FINAL SUMMARY");
    $display("==================================");

    $display("TOTAL TESTS = %0d", pass_count + fail_count);
    $display("PASS COUNT  = %0d", pass_count);
    $display("FAIL COUNT  = %0d", fail_count);

    if (fail_count == 0)
        $display("ALL TESTS PASSED");
    else
        $display("SOME TESTS FAILED");

    $display("==================================");

    #20;
    $finish;

end

endmodule

 
