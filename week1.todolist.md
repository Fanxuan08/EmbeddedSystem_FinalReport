# Week 1 To-Do List — 題目 D5：Real-time Network Intrusion Detection (hls4ml)

> **目標平台**：PYNQ-Z2 (`xc7z020clg400-1`)  
> **資料集**：CIDDS-001  
> **本週核心目標**：完成論文研讀、建立 PS 端軟體基準（Software Baseline），並走通 hls4ml 到 Vivado Block Design 的硬體工具鏈（Hello-IP）。

---

## 一、研讀參考論文並準備 5 分鐘摘要

**基本工作**：讀完指定論文，並整理成 5 分鐘口頭報告與簡報。

- [x] 下載論文並分工閱讀，整理以下重點：
  - **資料集（`CIDDS-001`）的前處理方式**：
    - 完整資料集含約 3,200 萬筆流量（4 週、92 次攻擊事件，涵蓋 Port Scan、Ping Scan、DoS、Brute Force）。考量攻擊分布（OpenStack 環境 60% 攻擊集中於第 1 週）與硬體資源限制，論文僅取 **OpenStack 環境第 1 週（Week 1）**流量，忽略第 3、4 週以避免類別極度不平衡。
    - 採用 Kaggle 初步清理版資料（14 個輸入特徵），進行資料平衡（Dataset Balancing）、正規化（Normalization）與格式轉換，依 **75% 訓練 / 25% 測試**切分（測試集共 `15,000` 筆），分為 `Normal`、`Attacker`、`Victim` 三類。
  - **模型架構（MLP / FCNN 與 1D-CNN）與訓練壓縮**：
    - **FCNN (MLP)**：共 4 層，`Input (14) -> Dense (32, ReLU) -> Dense (16, ReLU) -> Output (3, Softmax)`（總參數量約 `1,059`）。
    - **1D-CNN**：共 5 層，`Input (14, 1) -> Conv1D (4 filters, kernel=3, ReLU, 輸出 12×4) -> Flatten (48) -> Dense (8, ReLU) -> Output (3, Softmax)`（總參數量約 `435`）。
    - 兩者皆採用 **QKeras 進行 6-bit 量化感知訓練（QAT）**並搭配 **80% 稀疏度剪枝（Pruning）**；使用 Adam（`lr=0.001`）、Batch Size `32` 訓練 `10` 個 Epochs。
  - **`hls4ml` 量化與硬體最佳化設定**：
    - **FCNN**：全層固定點精度 `<16, 6>`、Reuse Factor = `16`、最佳化策略為 `Latency`（Softmax 查找表 exp `<18, 8>`、inv `<18, 4>`）。
    - **1D-CNN**：固定點精度 `<12, 4>`、預設 Reuse Factor = `1` 且策略為 `Latency`，但針對較耗資源的全連接層 `hd11` 設為 Reuse Factor = `64` 並改用 `Resource` 策略以節省邏輯面積（Softmax 查找表 exp `<14, 6>`、inv `<14, 8>`）。
- [x] 記錄論文在 PYNQ-Z2 上的實驗數據並整理成對照表，作為後續比較基準：

| 指標 | 論文數據 (FCNN / 1D-CNN) | 本組目標 / 實測數據 |
| :--- | :---: | :---: |
| **Accuracy / F1-score** | **FPGA 實測 Acc**：`91.64%` / `86.91%`<br>*(CPU Float32 Acc：`98.16%` / `98.21%`；CPU QKeras 6-bit Acc：`93.10%` / `91.41%`；論文未提供 FPGA 端 F1-score)* | **A9 軟體基準**：`97.58%` / Macro F1 `0.5390`<br>**PL 端實測**：待補 *(目標維持 > 95%)* |
| **推論延遲 (Latency)** | **15,000 筆總延遲**：`0.02 s` (`20 ms`) / `0.03 s` (`30 ms`)<br>**換算單筆平均**：`1.33 µs/flow` / `2.00 µs/flow`<br>*(較 i7-9750H CPU 快 `193.50×` / `64.00×`)* | **A9 軟體基準**：Batch `9.36 µs/flow` (`187.2 ms` / 20k 筆)；Single `327.72 µs/flow`<br>**PL 端實測**：待補 *(目標 < 5 µs/flow)* |
| **吞吐量 (Throughput)** | `661,404.82` / `566,615.04` inferences/s<br>*(較 i7-9750H CPU 高 `170.56×` / `72.67×`)* | **A9 軟體基準**：`106,809.2` flows/s<br>**PL 端實測**：待補 *(目標 > 500k flows/s)* |
| **LUT 使用率** | 論文未揭露 *(僅聚焦於延遲與吞吐量評估)* | 待 Vivado Synthesis 實測 |
| **DSP 使用率** | 論文未揭露 *(僅聚焦於延遲與吞吐量評估)* | 待 Vivado Synthesis 實測 |
| **BRAM 使用率** | 論文未揭露 *(僅聚焦於延遲與吞吐量評估)* | 待 Vivado Synthesis 實測 ||

