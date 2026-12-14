`timescale 1ns / 1ps

module axis_tlast_gen #(
    parameter integer BATCH_SIZE = 1024
)(
    input  wire        aclk,
    input  wire        aresetn,

    // Slave AXI-Stream (connects to myproject_0/layer7_out, 16-bit)
    input  wire [15:0] s_axis_tdata,
    input  wire        s_axis_tvalid,
    output wire        s_axis_tready,

    // Master AXI-Stream (connects to axi_dma_0/S_AXIS_S2MM, 32-bit)
    output wire [31:0] m_axis_tdata,
    output wire        m_axis_tvalid,
    input  wire        m_axis_tready,
    output wire        m_axis_tlast
);

    reg [15:0] count;

    // Pass-through handshake and zero-extend 16-bit output to 32-bit
    assign m_axis_tdata  = {16'b0, s_axis_tdata};
    assign m_axis_tvalid = s_axis_tvalid;
    assign s_axis_tready = m_axis_tready;

    // Assert TLAST on the last sample of each batch (e.g., index 255 for BATCH_SIZE=256)
    assign m_axis_tlast  = (count == BATCH_SIZE - 1);

    always @(posedge aclk) begin
        if (!aresetn) begin
            count <= 16'd0;
        end else if (s_axis_tvalid && m_axis_tready) begin
            if (count == BATCH_SIZE - 1)
                count <= 16'd0;
            else
                count <= count + 16'd1;
        end
    end

endmodule