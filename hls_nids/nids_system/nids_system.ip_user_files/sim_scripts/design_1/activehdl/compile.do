transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

vlib work
vlib activehdl/xilinx_vip
vlib activehdl/xpm
vlib activehdl/axi_infrastructure_v1_1_0
vlib activehdl/axi_vip_v1_1_15
vlib activehdl/processing_system7_vip_v1_0_17
vlib activehdl/xil_defaultlib
vlib activehdl/lib_pkg_v1_0_3
vlib activehdl/fifo_generator_v13_2_9
vlib activehdl/lib_fifo_v1_0_18
vlib activehdl/lib_srl_fifo_v1_0_3
vlib activehdl/lib_cdc_v1_0_2
vlib activehdl/axi_datamover_v5_1_31
vlib activehdl/axi_sg_v4_1_17
vlib activehdl/axi_dma_v7_1_30
vlib activehdl/xlconstant_v1_1_8
vlib activehdl/proc_sys_reset_v5_0_14
vlib activehdl/generic_baseblocks_v2_1_1
vlib activehdl/axi_register_slice_v2_1_29
vlib activehdl/axi_data_fifo_v2_1_28
vlib activehdl/axi_crossbar_v2_1_30
vlib activehdl/axis_infrastructure_v1_1_1
vlib activehdl/axis_register_slice_v1_1_29
vlib activehdl/axis_dwidth_converter_v1_1_28
vlib activehdl/axis_subset_converter_v1_1_29
vlib activehdl/axi_protocol_converter_v2_1_29
vlib activehdl/axi_clock_converter_v2_1_28
vlib activehdl/blk_mem_gen_v8_4_7
vlib activehdl/axi_dwidth_converter_v2_1_29

vmap xilinx_vip activehdl/xilinx_vip
vmap xpm activehdl/xpm
vmap axi_infrastructure_v1_1_0 activehdl/axi_infrastructure_v1_1_0
vmap axi_vip_v1_1_15 activehdl/axi_vip_v1_1_15
vmap processing_system7_vip_v1_0_17 activehdl/processing_system7_vip_v1_0_17
vmap xil_defaultlib activehdl/xil_defaultlib
vmap lib_pkg_v1_0_3 activehdl/lib_pkg_v1_0_3
vmap fifo_generator_v13_2_9 activehdl/fifo_generator_v13_2_9
vmap lib_fifo_v1_0_18 activehdl/lib_fifo_v1_0_18
vmap lib_srl_fifo_v1_0_3 activehdl/lib_srl_fifo_v1_0_3
vmap lib_cdc_v1_0_2 activehdl/lib_cdc_v1_0_2
vmap axi_datamover_v5_1_31 activehdl/axi_datamover_v5_1_31
vmap axi_sg_v4_1_17 activehdl/axi_sg_v4_1_17
vmap axi_dma_v7_1_30 activehdl/axi_dma_v7_1_30
vmap xlconstant_v1_1_8 activehdl/xlconstant_v1_1_8
vmap proc_sys_reset_v5_0_14 activehdl/proc_sys_reset_v5_0_14
vmap generic_baseblocks_v2_1_1 activehdl/generic_baseblocks_v2_1_1
vmap axi_register_slice_v2_1_29 activehdl/axi_register_slice_v2_1_29
vmap axi_data_fifo_v2_1_28 activehdl/axi_data_fifo_v2_1_28
vmap axi_crossbar_v2_1_30 activehdl/axi_crossbar_v2_1_30
vmap axis_infrastructure_v1_1_1 activehdl/axis_infrastructure_v1_1_1
vmap axis_register_slice_v1_1_29 activehdl/axis_register_slice_v1_1_29
vmap axis_dwidth_converter_v1_1_28 activehdl/axis_dwidth_converter_v1_1_28
vmap axis_subset_converter_v1_1_29 activehdl/axis_subset_converter_v1_1_29
vmap axi_protocol_converter_v2_1_29 activehdl/axi_protocol_converter_v2_1_29
vmap axi_clock_converter_v2_1_28 activehdl/axi_clock_converter_v2_1_28
vmap blk_mem_gen_v8_4_7 activehdl/blk_mem_gen_v8_4_7
vmap axi_dwidth_converter_v2_1_29 activehdl/axi_dwidth_converter_v2_1_29

