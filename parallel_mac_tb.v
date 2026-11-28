`timescale 1ns/1ps
module parallel_mac_tb;
    reg [31:0] inputs;
    reg [31:0] weights;
    wire signed [31:0] mac_result;

    parallel_mac #(.LANES(4)) DUT (
        .inputs(inputs), .weights(weights), .mac_result(mac_result)
    );

    initial begin
        $display("===== NeuroForge MAC Testing Started =====");
        inputs  = {8'd5, 8'd4, 8'd3, 8'd2};
        weights = {8'd4, 8'd3, 8'd2, 8'd1};
        #10;
        $display("Test 1: Result=%0d Expected=40", mac_result);
        if (mac_result !== 40) $display("FAIL: Test 1"); else $display("PASS: Test 1");

        inputs  = {8'd10, 8'd10, 8'd10, 8'd10};
        weights = {8'd2, 8'd2, 8'd2, 8'd2};
        #10;
        $display("Test 2: Result=%0d Expected=80", mac_result);
        if (mac_result !== 80) $display("FAIL: Test 2"); else $display("PASS: Test 2");

        // Signed test: (-2*3) + (3*2) + (-4*1) + (5*(-2)) = -14
        inputs  = {8'd5, 8'hFC, 8'd3, 8'hFE};
        weights = {8'hFE, 8'd1, 8'd2, 8'd3};
        #10;
        $display("Test 3: Result=%0d Expected=-14", mac_result);
        if (mac_result !== -14) $display("FAIL: Test 3"); else $display("PASS: Test 3");

        $display("===== Testing Completed =====");
        $finish;
    end
endmodule
