# Week 2 Todo List：Build & Integrate（完整 NIDS MLP 上板與首個可運作 Demo）

> **本週核心目標（Week 2 Goal）：** 完成正式 CIDDS-001 入侵偵測 MLP 模型訓練與量化、透過 `hls4ml` 產出支援 AXI-Stream 的硬體 IP、在 Vivado 完成與 AXI DMA 的系統整合並產出 Bitstream，最後在 PYNQ-Z2 板端寫出 Python Driver 跑通推論，確認硬體輸出的 **Macro F1 與軟體模型一致**。  
> **Check-in 交付標準：** 展示第一個在 PYNQ-Z2 上實際運作的 End-to-End Demo（即使尚未做極致速度最佳化，功能與 F1 分數必須正確）。  
> **目前進度狀態：** ✅ **已完成 PYNQ-Z2 End-to-End 上板實測（HW/SW 一致率達 `99.55%`）**，待補齊截圖與 GitHub 同步即完成本週交付。

---

## Step 1：完整 NIDS MLP 模型訓練與定點數（Fixed-Point）精度對齊
- [x] **建立輕量化 Keras MLP 與 `hls4ml` 轉檔流水線（`hls_nids/train_and_quantize.py`、`convert_new_model.py`）**
  - 完成 14 維輸入之輕量化 MLP（`14 -> 32 -> 16 -> 1`，共 `1,025` 個參數），與 Week 1 軟體基準對齊。
  - 解決組員端 **Keras 3（含 `batch_shape`/`optional` 欄位）與本機 Keras 2 + `hls4ml` 的版本相容性問題**：撰寫 `convert_new_model.py` 自動解包 `.keras` 並依權重形狀（Shape）配對載入 `fc1`、`fc2`、`output` 三層權重。
  - 透過 `hls_model.write()` 產出 Vitis HLS 專案（`nids_ip_prj`），並匯出板端驗證檔（`board_test_data/X_test.npy`、`y_test.npy`、`sw_preds.npy`）。
- [x] **模型整合與精度驗證（待 Week 3 進一步調優不平衡類別）**
  - 已將組員提供的新版 `nids_mlp_float.keras` 整合上板並通過精度驗證（HW/SW 一致率 `99.55%`）。
  - *(註：目前 `sw_preds.npy` 之 Macro F1 仍為 `0.5318`，後續可搭配調整分類閾值或類別權重進一步拉高 Class 0 Recall。)*

### 模型架構與 `hls4ml` 量化規格
- **Model Architecture:** `Input(14) -> fc1 Dense(32, ReLU) -> fc2 Dense(16, ReLU) -> output Dense(1, Sigmoid)`（Total params: `1,025`）
- **Dataset Split:** 80,000 train / 20,000 test（Class 0: `507`, Class 1: `19,493`）
- **hls4ml Config:** `Precision="ap_fixed<16,6>"`, `Strategy="Resource"`, `ReuseFactor=16`（`fc1` 自動調整為 `14`）, `io_type="io_stream"`, `backend="Vitis"`, Part `xc7z020clg400-1`

---

## Step 2：Vitis HLS 合成與 AXI-Stream IP 打包
- [x] **設定硬體串流介面（AXI-Stream）與資源最佳化**
  - 將 `io_type` 設為 **`io_stream`**（產生 `AXIS` 介面供 AXI DMA 對接），並將策略調整為 `Strategy="Resource"`、`ReuseFactor=16`，使資源使用率壓在 PYNQ-Z2 安全範圍內（DSP 約 `29%`、LUT 約 `13%`）。
- [x] **執行 HLS 流程並匯出 IP**
  - 於 Vitis HLS 2023.2 執行 `vitis_hls -f build_prj.tcl "reset=1 csim=0 synth=1 cosim=0 export=0"` 完成 C Synthesis，確認 LUT、FF、DSP、BRAM 皆遠低於 80% 安全門檻。
  - 透過 `export_ip.tcl` 執行 `export_design -format ip_catalog`，成功打包產出 `myproject_prj/solution1/impl/export.zip` 供 Vivado 匯入。

