-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2023 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2023.2 (win64) Build 4029153 Fri Oct 13 20:14:34 MDT 2023
-- Date        : Mon Dec 14 21:58:04 2026
-- Host        : Fanxuan running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode synth_stub
--               c:/Users/User/Downloads/EmbeddedSystem_FinalReport/hls_nids/nids_system_opt/nids_system_opt.gen/sources_1/bd/design_1/ip/design_1_myproject_0_0/design_1_myproject_0_0_stub.vhdl
-- Design      : design_1_myproject_0_0
-- Purpose     : Stub declaration of top-level module interface
-- Device      : xc7z020clg400-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity design_1_myproject_0_0 is
  Port ( 
    input_1_TVALID : in STD_LOGIC;
    input_1_TREADY : out STD_LOGIC;
    input_1_TDATA : in STD_LOGIC_VECTOR ( 223 downto 0 );
    layer7_out_TVALID : out STD_LOGIC;
    layer7_out_TREADY : in STD_LOGIC;
    layer7_out_TDATA : out STD_LOGIC_VECTOR ( 15 downto 0 );
    ap_clk : in STD_LOGIC;
    ap_rst_n : in STD_LOGIC;
    ap_start : in STD_LOGIC;
    ap_done : out STD_LOGIC;
    ap_ready : out STD_LOGIC;
    ap_idle : out STD_LOGIC
  );

end design_1_myproject_0_0;

architecture stub of design_1_myproject_0_0 is
attribute syn_black_box : boolean;
attribute black_box_pad_pin : string;
attribute syn_black_box of stub : architecture is true;
attribute black_box_pad_pin of stub : architecture is "input_1_TVALID,input_1_TREADY,input_1_TDATA[223:0],layer7_out_TVALID,layer7_out_TREADY,layer7_out_TDATA[15:0],ap_clk,ap_rst_n,ap_start,ap_done,ap_ready,ap_idle";
attribute X_CORE_INFO : string;
attribute X_CORE_INFO of stub : architecture is "myproject,Vivado 2023.2";
begin
end;
