// binary to BCD converter using double-dabble algorithm

module bin2bcd (
    input  wire        CLK,
    input  wire        RSTb,
    input  wire [15:0] DATAIN,
    input  wire        DATAIN_VALID,
    output reg  [19:0] DATAOUT,
    output reg         DATAOUT_VALID
);

    reg [15:0] bin;
    reg [19:0] bcd;
    reg [4:0]  cnt;     // counts 16 iterations
    reg        busy;

    always @(posedge CLK or negedge RSTb) begin
        if (!RSTb) begin
            bin          <= 0;
            bcd          <= 0;
            DATAOUT      <= 0;
            DATAOUT_VALID<= 0;
            cnt          <= 0;
            busy         <= 0;
        end else begin
            DATAOUT_VALID <= 0;

            if (!busy) begin
                if (DATAIN_VALID) begin
                    bin  <= DATAIN;
                    bcd  <= 0;
                    cnt  <= 0;
                    busy <= 1;
                    bcd <= {bcd[18:0], bin[15]};
                end
            end else begin
                // one double-dabble step
                if (bcd[ 3: 0] >= 5) bcd[ 3: 0] <= bcd[ 3: 0] + 3;
                if (bcd[ 7: 4] >= 5) bcd[ 7: 4] <= bcd[ 7: 4] + 3;
                if (bcd[11: 8] >= 5) bcd[11: 8] <= bcd[11: 8] + 3;
                if (bcd[15:12] >= 5) bcd[15:12] <= bcd[15:12] + 3;
                if (bcd[19:16] >= 5) bcd[19:16] <= bcd[19:16] + 3;
                bcd <= {bcd[18:0], bin[15]};
                bin <= bin << 1;

                cnt <= cnt + 1;
                if (cnt == 15) begin
                    DATAOUT       <= bcd;
                    DATAOUT_VALID <= 1;
                    busy          <= 0;
                end
            end
        end
    end

endmodule