---

## Step 3：Vivado Block Design 系統整合與 Bitstream 產出
- [x] **建立專案與匯入 IP**
  - 建立 `nids_system` Vivado 專案，指定板卡為 **`pynq-z2`**，並將 HLS 匯出之 IP 加入 `IP Repository`（更新模型權重後以 `Refresh All` + `Reset Output Products` 確保重新合成新版權重）。
- [x] **搭建 Zynq PS + AXI DMA + 串流轉接器 + NIDS IP 架構**
  - 加入 **ZYNQ7 Processing System** 並開啟 **`S_AXI_HP0`** 連接 DDR 記憶體。
  - 加入 **AXI Direct Memory Access (`axi_dma_0`)**：關閉 Scatter/Gather Engine，開啟 Read（MM2S）與 Write（S2MM）雙通道，並以 `xlconstant_0 = 1` 持續拉高 `myproject_0/ap_start`。
  - **解決 AXI-Stream 介面寬度與 `TLAST` 不匹配問題（免重跑 HLS）：**
    - **輸入端：** 加入 **`AXI4-Stream Data Width Converter`**（`4 bytes -> 28 bytes`），將 32-bit DMA 串流組裝為 224-bit（14 維 × 16-bit `ap_fixed<16,6>`）送入 `myproject_0/input_1`。
    - **輸出端：** 加入 **`AXI4-Stream Subset Converter`**（`2 bytes -> 4 bytes`，`TDATA Remap = 16'b0,tdata[15:0]`、`TLAST Remap = 1'b1`），將 16-bit 輸出補齊為 32-bit 並補上 `TLAST` 訊號送入 `axi_dma_0/S_AXIS_S2MM`。
- [x] **驗證與產生硬體檔案**
  - 通過 **Validate Design**（0 Errors / 0 Critical Warnings）。
  - 完成 `Create HDL Wrapper` → `Generate Bitstream`，並匯出同名檔案至 `hls_nids/hw_overlay/`：
    - `nids_mlp.bit`
    - `nids_mlp.hwh`

---

## Step 4：PYNQ-Z2 板端 Python Driver 開發與 F1 驗證
- [x] **部署 Overlay 與測試資料至板子**
  - 將 `nids_mlp.bit`、`nids_mlp.hwh`、`nids_driver.py` 與 `X_test.npy`、`y_test.npy`、`sw_preds.npy` 上傳至板端 `/home/xilinx/jupyter_notebooks/nids_demo/`，於 `pynq-venv` 環境下執行。
- [x] **撰寫與除錯板端 Python Driver（`nids_driver.py`）**
  - 完成 `ap_fixed<16,6>` 定點數對接：輸入特徵乘上 `1024.0` 轉 `np.int16`（28 bytes/筆）；輸出以 `np.uint32` 接收，取低 16-bit 轉有號 `int16` 並除以 `1024.0` 還原機率。
  - **板端 DMA 除錯（`debug_dma.py`、`check_hw.py`、`test_pipe.py`）：** 實測發現 `hls4ml` Dataflow 硬體管線具有固定 **3 筆管線深度（`PIPE_DEPTH = 3`）**，且輸出端每筆觸發 `TLAST = 1`。據此在驅動程式加入 `_prime_pipeline()` 預熱、尾端補 3 筆零向量沖洗（Flush）、輸出索引對齊與逾時保護，順利解決原本 `S2MM` 阻塞問題。
- [x] **功能正確性與 F1 一致性比對（First Working Demo 完成）**
  - **前 5 筆輸出機率比對（Sanity Check）：**
    - 軟體 Float32：`[0.8732, 0.8780, 0.8599, 0.8625, 0.8587]`
    - 硬體 `ap_fixed<16,6>`：`[0.8662, 0.8721, 0.8555, 0.8594, 0.8535]`（定點數量化誤差 `< 0.007`）
  - **20,000 筆完整測試集實測結果（`chunk=256`）：**