---

## 二、建立 A9 (PS 端) 軟體基準（Software Baseline）

**基本工作**：在 PYNQ-Z2 的 ARM Cortex-A9 上，使用 `scikit-learn` 跑通 `CIDDS-001` 網路入侵偵測推論，量測純軟體基準數據。

- [x] 取得 `CIDDS-001` 資料集（Week 1 可先取子集加速開發），完成資料清洗、特徵標準化與標籤編碼，輸出為 `.csv` 或 `.npy` 檔（`preprocess.py`）
- [x] 使用 `scikit-learn` 訓練基礎 MLP 分類器（`MLPClassifier`），並透過 `joblib` 或 `pickle` 存檔（`train_baseline.py`、`mlp_baseline.joblib`）
- [x] 將模型檔案與測試資料上傳至 PYNQ-Z2 的 Jupyter Notebook 環境
- [x] 在 PYNQ-Z2 上撰寫並執行推論腳本（`benchmark_a9.py`，純 NumPy 實作），使用 `time.perf_counter()` 量測並記錄以下數據：
  - 單筆推論平均延遲（Latency）：`0.3277 ms` (`327.72 µs/flow`，取 1,000 筆平均)
  - 批次推論平均延遲（Latency）：`0.0094 ms` (`9.36 µs/flow`；20,000 筆總計 `187.2 ms`)
  - 吞吐量（Throughput）：`106,809.2 samples/sec`
  - 分類準確率（Accuracy / F1-score）：`97.58%` / `53.90%` (Macro F1: `0.5390`)

### Software Baseline 對照表（Laptop CPU vs. PYNQ-Z2 A9）

| 評估指標 | 筆電 CPU (`scikit-learn`) | PYNQ-Z2 A9 (`NumPy`) |
| :--- | :---: | :---: |
| **Accuracy** | 97.58% (0.9758) | 97.58% (0.9758) |
| **Macro F1-score** | 0.5390 | 0.5390 |
| **Batch Inference (20k)** | 0.0108 s (10.8 ms) | 0.1872 s (187.2 ms) |
| **Throughput (Batch)** | 1,853,550.9 flows/s | 106,809.2 flows/s |
| **Avg Latency (Batch)** | 0.54 µs/flow | 9.36 µs/flow |
| **Single-flow Latency (1k)** | 70.14 µs/flow | **327.72 µs/flow** |

---

## 三、建立通過 C/RTL Co-simulation 的「Hello-IP」Overlay

**基本工作**：先不追求完整模型與高準確率，優先用 `hls4ml` 走通 `小型模型 -> HLS IP -> C/RTL Co-simulation -> Vivado Block Design` 完整硬體工具鏈。

- [x] 在本機（或 WSL 環境）安裝 Python、TensorFlow / Keras 與 `hls4ml`
- [x] 建立極簡測試用 Keras MLP 模型（輸入維度對應特徵數，中間 1 層 8~16 個神經元，輸出 2 類），確認可正常轉檔
- [x] 使用 `hls4ml` 轉換為 Vitis HLS / Vivado HLS 專案：
  - 目標板子：PYNQ-Z2 (`xc7z020clg400-1`)
  - 介面設定：`AXI-Stream`（搭配 DMA）或 `hls4ml` 內建 `VivadoAccelerator` 後端
- [x] 在 HLS 工具中依序執行並確認通過：
  - [x] C Simulation
  - [x] C Synthesis
  - [x] C/RTL Co-simulation（確認 `PASS` 且無報錯）
  - [x] Export RTL 匯出 IP
- [x] 開啟 Vivado 建立專案並完成 Block Design：
  - [x] 將匯出的 Hello-IP 加入 IP Catalog
  - [x] 放入 `ZYNQ7 Processing System`、`AXI DMA` 與 `Hello-IP`
  - [x] 執行 `Run Block Automation` / `Run Connection Automation` 完成連線
  - [x] 執行 `Validate Design` 確認設計無誤

---

## 四、Week 1 驗收（Check-in）準備項目

**基本工作**：整理本週產出，準備向老師或助教展示。

- [x] 5 分鐘論文摘要簡報
- [x] A9 上 `scikit-learn` 軟體基準數據截圖或整理表格（延遲、吞吐量、準確率）
- [x] HLS 的 C/RTL Co-simulation 通過（`PASS`）截圖
- [x] Vivado 完成連線且驗證無誤的 Block Design 系統方塊圖截圖
