set SynModuleInfo {
  {SRCNAME dense<array<ap_fixed,14u>,array<ap_fixed<16,6,5,3,0>,32u>,config2> MODELNAME dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s RTLNAME myproject_dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s
    SUBMODULES {
      {MODELNAME myproject_sparsemux_15_3_16_1_1 RTLNAME myproject_sparsemux_15_3_16_1_1 BINDTYPE op TYPE sparsemux IMPL auto}
      {MODELNAME myproject_mul_16s_13s_26_2_1 RTLNAME myproject_mul_16s_13s_26_2_1 BINDTYPE op TYPE mul IMPL auto LATENCY 1 ALLOW_PRAGMA 1}
      {MODELNAME myproject_dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s_w2_ROM_AUTO_1R RTLNAME myproject_dense_array_ap_fixed_14u_array_ap_fixed_16_6_5_3_0_32u_config2_s_w2_ROM_AUTO_1R BINDTYPE storage TYPE rom IMPL auto LATENCY 2 ALLOW_PRAGMA 1}
      {MODELNAME myproject_regslice_both RTLNAME myproject_regslice_both BINDTYPE interface TYPE interface_regslice INSTNAME myproject_regslice_both_U}
    }
  }
  {SRCNAME relu<array<ap_fixed,32u>,array<ap_fixed<16,6,5,3,0>,32u>,relu_config3> MODELNAME relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_s RTLNAME myproject_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_s}
  {SRCNAME dense<array<ap_fixed,32u>,array<ap_fixed<16,6,5,3,0>,16u>,config4> MODELNAME dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s RTLNAME myproject_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s
    SUBMODULES {
      {MODELNAME myproject_sparsemux_17_3_16_1_1 RTLNAME myproject_sparsemux_17_3_16_1_1 BINDTYPE op TYPE sparsemux IMPL auto}
      {MODELNAME myproject_mul_16s_12s_26_2_1 RTLNAME myproject_mul_16s_12s_26_2_1 BINDTYPE op TYPE mul IMPL auto LATENCY 1 ALLOW_PRAGMA 1}
      {MODELNAME myproject_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s_w4_ROM_AUTO_1R RTLNAME myproject_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_s_w4_ROM_AUTO_1R BINDTYPE storage TYPE rom IMPL auto LATENCY 2 ALLOW_PRAGMA 1}
    }
  }
  {SRCNAME relu<array<ap_fixed,16u>,array<ap_fixed<16,6,5,3,0>,16u>,relu_config5> MODELNAME relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_s RTLNAME myproject_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_s}
  {SRCNAME dense<array<ap_fixed,16u>,array<ap_fixed<16,6,5,3,0>,1u>,config6> MODELNAME dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s RTLNAME myproject_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s
    SUBMODULES {
      {MODELNAME myproject_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s_w6_ROM_AUTO_1R RTLNAME myproject_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_s_w6_ROM_AUTO_1R BINDTYPE storage TYPE rom IMPL auto LATENCY 2 ALLOW_PRAGMA 1}
    }
  }
  {SRCNAME sigmoid<array,array<ap_fixed<16,6,5,3,0>,1u>,sigmoid_config7> MODELNAME sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s RTLNAME myproject_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s
    SUBMODULES {
      {MODELNAME myproject_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s_sigmoid_table_RObkb RTLNAME myproject_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_s_sigmoid_table_RObkb BINDTYPE storage TYPE rom IMPL auto LATENCY 2 ALLOW_PRAGMA 1}
    }
  }
  {SRCNAME myproject MODELNAME myproject RTLNAME myproject IS_TOP 1
    SUBMODULES {
      {MODELNAME myproject_fifo_w512_d1_S RTLNAME myproject_fifo_w512_d1_S BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME layer2_out_U}
      {MODELNAME myproject_fifo_w512_d1_S RTLNAME myproject_fifo_w512_d1_S BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME layer3_out_U}
      {MODELNAME myproject_fifo_w256_d1_S RTLNAME myproject_fifo_w256_d1_S BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME layer4_out_U}
      {MODELNAME myproject_fifo_w256_d1_S RTLNAME myproject_fifo_w256_d1_S BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME layer5_out_U}
      {MODELNAME myproject_fifo_w16_d1_S RTLNAME myproject_fifo_w16_d1_S BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME layer6_out_U}
      {MODELNAME myproject_start_for_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_U0 RTLNAME myproject_start_for_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_U0 BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME start_for_relu_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_32u_relu_config3_U0_U}
      {MODELNAME myproject_start_for_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_U0 RTLNAME myproject_start_for_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_U0 BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME start_for_dense_array_ap_fixed_32u_array_ap_fixed_16_6_5_3_0_16u_config4_U0_U}
      {MODELNAME myproject_start_for_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_U0 RTLNAME myproject_start_for_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_U0 BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME start_for_relu_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_16u_relu_config5_U0_U}
      {MODELNAME myproject_start_for_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_U0 RTLNAME myproject_start_for_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_U0 BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME start_for_dense_array_ap_fixed_16u_array_ap_fixed_16_6_5_3_0_1u_config6_U0_U}
      {MODELNAME myproject_start_for_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_U0 RTLNAME myproject_start_for_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_U0 BINDTYPE storage TYPE fifo IMPL srl ALLOW_PRAGMA 1 INSTNAME start_for_sigmoid_array_array_ap_fixed_16_6_5_3_0_1u_sigmoid_config7_U0_U}
    }
  }
}