| 項目 | Week 1 A9 軟體 | Week 2 軟體 Float32 | PYNQ-Z2 FPGA (`ap_fixed<16,6>`) |
| :--- | :---: | :---: | :---: |
| **Accuracy** | `0.9758` | `0.9757` | **`0.9740`** |
| **Macro F1** | `0.5390` | `0.5318` | **`0.5616`** *(Class 0: `0.1364` / Class 1: `0.9868`)* |
| **Single-flow 延遲 (µs)** | `327.72` | – | **`2908.13`** *(min `2796.13` / max `5085.81`, n=1000)* |
| **Batch 平均延遲 (µs/筆)** | – | – | **`593.767`** *(總計 `11875.34 ms` / 20,000 筆)* |
| **Speedup (Single / Batch)** | `1.00x` | – | **`0.11x`** / **`0.55x`** |
| **HW/SW 一致率** | – | – | **`99.55%`** *(僅 `90 / 20,000` 筆因定點數邊界捨入不同)* |

### 本週延遲瓶頸分析與 Week 3 最佳化方向
- **目前 Speedup 未超越 A9 的主因並非 FPGA 運算慢，而是軟體端 DMA 呼叫開銷：**
  1. 由於目前 `Subset Converter` 設定為**每輸出 1 筆就拉高 `TLAST = 1`**，導致 Python 端即使在 Batch 模式下也必須對 20,000 筆資料**逐筆呼叫 `recvchannel.transfer()` 與 `wait()`**（每次 PYNQ Python DMA API 呼叫約耗時 `~550–600 µs`）。
  2. Single-flow 模式因管線深度為 3，每測 1 筆需連帶沖洗 3 筆零向量並做 4 次接收握手（`4 × ~727 µs ≈ 2908 µs`）。
- **Week 3 加速優化規劃：**
  - 將 `TLAST` 改由硬體計數器（或 HLS 內建封包長度控制）於 **整個 Batch 結束時才拉高一次**，讓 `S2MM` 單次 DMA 傳輸直接收滿 `chunk`（例如 256 或 1024 筆），即可消除絕大部分 Python DMA 呼叫開銷，大幅拉升實測吞吐量與 Speedup。
  - 視需求於 HLS 調整 `ReuseFactor`（降低運算延遲）並搭配組員優化 Class 0 分類閾值，同步提升加速倍率與 Macro F1。

---

## Check-in 交付與檢核清單（Deliverables）
- [x] **Vivado Block Design 完整接線截圖**（顯示 Zynq PS、AXI DMA、Data Width/Subset Converter 與 `myproject_0` 連接關係）
     <p align="center">
      <img width="911" src="https://github.com/user-attachments/assets/f7e68282-cd2d-4e44-b730-26a911dbb3f8" alt="Vivado Block Design 完整接線圖" />
     </p>

- [x] **Vivado Implementation 資源使用率與時序報告截圖**（LUT / DSP / BRAM / WNS）<br>
      **(a) 資源使用率與時序摘要**
      <p align="center">
        <img width="851" src="https://github.com/user-attachments/assets/88d6c60a-846d-4477-bba5-624bdb47cb25" alt="Vivado 資源使用率與時序摘要" />
      </p>
      **(b) Implementation 詳細報告**
      <p align="center">
        <img width="870" src="https://github.com/user-attachments/assets/761c25d3-86b7-470a-abc0-c7c64e3f44d5" alt="Vivado Implementation 詳細報告" />
      </p>

- [x] **PYNQ-Z2 板端執行終端機結果**（已跑通 20,000 筆端對端測試，確認 HW/SW 一致率 `99.55%`、Macro F1 `0.5616`）
     <p align="center">
      <img width="1041" height="841" alt="螢幕擷取畫面 2026-12-14 161938" src="https://github.com/user-attachments/assets/9264c359-502d-4d39-ad00-6a28ea0dfc36" />
     </p>
- [x] **GitHub 程式碼更新**（同步 `convert_new_model.py`、更新後的 `nids_driver.py`、`hw_overlay/nids_mlp.{bit,hwh}` 與本份 `todolist.md`）
