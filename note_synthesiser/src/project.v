`default_nettype none

module note_synthesiser(
    input  wire       CLK,  // 100 kHz
    input  wire       ENABLE,
    input  wire [6:0] note_selection,
    output wire       OUT
);

    wire [3:0] octave;
    wire [3:0] semitone;

    reg  [31:0] base_increment;
    reg  [31:0] phase;
    wire [31:0] increment;

    assign octave   = note_selection / 7'd12;
    assign semitone = note_selection % 7'd12;

    // Lookup table for reference octave
    // Calculated for CLK = 100,000 Hz

    always @(*) begin
        case (semitone)
            4'd0:  base_increment = 32'd351148; // C
            4'd1:  base_increment = 32'd372028; // C#
            4'd2:  base_increment = 32'd394150; // D
            4'd3:  base_increment = 32'd417588; // D#
            4'd4:  base_increment = 32'd442419; // E
            4'd5:  base_increment = 32'd468726; // F
            4'd6:  base_increment = 32'd496598; // F#
            4'd7:  base_increment = 32'd526127; // G
            4'd8:  base_increment = 32'd557413; // G#
            4'd9:  base_increment = 32'd590558; // A
            4'd10: base_increment = 32'd625674; // A#
            4'd11: base_increment = 32'd662879; // B

            default: base_increment = 32'd0;
        endcase
    end

    // Double the frequency for each successive octave
    assign increment = base_increment << octave;

    // Phase accumulator
    always @(posedge CLK) begin
        if (!ENABLE)
            phase <= 32'd0;
        else
            phase <= phase + increment;
    end

    // Square wave output
    assign OUT = ENABLE & phase[31];

endmodule