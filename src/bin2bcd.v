// Binary -> BCD converter (double dabble), 16 bit in, 5 BCD digits out.

module bin2bcd(
    input  wire [15:0] bin,
    output reg  [19:0] bcd
);

    integer i;

    always @(bin) begin
        bcd = 20'd0;                                    //initialize bcd to zero.
        for (i = 0; i < 16; i = i + 1) begin
            bcd = {bcd[18:0], bin[15-i]};               //concatenation
            if (i < 15) begin
                //if a hex digit of 'bcd' is more than 4, add 3 to it.                          
                if (bcd[ 3: 0] > 4) bcd[ 3: 0] = bcd[ 3: 0] + 4'd3;
                if (bcd[ 7: 4] > 4) bcd[ 7: 4] = bcd[ 7: 4] + 4'd3;
                if (bcd[11: 8] > 4) bcd[11: 8] = bcd[11: 8] + 4'd3;
                if (bcd[15:12] > 4) bcd[15:12] = bcd[15:12] + 4'd3;
                if (bcd[19:16] > 4) bcd[19:16] = bcd[19:16] + 4'd3;
            end
        end
    end

endmodule