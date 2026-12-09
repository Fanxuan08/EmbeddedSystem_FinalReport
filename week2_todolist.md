# Week 2 Todo List：Build & Integrate（完整 NIDS MLP 上板與首個可運作 Demo）

> **本週核心目標（Week 2 Goal）：** 完成正式 CIDDS-001 入侵偵測 MLP 模型訓練與量化、透過 `hls4ml` 產出支援 AXI-Stream 的硬體 IP、在 Vivado 完成與 AXI DMA 的系統整合並產出 Bitstream，最後在 PYNQ-Z2 板端寫出 Python Driver 跑通推論，確認硬體輸出的 **Macro F1 與軟體模型一致**。  
> **Check-in 交付標準：** 展示第一個在 PYNQ-Z2 上實際運作的 End-to-End Demo（即使尚未做極致速度最佳化，功能與 F1 分數必須正確）。

---

## Step 1：完整 NIDS MLP 模型訓練與定點數（Fixed-Point）精度對齊
- [ ] **優化軟體模型（針對類別不平衡調整）**
  - 使用 CIDDS-001 訓練集訓練輕量化 Keras MLP（輸入維度對齊前處理特徵數，隱藏層規模控制在 PYNQ-Z2 LUT/DSP 可容納範圍內）。
  - 針對 Week 1 軟體基準（Accuracy `0.9758`、Macro F1 `0.5390`），視需要加入 `class_weight` 或調整閾值，紀錄最終 **Software Reference F1 / Macro F1**。
- [ ] **hls4ml 量化模擬（CSim / Numerical Validation）**
  - 設定 `Precision = ap_fixed<16,6>`（若資源吃緊可測試 `<16,4>` 或 `<12,4>`），透過 `hls_model.compile()` 與 `hls_model.predict()` 在 PC 端比對定點數模擬輸出與 Keras 浮點數輸出的 **F1 分數誤差**（確保精度無明顯衰減）。
  - 匯出測試集輸入與預期輸出（`X_test.npy`、`y_test.npy`、`sw_preds.npy`）供後續板端驗證使用。

---

## Step 2：Vitis HLS 合成與 AXI-Stream IP 打包
- [ ] **設定硬體串流介面（AXI-Stream）**
  - 在 `hls4ml` 設定中將 `IOType` 設為 **`io_stream`**（確保 Vitis HLS 自動產生 `AXIS` 介面，才能直接對接 AXI DMA）。
  - 根據 PYNQ-Z2（`xc7z020clg400-1`）資源上限調整 `ReuseFactor`（例如從 `1` 調整為 `2` 或 `4` 以避免 DSP/LUT 爆掉）。
- [ ] **執行 HLS 流程並紀錄報告**
  - 執行 `csim`、`csynth`、`cosim` 與 `export_design -format ip_catalog`。
  - 檢查 Synthesis Report：確認 **LUT、FF、DSP、BRAM 使用率均小於 100%**，且時序（Estimated Fmax）滿足目標時脈（例如 `100 MHz` / `10 ns`）。
  - 確認打包產出 `myproject_prj/solution1/impl/ip/` 內的 IP `.zip` 檔。

---

## Step 3：Vivado Block Design 系統整合與 Bitstream 產出
- [ ] **建立專案與匯入 IP**
  - 建立 `nids_system` Vivado 專案，指定板卡為 **`pynq-z2`**，並將剛匯出的 HLS IP 加入 `IP Repository`。
- [ ] **搭建 Zynq PS + AXI DMA + NIDS IP 架構**
  - 加入 **ZYNQ7 Processing System** 並執行 `Run Block Automation`。
  - 在 Zynq PS 設定中開啟 **`S_AXI_HP0`**（High Performance Slave Port，供 DMA 讀寫 DDR 記憶體）。
  - 加入 **AXI Direct Memory Access (`axi_dma_0`)**：關閉 Scatter/Gather Engine，開啟 Read Channel（傳送特徵進 IP）與 Write Channel（接收 IP 推論結果）。
  - 加入本週的 **NIDS MLP IP**，執行 `Run Connection Automation` 完成 AXI-Lite 控制匯流排、時脈（`FCLK_CLK0`）與重置訊號連接，並手動確認 `M_AXIS_MM2S → IP Input`、`IP Output → S_AXIS_S2MM` 串流接線正確。
- [ ] **驗證與產生硬體檔案**
  - 執行 **Validate Design**（確認 0 Errors）。
  - 依序執行 `Create HDL Wrapper` → `Generate Bitstream`。
  - 匯出並重新命名兩個檔案至 `hw_overlay/` 資料夾（檔名必須一致）：
    - `nids_mlp.bit`
    - `nids_mlp.hwh`（從 `.gen/sources_1/bd/design_1/hw_handoff/design_1.hwh` 複製）

---

## Step 4：PYNQ-Z2 板端 Python Driver 開發與 F1 驗證
- [ ] **部署 Overlay 與測試資料至板子**
  - 將 `nids_mlp.bit`、`nids_mlp.hwh` 與 `X_test.npy`、`y_test.npy`、`sw_preds.npy` 上傳至 PYNQ-Z2。
- [ ] **撰寫 Python Driver（`nids_driver.py`）**
  - 使用 `pynq.Overlay("nids_mlp.bit")` 載入硬體電路。
  - 使用 `pynq.allocate` 配置連續記憶體緩衝區（CMA Buffer：`in_buffer` 與 `out_buffer`，注意資料型別與定點數格式轉換）。
  - 透過 `dma.sendchannel.transfer(in_buffer)` 與 `dma.recvchannel.transfer(out_buffer)` 驅動硬體加速器並等待 `wait()` 完成。
- [ ] **功能正確性與 F1 一致性比對（First Working Demo）**
  - 將硬體回傳的推論結果與軟體模型預測（`sw_preds.npy`）及真實標籤（`y_test.npy`）比對。
  - 計算並紀錄硬體端 **Accuracy、F1-score 與 Macro F1**，確認與軟體模型一致。
  - 初步量測端到端（含 DMA 傳輸）推論耗時，與 Week 1 A9 軟體基準（Single-flow `327.72 µs`）做初步對照。

---

## Check-in 交付與檢核清單（Deliverables）
- [ ] **Vivado Block Design 完整接線截圖**（顯示 Zynq PS、AXI DMA 與 NIDS IP 連接關係）
- [ ] **Vivado Implementation 資源使用率與時序報告截圖**（LUT / DSP / BRAM / Fmax）
- [ ] **PYNQ-Z2 板端執行終端機 / Jupyter 截圖**（顯示成功載入 Overlay、DMA 傳輸完成，且 **FPGA 硬體 F1 分數與軟體模型一致**）
- [ ] **GitHub 程式碼更新**（包含模型訓練/量化腳本、HLS 設定、`.bit`/`.hwh` 檔與 `nids_driver.py`）
