// tb from rx to 7seg

`timescale 1ns/1ns

module rx_calc_display_testbench;

parameter ck_period      = 20;
parameter ck_half_period = ck_period / 2;
parameter ck_hold        = 1;   // data hold time

    reg Master_clock, Master_resetB;
    reg [7:0] RX_DATA_sig;
    reg RX_VALID_sig;

    integer test_num;           // test index

    wire [15:0] RESULT_sig;
    wire RESULT_READY_sig, ERROR_sig;

    wire [19:0] bcd_sig;        // result as 5 BCD digits
    wire [6:0]  HEX0_sig, HEX1_sig, HEX2_sig, HEX3_sig, HEX4_sig;


calculator DUT(
    .CLK(Master_clock),
    .RSTb(Master_resetB),
    .RX_DATA(RX_DATA_sig),
    .RX_VALID(RX_VALID_sig),
    .RESULT(RESULT_sig),
    .RESULT_READY(RESULT_READY_sig),
    .ERROR(ERROR_sig)
    );

// Binary -> BCD
bin2bcd U_B2B(
    .bin(RESULT_sig),
    .bcd(bcd_sig)
    );

// BCD digit -> 7 segments: HEX0 = units ... HEX4 = ten-thousands
bcd_to_7seg U_H0(.bcd(bcd_sig[ 3: 0]), .seg(HEX0_sig));
bcd_to_7seg U_H1(.bcd(bcd_sig[ 7: 4]), .seg(HEX1_sig));
bcd_to_7seg U_H2(.bcd(bcd_sig[11: 8]), .seg(HEX2_sig));
bcd_to_7seg U_H3(.bcd(bcd_sig[15:12]), .seg(HEX3_sig));
bcd_to_7seg U_H4(.bcd(bcd_sig[19:16]), .seg(HEX4_sig));

// Time 0 values
    initial
    begin
        Master_clock  = 0;
        Master_resetB = 1;
        RX_DATA_sig   = 8'h00;
        RX_VALID_sig  = 0;
        test_num      = 0;
    end

// Main test vectors
// execute a: "run -all" command in QuestaSim
    initial
    begin
        Sleep(2);
        issue_RESET;

        // Test 1: 123 + 456 = 579
        send_expression("123+456=");

        // Test 2: 9999 + 9999 = 19998
        send_expression("9999+9999=");

        // Test 3: 100 - 99 = 1
        send_expression("100-99=");

        // Test 4: 500 - 200 = 300
        send_expression("500-200=");

        // Test 5: 5 - 9 = ERROR (negative result)
        send_expression("5-9=");

        // Test 6: missing second operand
        send_expression("12+=");

        // Test 7: more than 4 digits
        send_expression("12345+1=");

        Sleep(4);
        $stop();
    end


// Clock generator: free running
    initial
    begin
        #(ck_period-ck_hold)    Master_clock <= ~Master_clock;
        forever
            #ck_half_period     Master_clock <= ~Master_clock;
    end

// Utility tasks
task Sleep;
input [31:0] waittime;
begin
    repeat(waittime)
        #ck_period;
end
endtask // Sleep

task issue_RESET;
begin
    #ck_period Master_resetB = 0;
    #ck_period;
    #ck_period;
    #ck_period;
    #ck_period Master_resetB = 1;
    #ck_period;
end
endtask // issue_RESET

// Send one ASCII character: RX_VALID high for exactly one clock period
task send_byte;
input [7:0] data;
begin
    @(negedge Master_clock);
    RX_DATA_sig  = data;
    RX_VALID_sig = 1'b1;
    @(negedge Master_clock);
    RX_VALID_sig = 1'b0;
    RX_DATA_sig  = 8'h00;
end
endtask // send_byte

// Send an entire expression (string, max 10 chars).
task send_expression;
input [79:0] expression;
integer i;
begin
    test_num = test_num + 1;
    for (i = 9; i >= 0; i = i - 1)
        if (expression[i*8 +: 8] != 8'h00)
            send_byte(expression[i*8 +: 8]);
    Sleep(4);   // time for the DUT to compute
end
endtask // send_expression

endmodule