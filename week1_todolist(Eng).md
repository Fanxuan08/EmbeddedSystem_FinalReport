# Week 1 To-Do List — Topic D5: Real-time Network Intrusion Detection (hls4ml)

> **Target Platform**: PYNQ-Z2 (`xc7z020clg400-1`)  
> **Dataset**: CIDDS-001  
> **Core Objectives**: Complete the reference paper review, establish the PS-side Software Baseline, and verify the end-to-end hardware toolchain from hls4ml to Vivado Block Design (Hello-IP).

---

## 1. Reference Paper Review & 5-Minute Summary

**Objective**: Read the assigned reference paper (*FPGA-Accelerated Neural Networks for Real-Time Anomaly Detection using High-Level Synthesis*, Hoxha et al., CPSWS'25) and prepare a 5-minute oral presentation and slide deck.

- [x] Download the paper, divide reading sections among team members, and summarize the following key points:
  - **Feature preprocessing methods for the `CIDDS-001` dataset**:
    - The full dataset contains ~32M flows and 92 attack instances (Port Scan, Ping Scan, DoS, Brute Force) across 4 weeks. Because 60% of OpenStack attacks occur in Week 1 and Weeks 3–4 worsen class imbalance, the paper only uses **OpenStack Week 1** traffic.
    - Uses a partially cleaned Kaggle version with **14 input features**, applies dataset balancing and normalization, and splits **75% train / 25% test** (`15,000` test samples) across 3 classes (`Normal`, `Attacker`, `Victim`).
  - **Model architectures (FCNN / MLP and 1D-CNN) & compression**:
    - **FCNN (4 layers)**: `Input (14) -> Dense (32, ReLU) -> Dense (16, ReLU) -> Output (3, Softmax)` (~`1,059` parameters).
    - **1D-CNN (5 layers)**: `Input (14, 1) -> Conv1D (4 filters, kernel=3, ReLU; output 12x4) -> Flatten (48) -> Dense (8, ReLU) -> Output (3, Softmax)` (~`435` parameters).
    - Both models use **QKeras 6-bit quantization-aware training (QAT)** and **80% target sparsity pruning**, trained with Adam (`lr=0.001`), batch size `32`, `10` epochs, plus L1 regularization, `EarlyStopping`, and `ReduceLROnPlateau`.
  - **`hls4ml` quantization & optimization configurations**:
    - **FCNN**: Fixed-point `<16, 6>`, Reuse Factor = `16` across all layers, strategy = `Latency` (Softmax LUTs: exp `<18, 8>`, inv `<18, 4>`).
    - **1D-CNN**: Fixed-point `<12, 4>`, default Reuse Factor = `1` with strategy = `Latency`, except dense layer `hd11` set to Reuse Factor = `64` and strategy = `Resource` to reduce hardware area (Softmax LUTs: exp `<14, 6>`, inv `<14, 8>`).
- [x] Record the paper's experimental metrics on PYNQ-Z2 and organize them into a comparison table as a reference benchmark:

| Metric | Paper Results on PYNQ-Z2 (FCNN / 1D-CNN) | Team Target / Measured Results |
| :--- | :---: | :---: |
| **Accuracy / F1-score** | **FPGA Acc**: `91.64%` / `86.91%`<br>*(CPU Float32 Acc: `98.16%` / `98.21%`; CPU Float32 Macro F1: `92.45%` / `92.76%`; CPU 6-bit QKeras Acc: `93.10%` / `91.41%`; FPGA F1 not reported)*<br>**FPGA ROC AUC (Attacker / Normal / Victim)**: `100.0% / 98.1% / 98.5%` (FCNN) vs. `95.5% / 88.3% / 96.6%` (CNN) | **A9 SW Baseline**: Acc `97.58%` / Macro F1 `0.5390`<br>**PL Measured**: TBD *(Target Acc > 95%)* |
| **Inference Latency** | **Total (15k samples)**: `0.02 s` / `0.03 s`<br>**Avg per flow (from throughput)**: `1.51 µs` / `1.76 µs`<br>*(Speedup vs. i7-9750H CPU: `193.50×` / `64.00×`; vs. RTX 2080 Ti GPU: `898.50×` / `574.00×`)* | **A9 SW Baseline**: Batch `9.36 µs/flow` (`187.2 ms` / 20k); Single `327.72 µs/flow`<br>**PL Measured**: TBD *(Target < 5 µs/flow)* |
| **Throughput** | `661,404.82` / `566,615.04` inferences/s<br>*(vs. i7-9750H CPU: `170.56×` / `72.67×`; vs. RTX 2080 Ti GPU: `792.07×` / `650.58×`)* | **A9 SW Baseline**: `106,809.2` flows/s<br>**PL Measured**: TBD *(Target > 500k flows/s)* |
| **LUT Utilization** | Not reported in paper | TBD (Vivado Post-Implementation) |
| **DSP Utilization** | Not reported in paper | TBD (Vivado Post-Implementation) |
| **BRAM Utilization** | Not reported in paper | TBD (Vivado Post-Implementation) |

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
