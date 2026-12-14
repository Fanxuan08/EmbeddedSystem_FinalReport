# Real-Time Network Intrusion Detection Hardware Accelerator on PYNQ-Z2

## Overview
Hardware-accelerated MLP for real-time Network Intrusion Detection (CIDDS-001 dataset, 14 features) deployed on a Xilinx PYNQ-Z2 (`xc7z020clg400-1`) FPGA using `hls4ml` (`ap_fixed<16,6>`, `Resource` strategy, `ReuseFactor=16`, `io_stream`) and a custom AXI-Stream Batch-TLAST RTL generator (`BATCH_SIZE=1024`).

## Key Results (20,000 CIDDS-001 Test Flows)
| Metric | ARM Cortex-A9 SW Baseline | Host SW Float32 (`run 43`) | PYNQ-Z2 FPGA (`t=0.315`) | PYNQ-Z2 FPGA Calibrated (`t=0.325`) |
|---|---|---|---|---|
| Accuracy | 0.9758 | 0.9776 | 0.9658 | **0.9745** |
| Macro F1 | 0.5390 | 0.8118 | 0.6636 | **0.7963** |
| HW/SW Agreement | – | – | 98.47% | **99.31%** |
| Batch Avg Latency (µs/flow) | 9.36 | – | 1.983 | **1.989** |
| Throughput (samples/sec) | 106,809.2 | – | 504,170.1 | **502,777.7** |
| Speedup vs A9 Single (327.72 µs) | 1.00x | – | 165.23x | **164.77x** |
| Speedup vs A9 Batch (9.36 µs) | 1.00x | – | 4.72x | **4.71x** |

## Repository Structure
- `model/` : Trained Keras model (`nids_mlp_opt.keras`) & conversion script (`convert_new_model.py`)
- `hls/` : `hls4ml` generated C++ firmware (`firmware/`), `build_prj.tcl`
- `vivado/` : Custom RTL (`axis_tlast_gen.v`), Block Design Tcl (`design_1.tcl`), implementation reports
- `pynq/` : `nids_driver.py`, `nids_mlp_final_1024.bit`, `nids_mlp_final_1024.hwh`
- `results/` : `results.csv`, `final_run_cal.txt`, plots & Vivado screenshots

## Environment Requirements
- **Host PC**: Python 3.8+, TensorFlow/Keras, `hls4ml`, Vivado & Vitis HLS 2023.2
- **Target Board**: PYNQ-Z2 (PYNQ Linux image, Python 3, `pynq`, `numpy`)

## Step-by-Step Execution (PYNQ-Z2)
1. Copy `pynq/nids_driver.py`, `nids_mlp_final_1024.bit`, `nids_mlp_final_1024.hwh`, and test `.npy` files to `/home/xilinx/jupyter_notebooks/nids_demo/`.
2. Run hardware benchmark with calibrated threshold:
   ```bash
   cd /home/xilinx/jupyter_notebooks/nids_demo
   python3 nids_driver.py --bit nids_mlp_final_1024.bit --chunk 1024 --threshold 0.325 | tee final_run_cal.txt