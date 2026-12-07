# Week 1 To-Do List — Topic D5: Real-time Network Intrusion Detection (hls4ml)

> **Target Platform**: PYNQ-Z2 (`xc7z020clg400-1`)  
> **Dataset**: CIDDS-001  
> **Core Objectives**: Complete the reference paper review, establish the PS-side Software Baseline, and verify the end-to-end hardware toolchain from hls4ml to Vivado Block Design (Hello-IP).

---

## 1. Reference Paper Review & 5-Minute Summary

**Objective**: Read the assigned reference paper and prepare a 5-minute oral presentation and slide deck.

- [ ] Download the paper, divide reading sections among team members, and summarize the following key points:
  - Feature preprocessing methods for the `CIDDS-001` dataset
  - Model architectures (number of layers and parameters for MLP and 1D-CNN)
  - `hls4ml` quantization configurations (fixed-point bit widths, Reuse Factor)
- [ ] Record the paper's experimental metrics on PYNQ-Z2 and organize them into a comparison table as a reference benchmark:

| Metric | Paper Results (MLP / 1D-CNN) | Team Target / Measured Results |
| :--- | :---: | :---: |
| Accuracy / F1-score | TBD | TBD |
| Inference Latency | TBD | TBD |
| LUT Utilization | TBD | TBD |
| DSP Utilization | TBD | TBD |
| BRAM Utilization | TBD | TBD |

---

## 2. Establish A9 (PS-Side) Software Baseline

**Objective**: Run `CIDDS-001` network intrusion detection inference on the PYNQ-Z2 ARM Cortex-A9 processor using `scikit-learn` / `NumPy` and measure pure software baseline metrics.

- [x] Acquire the `CIDDS-001` dataset (using a subset in Week 1 to accelerate development), complete data cleaning, feature standardization, and label encoding, and export to `.csv` or `.npy` files (`preprocess.py`)
- [x] Train a baseline MLP classifier (`MLPClassifier`) using `scikit-learn` and save the model via `joblib` or `pickle` (`train_baseline.py`, `mlp_baseline.joblib`)
- [x] Upload the model file and test dataset to the Jupyter Notebook environment on PYNQ-Z2
- [x] Write and execute the inference script on PYNQ-Z2 (`benchmark_a9.py`, pure NumPy implementation), using `time.perf_counter()` to measure and record the following metrics:
  - Single-flow average latency: `0.3277 ms` (`327.72 µs/flow`, averaged over 1,000 samples)
  - Batch average latency: `0.0094 ms` (`9.36 µs/flow`; `187.2 ms` total for 20,000 samples)
  - Throughput: `106,809.2 samples/sec`
  - Classification Accuracy / F1-score: `97.58%` / `53.90%` (Macro F1: `0.5390`)

### Software Baseline Comparison (Laptop CPU vs. PYNQ-Z2 A9)

| Evaluation Metric | Laptop CPU (`scikit-learn`) | PYNQ-Z2 A9 (`NumPy`) |
| :--- | :---: | :---: |
| **Accuracy** | 97.58% (0.9758) | 97.58% (0.9758) |
| **Macro F1-score** | 0.5390 | 0.5390 |
| **Batch Inference (20k)** | 0.0108 s (10.8 ms) | 0.1872 s (187.2 ms) |
| **Throughput (Batch)** | 1,853,550.9 flows/s | 106,809.2 flows/s |
| **Avg Latency (Batch)** | 0.54 µs/flow | 9.36 µs/flow |
| **Single-flow Latency (1k)** | 70.14 µs/flow | **327.72 µs/flow** |

---

## 3. Build "Hello-IP" Overlay Passing C/RTL Co-simulation

**Objective**: Prioritize verifying the complete hardware toolchain (`Minimal Model -> HLS IP -> C/RTL Co-simulation -> Vivado Block Design`) using `hls4ml` before scaling up model size or optimizing accuracy.

- [x] Install Python, TensorFlow / Keras, and `hls4ml` on the local machine (or WSL environment)
- [x] Build a minimal test Keras MLP model (input dimension matching feature count, 1 hidden layer with 8–16 neurons, 2 output classes) and verify model conversion
- [x] Convert the model into a Vitis HLS / Vivado HLS project using `hls4ml`:
  - Target board: PYNQ-Z2 (`xc7z020clg400-1`)
  - Interface configuration: `AXI-Stream` (with DMA) or built-in `hls4ml` `VivadoAccelerator` backend
- [x] Execute and verify the following steps sequentially in the HLS tool:
  - [x] C Simulation
  - [x] C Synthesis
  - [x] C/RTL Co-simulation (verified `PASS` with zero errors)
  - [x] Export RTL (export IP)
- [x] Launch Vivado, create a project, and complete the Block Design:
  - [x] Add the exported Hello-IP to the IP Catalog
  - [x] Instantiate `ZYNQ7 Processing System`, `AXI DMA`, and `Hello-IP`
  - [x] Run `Run Block Automation` and `Run Connection Automation` to complete connections
  - [x] Run `Validate Design` to confirm there are no design errors
