# Week 3 Todo List：Optimize, Benchmark & Final Delivery（效能加速突破、模型調優與專題結案）

> **本週核心目標（Week 3 Goal）：** 針對 Week 2 找出的兩大瓶頸進行全面最佳化——(1) **硬體／DMA 端**：將每筆拉高 `TLAST = 1` 改為 **Batch `TLAST` 控制**，消除 20,000 次 Python DMA API 呼叫開銷，並完成 `ReuseFactor` 設計空間探索（DSE），實現真正超越 ARM Cortex-A9 的推論加速；(2) **模型端**：改善 CIDDS-001 類別不平衡問題，大幅拉升 Class 0 Recall 與整體 Macro F1；最後完成 **IEEE 最終書面報告、簡報、實機 Demo 與 GitHub 收尾**。  
> **最終交付標準：** PYNQ-Z2 端對端推論速度顯著超越 Week 2 版本並達成明顯加速、HW/SW 預測一致率維持 `≥ 99%`、Macro F1 顯著提升，並備齊完整實驗圖表、最終報告、簡報與 Demo 備案影片。  
> **目前進度狀態：** 🚧 **進行中（Week 2 End-to-End 基準已完成：HW/SW 一致率 `99.55%`、Macro F1 `0.5616`、Batch `593.767 µs/筆`）**。

---

## 團隊分工總覽（Team Division of Labor）

| 成員 | 負責模組 | 本週核心交付項目 |
| :--- | :--- | :--- |
| **組員 1** | 模型調優與軟體基準 | Class 0 類別不平衡調優（`class_weight` / Threshold Sweep）、最終版 `.keras` 權重與 `sw_preds.npy`、軟體端分類分析圖 |
| **蘇芃瑄** | HLS / Vivado 硬體加速架構 | Batch `TLAST` 硬體計數器 IP、`hls4ml` DSE 實驗（`ReuseFactor` / 位元寬度權衡）、最終版 `nids_mlp_opt.{bit,hwh}` 與上板除錯 |
| **組員 2** | 板端 Driver、基準圖表與報告整合 | 支援整批 DMA 接收的新版 `nids_driver.py`、`chunk` 吞吐量量測、實驗視覺化圖表、IEEE Final Report、Final Slides 與 Demo 錄影 |

---

## Step 1：模型類別不平衡調優與精度提升【負責：組員 1】
> *目標：解決目前 Class 0 Recall 過低（SW `0.0394` / HW `0.0809`）導致 Macro F1 停留在 `0.53–0.56` 的問題，且維持輕量化架構（參數量不暴增）以利 FPGA 部署。*

- [ ] **類別不平衡訓練策略調整**
  - 維持 `14 -> 32 -> 16 -> 1`（`1,025` 參數）輕量化架構（或比較微幅調整隱藏層寬度之影響）。
  - 導入 `class_weight`（或 Focal Loss / SMOTE 過採樣）重新訓練模型，紀錄不同權重組合下之 Accuracy、Class 0 Recall 與 Macro F1。
- [ ] **決策閾值掃描（Threshold Sweep）**
  - 在驗證集上掃描分類閾值（例如 `0.10 ~ 0.90`），找出 Macro F1 最佳化且不嚴重犧牲整體 Accuracy 的最佳 `THRESHOLD`（後續傳入 `nids_driver.py --threshold`）。
- [ ] **（加分項，呼應參考論文 Hoxha et al.）模型壓縮探索**
  - 評估權重剪枝（Pruning）或較低位寬定點數量化對 Macro F1 的影響，作為報告中與參考文獻對照之討論依據。
- [ ] **匯出最終版模型與交接檔**
  - 交付最終版 `nids_mlp_opt.keras`、最佳 `THRESHOLD` 數值、更新版 `board_test_data/sw_preds.npy`，以及與 Week 2 相同切分之 `X_test.npy` / `y_test.npy`（確保前後週數據可公平對比）。

---

## Step 2：硬體端核心加速突破 — Batch `TLAST` 與設計空間探索（DSE）【負責：蘇芃瑄】
> *目標：徹底消除 Week 2 因「每輸出 1 筆就拉高 `TLAST = 1`」造成 Python 逐筆呼叫 DMA 的軟體瓶頸，並善用目前充裕的 FPGA 資源（Week 2 僅使用 LUT `12.95%`、DSP `29.55%`）進行加速權衡。*