vlog -work xilinx_vip  -sv2k12 "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi4stream_vip_axi4streampc.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi_vip_axi4pc.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/xil_common_vip_pkg.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi4stream_vip_pkg.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi_vip_pkg.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi4stream_vip_if.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/axi_vip_if.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/clk_vip_if.sv" \
"C:/Xilinx/Vivado/2023.2/data/xilinx_vip/hdl/rst_vip_if.sv" \

vlog -work xpm  -sv2k12 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"C:/Xilinx/Vivado/2023.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
"C:/Xilinx/Vivado/2023.2/data/ip/xpm/xpm_fifo/hdl/xpm_fifo.sv" \
"C:/Xilinx/Vivado/2023.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \

vcom -work xpm -93  \
"C:/Xilinx/Vivado/2023.2/data/ip/xpm/xpm_VCOMP.vhd" \

vlog -work axi_infrastructure_v1_1_0  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl/axi_infrastructure_v1_1_vl_rfs.v" \

vlog -work axi_vip_v1_1_15  -sv2k12 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5753/hdl/axi_vip_v1_1_vl_rfs.sv" \

vlog -work processing_system7_vip_v1_0_17  -sv2k12 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl/processing_system7_vip_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_processing_system7_0_0/sim/design_1_processing_system7_0_0.v" \

vcom -work lib_pkg_v1_0_3 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/56d9/hdl/lib_pkg_v1_0_rfs.vhd" \

vlog -work fifo_generator_v13_2_9  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ac72/simulation/fifo_generator_vlog_beh.v" \

vcom -work fifo_generator_v13_2_9 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ac72/hdl/fifo_generator_v13_2_rfs.vhd" \

vlog -work fifo_generator_v13_2_9  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ac72/hdl/fifo_generator_v13_2_rfs.v" \

vcom -work lib_fifo_v1_0_18 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/1531/hdl/lib_fifo_v1_0_rfs.vhd" \

vcom -work lib_srl_fifo_v1_0_3 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/02c4/hdl/lib_srl_fifo_v1_0_rfs.vhd" \

vcom -work lib_cdc_v1_0_2 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ef1e/hdl/lib_cdc_v1_0_rfs.vhd" \

vcom -work axi_datamover_v5_1_31 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/d786/hdl/axi_datamover_v5_1_vh_rfs.vhd" \

vcom -work axi_sg_v4_1_17 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/1b4d/hdl/axi_sg_v4_1_rfs.vhd" \

vcom -work axi_dma_v7_1_30 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ddec/hdl/axi_dma_v7_1_vh_rfs.vhd" \

vcom -work xil_defaultlib -93  \
"../../../bd/design_1/ip/design_1_axi_dma_0_0/sim/design_1_axi_dma_0_0.vhd" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s_w2_ROM_AUTO_1R.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s_w6_ROM_AUTO_1R.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s_w4_ROM_AUTO_1R.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_fifo_w16_d1_S.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_fifo_w256_d1_S.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_fifo_w512_d1_S.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_hls_deadlock_detection_unit.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_hls_deadlock_idx0_monitor.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_mul_16s_12s_26_2_1.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_mul_16s_13s_26_2_1.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_regslice_both.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s_sigmoid_table_RObkb.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_sparsemux_29_4_16_1_1.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_sparsemux_33_4_16_1_1.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_start_for_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_U0.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_start_for_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_U0.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_start_for_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_U0.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_start_for_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_U0.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject_start_for_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_U0.v" \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog/myproject.v" \
"../../../bd/design_1/ip/design_1_myproject_0_0/sim/design_1_myproject_0_0.v" \

vlog -work xlconstant_v1_1_8  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/d390/hdl/xlconstant_v1_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_xlconstant_0_0/sim/design_1_xlconstant_0_0.v" \

vcom -work proc_sys_reset_v5_0_14 -93  \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/408c/hdl/proc_sys_reset_v5_0_vh_rfs.vhd" \

