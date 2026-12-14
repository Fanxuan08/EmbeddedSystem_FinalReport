// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2023 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2023.2 (win64) Build 4029153 Fri Oct 13 20:14:34 MDT 2023
// Date        : Mon Dec 14 21:58:04 2026
// Host        : Fanxuan running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode synth_stub
//               c:/Users/User/Downloads/EmbeddedSystem_FinalReport/hls_nids/nids_system_opt/nids_system_opt.gen/sources_1/bd/design_1/ip/design_1_myproject_0_0/design_1_myproject_0_0_stub.v
// Design      : design_1_myproject_0_0
// Purpose     : Stub declaration of top-level module interface
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------

// This empty module with port declaration file causes synthesis tools to infer a black box for IP.
// The synthesis directives are for Synopsys Synplify support to prevent IO buffer insertion.
// Please paste the declaration into a Verilog source file or add the file as an additional source.
(* X_CORE_INFO = "myproject,Vivado 2023.2" *)
module design_1_myproject_0_0(input_1_TVALID, input_1_TREADY, 
  input_1_TDATA, layer7_out_TVALID, layer7_out_TREADY, layer7_out_TDATA, ap_clk, ap_rst_n, 
  ap_start, ap_done, ap_ready, ap_idle)
/* synthesis syn_black_box black_box_pad_pin="input_1_TVALID,input_1_TREADY,input_1_TDATA[223:0],layer7_out_TVALID,layer7_out_TREADY,layer7_out_TDATA[15:0],ap_rst_n,ap_start,ap_done,ap_ready,ap_idle" */
/* synthesis syn_force_seq_prim="ap_clk" */;
  input input_1_TVALID;
  output input_1_TREADY;
  input [223:0]input_1_TDATA;
  output layer7_out_TVALID;
  input layer7_out_TREADY;
  output [15:0]layer7_out_TDATA;
  input ap_clk /* synthesis syn_isclock = 1 */;
  input ap_rst_n;
  input ap_start;
  output ap_done;
  output ap_ready;
  output ap_idle;
endmodule