### 2.1 解除 DMA 吞吐量瓶頸：Batch `TLAST` 硬體控制
- [ ] **設計並整合 Batch `TLAST` Counter 模組（取代原 `Subset Converter` 固定 `TLAST = 1`）**
  - 撰寫輕量級 Verilog AXI4-Stream 轉接模組（`axis_tlast_gen.v`）打包為 Vivado IP（或於 Block Design 串接）：
    - 保留原本功能：將 `myproject_0/layer7_out` 之 16-bit 零擴充為 32-bit（`{16'b0, s_axis_tdata}`）。
    - 新增計數器邏輯：每完成 `BATCH_SIZE` 筆有效握手（`tvalid && tready`）時才拉高一次 `m_axis_tlast = 1`（例如 `BATCH_SIZE = 256` 或 `1024`，亦可透過 AXI-GPIO / AXI-Lite 動態設定長度）。
  - 於 Vivado Block Design 取代原本的 `axis_subset_converter_0`，確認 `Validate Design` 為 `0 Errors / 0 Critical Warnings`。
  - *(開發策略：先用 Week 2 舊權重驗證 Batch `TLAST` 與整批 DMA 接收無誤，待組員 1 交付最終模型後直接套用同一架構產出最終 Bitstream。)*

### 2.2 `hls4ml` 設計空間探索（Design Space Exploration, DSE）
- [ ] **比較至少 3 組硬體參數配置（整理成 DSE 比較表放進最終報告）**
  - 基準組（Week 2）：`ap_fixed<16,6>`, `Strategy="Resource"`, `ReuseFactor=16`（LUT `12.95%`, DSP `29.55%`, WNS `1.088 ns`）。
  - 加速組 A（降低重用係數）：`ap_fixed<16,6>`, `ReuseFactor=8` 或 `4`（換取更低 HLS Latency / Initiation Interval）。
  - 壓縮組 B（選做，降低量化位寬）：例如 `ap_fixed<12,4>` 或 `ap_fixed<16,6>` 搭配 `Strategy="Latency"`，觀察資源、時序（WNS）與 HW/SW 一致率變化。
- [ ] **導入最終版權重並產出最終 Overlay**
  - 使用 `convert_new_model.py` 轉換組員 1 的最終版 `nids_mlp_opt.keras` → 重新執行 Vitis HLS 合成與 IP 匯出 → Vivado `Refresh All` & `Generate Bitstream`。
  - 匯出最終硬體檔至 `hls_nids/hw_overlay/`（`nids_mlp_opt.bit`、`nids_mlp_opt.hwh`），並留存最終 **Block Design、Post-Implementation Utilization 與 Timing Summary（WNS / TNS）截圖**。

---

## Step 3：PYNQ-Z2 驅動升級與完整效能基準量測【負責：組員 2（蘇芃瑄協助上板驗證）】
> *目標：將 `nids_driver.py` 升級為真正的整批 DMA 傳輸模式，量測各批次大小下的真實加速倍率，並確認功能與精度無誤。*

- [ ] **升級 `nids_driver.py` 支援整批 `S2MM` 接收**
  - 將輸出 CMA Buffer 由單筆 `out_one = allocate((1,), uint32)` 改為整批 `out_buf = allocate((chunk,), uint32)`（其中 `chunk` 對齊硬體 `BATCH_SIZE`）。
  - 修改 `infer_batch()`：每個 `chunk` 僅呼叫 **1 次** `dma.recvchannel.transfer(out_buf)`、**1 次** `dma.sendchannel.transfer(in_buf)` 與雙通道 `wait()`，徹底移除原本的 `for j in range(chunk):` 逐筆等待迴圈。
  - 重新確認並校正管線預熱（`_prime_pipeline()`）與尾端 `PIPE_DEPTH` 補零沖洗邏輯，確保輸出索引零錯位、20,000 筆 HW/SW 一致率維持 `≥ 99%`。
- [ ] **完整板端基準測試（Benchmarking）**
  - 紀錄以下四組完整對比數據：
    1. **Week 1 ARM Cortex-A9 純軟體基準**（Single-flow `327.72 µs`、Batch `9.36 µs/flow`）。
    2. **Week 2 PYNQ-Z2 FPGA（逐筆 `TLAST = 1`）**（Single-flow `2908.13 µs`、Batch `593.767 µs/flow`）。
    3. **Week 3 PYNQ-Z2 FPGA（Batch `TLAST` + 調優後模型）**（量測 `chunk = 64 / 256 / 1024 / 4096` 或硬體支援之批次大小的平均延遲 `µs/flow` 與吞吐量 `samples/sec`）。
  - 套用組員 1 之最佳 `THRESHOLD`，驗證並截圖保存最終 20,000 筆分類報告（Accuracy、Macro F1、Class 0/1 Precision & Recall、HW/SW 一致率與 Speedup）。

---

## Step 4：實驗圖表、IEEE 最終報告、簡報與 Demo 收尾【負責：組員 2 主導，全員共編】