vcom -work xil_defaultlib -93  \
"../../../bd/design_1/ip/design_1_rst_ps7_0_100M_0/sim/design_1_rst_ps7_0_100M_0.vhd" \

vlog -work generic_baseblocks_v2_1_1  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/10ab/hdl/generic_baseblocks_v2_1_vl_rfs.v" \

vlog -work axi_register_slice_v2_1_29  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ff9f/hdl/axi_register_slice_v2_1_vl_rfs.v" \

vlog -work axi_data_fifo_v2_1_28  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/279e/hdl/axi_data_fifo_v2_1_vl_rfs.v" \

vlog -work axi_crossbar_v2_1_30  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/fb47/hdl/axi_crossbar_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_xbar_0/sim/design_1_xbar_0.v" \

vlog -work axis_infrastructure_v1_1_1  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl/axis_infrastructure_v1_1_vl_rfs.v" \

vlog -work axis_register_slice_v1_1_29  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/af18/hdl/axis_register_slice_v1_1_vl_rfs.v" \

vlog -work axis_dwidth_converter_v1_1_28  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/0a68/hdl/axis_dwidth_converter_v1_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_axis_dwidth_converter_0_0/sim/design_1_axis_dwidth_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tdata_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tuser_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tstrb_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tkeep_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tid_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tdest_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/tlast_design_1_axis_subset_converter_0_0.v" \

vlog -work axis_subset_converter_v1_1_29  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/0f24/hdl/axis_subset_converter_v1_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/hdl/top_design_1_axis_subset_converter_0_0.v" \
"../../../bd/design_1/ip/design_1_axis_subset_converter_0_0/sim/design_1_axis_subset_converter_0_0.v" \

vlog -work axi_protocol_converter_v2_1_29  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/a63f/hdl/axi_protocol_converter_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_auto_pc_0/sim/design_1_auto_pc_0.v" \

vlog -work axi_clock_converter_v2_1_28  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/769c/hdl/axi_clock_converter_v2_1_vl_rfs.v" \

vlog -work blk_mem_gen_v8_4_7  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/3c0c/simulation/blk_mem_gen_v8_4.v" \

vlog -work axi_dwidth_converter_v2_1_29  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../../nids_system.gen/sources_1/bd/design_1/ipshared/670d/hdl/axi_dwidth_converter_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/ec67/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/6b2b/hdl" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/5a15/hdl/verilog" "+incdir+../../../../nids_system.gen/sources_1/bd/design_1/ipshared/434f/hdl" "+incdir+C:/Xilinx/Vivado/2023.2/data/xilinx_vip/include" -l xilinx_vip -l xpm -l axi_infrastructure_v1_1_0 -l axi_vip_v1_1_15 -l processing_system7_vip_v1_0_17 -l xil_defaultlib -l lib_pkg_v1_0_3 -l fifo_generator_v13_2_9 -l lib_fifo_v1_0_18 -l lib_srl_fifo_v1_0_3 -l lib_cdc_v1_0_2 -l axi_datamover_v5_1_31 -l axi_sg_v4_1_17 -l axi_dma_v7_1_30 -l xlconstant_v1_1_8 -l proc_sys_reset_v5_0_14 -l generic_baseblocks_v2_1_1 -l axi_register_slice_v2_1_29 -l axi_data_fifo_v2_1_28 -l axi_crossbar_v2_1_30 -l axis_infrastructure_v1_1_1 -l axis_register_slice_v1_1_29 -l axis_dwidth_converter_v1_1_28 -l axis_subset_converter_v1_1_29 -l axi_protocol_converter_v2_1_29 -l axi_clock_converter_v2_1_28 -l blk_mem_gen_v8_4_7 -l axi_dwidth_converter_v2_1_29 \
"../../../bd/design_1/ip/design_1_auto_us_0/sim/design_1_auto_us_0.v" \
"../../../bd/design_1/ip/design_1_auto_us_1/sim/design_1_auto_us_1.v" \
"../../../bd/design_1/ip/design_1_auto_pc_1/sim/design_1_auto_pc_1.v" \
"../../../bd/design_1/sim/design_1.v" \

vlog -work xil_defaultlib \
"glbl.v"

