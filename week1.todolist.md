# Week 1 To-Do List — 題目 D5：Real-time Network Intrusion Detection (hls4ml)

> **目標平台**：PYNQ-Z2 (`xc7z020clg400-1`)  
> **資料集**：CIDDS-001  
> **本週核心目標**：完成論文研讀、建立 PS 端軟體基準（Software Baseline），並走通 hls4ml 到 Vivado Block Design 的硬體工具鏈（Hello-IP）。

---

## 一、研讀參考論文並準備 5 分鐘摘要

**基本工作**：讀完指定論文，並整理成 5 分鐘口頭報告與簡報。

- [ ] 下載論文並分工閱讀，整理以下重點：
  - 資料集（`CIDDS-001`）的特徵前處理方式
  - 模型架構（MLP 與 1D-CNN 的層數與參數量）
  - `hls4ml` 量化設定（固定點位元寬度、Reuse Factor）
- [ ] 記錄論文在 PYNQ-Z2 上的實驗數據並整理成對照表，作為後續比較基準：

| 指標 | 論文數據 (MLP / 1D-CNN) | 本組目標 / 實測數據 |
| :--- | :---: | :---: |
| Accuracy / F1-score | 待補 | 待補 |
| 推論延遲 (Latency) | 待補 | 待補 |
| LUT 使用率 | 待補 | 待補 |
| DSP 使用率 | 待補 | 待補 |
| BRAM 使用率 | 待補 | 待補 |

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