### 4.1 實驗視覺化圖表（Matplotlib，高解析度 PNG 匯出）
- [ ] **圖表 1（效能加速對比圖）**：ARM Cortex-A9 vs. Week 2 FPGA（逐筆 TLAST）vs. Week 3 FPGA（Batch TLAST）之平均延遲（對數尺度）與吞吐量長條圖。
- [ ] **圖表 2（硬體 DSE 權衡圖）**：不同 `ReuseFactor` / 量化設定下之 FPGA 資源使用率（LUT / FF / DSP / BRAM %）與推論延遲比較圖。
- [ ] **圖表 3（分類效能對比圖）**：調優前後（Week 2 vs. Week 3）與 SW vs. HW 之 Confusion Matrix 及 Macro F1 提升對比圖。

### 4.2 書面報告與口頭簡報
- [ ] **最終書面報告（Final Report — IEEE 格式）**
  - 整合 Week 1～Week 3 全程內容：Abstract、Introduction & Literature Review（引用 Hoxha et al. [1]）、System Architecture（Block Design + Batch `TLAST` 設計）、Model Optimization & Quantization、Experimental Results（含 Utilization、Timing WNS、DSE、Accuracy/Macro F1、Latency/Throughput/Speedup 與瓶頸分析）、Conclusion & Future Work、References。
  - 全文統一英文專有名詞、單位（`µs`、`ms`、`ns`）、圖表編號與數據一致性檢查（避免圖片與內文數字落差）。
- [ ] **最終口頭簡報（Final Presentation Slides）**
  - 精簡架構：動機與文獻 → 軟硬體系統架構（重點講解 Week 2 除錯 `PIPE_DEPTH=3` 與 Week 3 Batch `TLAST` 加速突破）→ DSE 與實測數據對比 → Live Demo → 總結。
  - 準備常見教授提問 Q&A（如為何選 `ap_fixed<16,6>`、為何 Week 2 比 A9 慢而 Week 3 變快、為何關注 Macro F1 而非只看 Accuracy）。

### 4.3 實機 Demo 與 GitHub 專案收尾
- [ ] **Live Demo 彩排與備案影片**
  - 在 PYNQ-Z2 實機完整跑通最終版 `python3 nids_driver.py`，確認開機連線與執行流程穩定。
  - **預錄一段 1～2 分鐘的實機執行螢幕錄影（MP4）**作為現場網路或板子異常時的備案。
- [ ] **GitHub Repository 整理與推播**
  - 更新根目錄 `README.md`（含專案架構圖、環境需求、重現步驟與最終實測成果表）。
  - 確認所有最終版程式碼（`convert_new_model.py`、`axis_tlast_gen.v`、`nids_driver.py`、`hw_overlay/nids_mlp_opt.{bit,hwh}` 與圖表）皆已 commit 並 push，且無誤傳大型未追蹤暫存檔。

---

## Week 3 最終驗收目標表（Target Milestones）

| 驗收指標 | Week 1 A9 軟體基準 | Week 2 FPGA（未優化） | Week 3 最終驗收目標 |
| :--- | :---: | :---: | :---: |
| **Accuracy** | `0.9758` | `0.9740` | 維持高準確率（與調優後 SW 一致） |
| **Macro F1** | `0.5390` | `0.5616` | **顯著提升**（改善 Class 0 Recall） |
| **HW / SW 一致率** | – | `99.55%` | **`≥ 99.0%`** |
| **Batch 平均延遲 (µs/flow)** | `9.36` *(Single: `327.72`)* | `593.767` | **大幅低於 A9 Single-flow (`327.72 µs`)，朝逼近或超越 Batch 邁進** |
| **FPGA 資源與時序** | – | LUT `12.95%` / DSP `29.55%` / WNS `1.088 ns` | 所有資源 `< 80%` 且 **0 Failing Endpoints**（WNS `> 0`） |

---

## Final Check-in 交付檢核清單（Final Deliverables）
- [ ] 最佳化後之 NIDS MLP 模型、最佳閾值與軟體混淆矩陣（組員 1）
- [ ] Batch `TLAST` 硬體設計、DSE 比較表與最終版 `nids_mlp_opt.{bit,hwh}`（蘇芃瑄）
- [ ] 升級版整批 DMA `nids_driver.py` 與板端 20,000 筆實測終端機截圖（組員 2 & 蘇芃瑄）
- [ ] 完整實驗對比圖表（加速比、DSE Trade-off、Confusion Matrix）（組員 2）
- [ ] IEEE 格式 Final Report PDF 與 Final Presentation Slides（全員）
- [ ] 實機 Live Demo 準備完成 + 備案錄影檔 + GitHub `README.md` 同步（全員）
