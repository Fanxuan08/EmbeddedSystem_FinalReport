# Week 3 Todo List：Optimize, Benchmark & Final Delivery（效能加速突破、模型調優與專題結案）

> **本週核心目標（Week 3 Goal）：** 針對 Week 2 找出的兩大瓶頸進行全面最佳化——(1) **硬體／DMA 端**：將每筆拉高 `TLAST = 1` 改為 **Batch `TLAST` 控制**，消除 20,000 次 Python DMA API 呼叫開銷，實現真正超越 ARM Cortex-A9 的推論加速；(2) **模型與量化端**：改善 CIDDS-001 類別不平衡問題，大幅拉升 Class 0 Recall 與整體 Macro F1，並解決定點量化造成之決策邊界偏移；最後完成 **IEEE 最終書面報告、簡報、實機 Demo 與 GitHub 收尾**。  
> **最終交付標準：** PYNQ-Z2 端對端推論速度顯著超越 Week 2 與 ARM Cortex-A9 基準、HW/SW 預測一致率維持 `≥ 99%`、Macro F1 顯著提升，並備齊完整實驗圖表、最終報告、簡報與 Demo 備案影片。  
> **目前進度狀態：** ✅ **核心軟硬體最佳化與上板實測已完成（HW/SW 一致率 `99.31%`、Macro F1 `0.7963`、Batch `1.989 µs/筆`、吞吐量 `502,777.7 samples/sec`、相對 A9 Single 加速 `164.77×` / A9 Batch 加速 `4.71×`）；🚧 進行最後報告、簡報、Demo 影片與 GitHub 彙整收尾。**

---

## 團隊分工總覽（Team Division of Labor）

| 成員 | 負責模組 | 本週核心交付項目 | 目前狀態 |
| :--- | :--- | :--- | :---: |
| **組員 1** | 模型調優與軟體基準 | Class 0 類別不平衡調優（`run 43`、最佳門檻 `0.315`）、最終版 `nids_mlp_opt.keras` 與 `board_test_data/*.npy`、軟體端分類分析圖 | ✅ 模型與測資已交付 |
| **蘇芃瑄** | HLS / Vivado 硬體加速架構 | Batch `TLAST` 硬體計數器 IP（`axis_tlast_gen_0`, `BATCH_SIZE=1024`）、最終版 `nids_mlp_final_1024.{bit,hwh}`、上板驗證、量化偏移診斷與門檻校正、Vivado 資源／時序／功耗報告 | ✅ 已完成 |
| **組員 2** | 板端 Driver、基準圖表與報告整合 | 整批 DMA 版 `nids_driver.py`、`results.csv` 與實驗視覺化圖表、IEEE Final Report、Final Slides 與 Demo 錄影 | 🚧 報告與簡報整合中 |

---

## Step 1：模型類別不平衡調優與精度提升【負責：組員 1】
> *目標：解決 Week 2 Class 0 Recall 過低（SW `0.0394` / HW `0.0809`）導致 Macro F1 停留在 `0.53–0.56` 的問題，且維持輕量化架構以利 FPGA 部署。*

- [x] **類別不平衡訓練策略調整**
  - 完成最終優化模型 `run 43`（`nids_mlp_opt.keras`），維持輕量化全連接層架構（14 維輸入，支援 PYNQ-Z2 低資源部署）。
  - 成功大幅拉升少數類別辨識能力：Class 0 Recall 由 `0.0394` 提升至 **`0.7692`**，軟體 Macro F1 由 `0.5318` 躍升至 **`0.8118`**，Accuracy 維持 **`0.9776`**。
- [x] **決策閾值掃描（Threshold Sweep）**
  - 找出最佳軟體分類門檻 **`THRESHOLD = 0.315`**，在維持高整體 Accuracy 下顯著最佳化 Macro F1。
- [ ] **（加分項，呼應參考論文 Hoxha et al.）模型壓縮探索**
  - 整理 `ap_fixed<16,6>` 定點量化與文獻方法之精度／資源權衡討論，納入書面報告 Related Work 與 Discussion 章節。
- [x] **匯出最終版模型與交接檔**
  - 已交付最終版 `nids_mlp_opt.keras`、最佳門檻 `0.315`，以及同切分 20,000 筆測試資料（`X_test.npy`、`y_test.npy`、`sw_preds.npy`、`sw_probs.npy`；Class 0 = 507 筆、Class 1 = 19,493 筆）。

---

## Step 2：硬體端核心加速突破 — Batch `TLAST` 與最終模型部署【負責：蘇芃瑄】
> *目標：徹底消除 Week 2 因「每輸出 1 筆就拉高 `TLAST = 1`」造成 Python 逐筆呼叫 DMA 的軟體瓶頸，將最終優化模型部署上板並完成資源、時序、功耗與量化精度驗證。*

### 2.1 解除 DMA 吞吐量瓶頸：Batch `TLAST` 硬體控制
- [x] **設計並整合 Batch `TLAST` Counter 模組（取代原 `Subset Converter` 固定 `TLAST = 1`）**
  - 完成自訂 Verilog AXI4-Stream 模組 `axis_tlast_gen_0`（`axis_tlast_gen_v1_0`）：保留 16-bit 轉 32-bit 零擴充，並於每累積 **`BATCH_SIZE = 1024`** 筆有效握手時才拉高一次 `m_axis_tlast = 1`。
  - 搭配 `axi_dma_0` 設定 **23-bit Buffer Length**、`axis_dwidth_converter_0` 與 `xlconstant_0`（常駐拉高 `ap_start` 實現連續管線推論）。
  - 於 Vivado Block Design 驗證通過 **`0 Errors`**。

### 2.2 最終版模型 HLS 轉換、實作與硬體指標驗證
- [x] **導入最終版 `run 43` 權重並產出最終 Overlay**
  - 以 `convert_new_model.py` 載入 `nids_mlp_opt.keras`，沿用最優資源配置（`ap_fixed<16,6>`, `Strategy="Resource"`, `ReuseFactor=16`, `io_stream`）產出 `nids_ip_prj_final`。
  - 完成 Vitis HLS C Synthesis & IP Export、Vivado 清除舊 IP 快取並重新合成與 `Generate Bitstream`，產出最終版 **`nids_mlp_final_1024.bit`** 與 **`nids_mlp_final_1024.hwh`**。
- [x] **留存最終 Vivado 硬體實作報告與截圖（4 張）**
  - **Block Design**：完整 PS + AXI-DMA + `axis_dwidth_converter_0` + `myproject_0` + `axis_tlast_gen_0` 架構圖。
  - **Post-Implementation Utilization**：Slice LUTs **`6,960` (`13.08%`)**、Slice Registers **`9,661` (`9.08%`)**、Slices **`3,671` (`27.60%`)**、BRAM **`2` (`1.43%`)**、DSPs **`65` (`29.55%`)**。
  - **Timing Summary (@ 100 MHz)**：Setup **WNS `+1.577 ns`** / TNS `0.000 ns`、Hold **WHS `+0.020 ns`** / THS `0.000 ns`、WPWS `+3.750 ns`，**`0 Failing Endpoints`**（理論 $f_{\max} \approx 118.72\text{ MHz}$）。
  - **Power Summary**：Total On-Chip Power **`1.614 W`**（Dynamic `1.474 W`：PS7 `1.256 W`、**PL 加速器動態功耗僅 `0.218 W`**；Static `0.140 W`），結溫 **`43.6 °C`**；全晶片能效 **`311,510 samples/sec/W`**（`3.21 µJ/flow`），純 PL 能效 **`2,306,320 samples/sec/W`**（`0.43 µJ/flow`）。
- [x] **權衡與設計空間分析整理（供報告 Trade-offs 章節）**
  - 完成「逐筆 `TLAST=1`（Week 2）vs. 批次 `BATCH_SIZE=1024`（Week 3）」之吞吐／單筆延遲權衡，以及 `ReuseFactor=16` 低資源預留（>70% 剩餘空間）與 `ap_fixed<16,6>` 量化精度分析。

---

## Step 3：PYNQ-Z2 驅動升級、量化診斷與完整效能基準量測【負責：組員 2 & 蘇芃瑄】
> *目標：將 `nids_driver.py` 升級為整批 DMA 傳輸模式，量測真實加速倍率並確認 20,000 筆分類精度與一致率達標。*

- [x] **升級 `nids_driver.py` 支援整批 `S2MM` 接收**
  - 完成 `chunk = 1024` 整批 CMA Buffer 分配（`in=int16/28B`, `out=uint32/4B`, `pipe_depth=3`）與單次雙通道 DMA 傳輸，消除 Python 逐筆等待迴圈並通過預熱健康檢查。
- [x] **量化偏移診斷與零成本門檻校正（Post-Quantization Threshold Calibration）**
  - 發現 `ap_fixed<16,6>` 整體平均誤差僅 `MAE = 0.017717`，但多層定點截斷使 Class 0 機率中位數微幅右移（`0.2980 → 0.3242`），跨越原軟體門檻 `0.315` 導致未校正 HW Macro F1 降至 `0.6636`（一致率 `98.47%`）。
  - 透過零硬體資源開銷之門檻校正（`0.315 → 0.325`），將 HW Macro F1 救回 **`0.7963`**（Class 0 Recall **`0.7732`**、Accuracy **`0.9745`**）、HW/SW 一致率拉升至 **`99.31%`**（僅 138 / 20,000 筆差異）。
  - 定位殘餘誤差根源：20,000 筆樣本中僅 **16 筆（`0.08%`）** 觸發 `ap_fixed<16,6>` 範圍 `[-32, 32)` 溢位回繞（4 筆輸入 `|X| >= 32`、12 筆中間層累加溢位），作為報告限制與未來改進（Input Clipping / `AP_SAT`）之具體依據。
- [x] **完整板端基準測試與實測紀錄保存**
  - 已完成並留存 `final_run.txt`（未校正 `t=0.315`）、`final_run_cal.txt`（校正後 `t=0.325`），達成 Batch Total **`39.78 ms`**、平均延遲 **`1.989 µs/flow`**、吞吐量 **`502,777.7 samples/sec`**（對比 A9 Single 加速 **`164.77×`**、對比 A9 Batch 加速 **`4.71×`**）。

---

## Step 4：實驗圖表、IEEE 最終報告、簡報與 Demo 收尾【負責：組員 2 主導，全員共編】

### 4.1 實驗原始數據與視覺化圖表（300 DPI PNG）
- [ ] **匯出標準彙整數據與輸入／輸出範例**
  - 於板端匯出 `results.csv` 與代表性樣本 `io_examples.csv`（含正常類別、攻擊類別與溢位邊界案例）。
  - 於 Vivado 匯出 `design_1.tcl`、`create_project.tcl` 與文字版 `utilization_report.txt`、`timing_report.txt`、`power_report.txt`。
- [ ] **產出最終報告與簡報圖表（Matplotlib）**
  - 圖表 1：推論吞吐量與加速比對比圖（A9 Single vs. A9 Batch vs. Week 2 FPGA vs. Week 3 FPGA `chunk=1024`）。
  - 圖表 2：分類效能與門檻校正對比圖（Week 1 Baseline vs. SW Float32 vs. FPGA Uncalibrated vs. FPGA Calibrated 之 Accuracy / Macro F1）。
  - 圖表 3：PYNQ-Z2 資源使用率（LUT / FF / Slice / BRAM / DSP %）與晶片功耗組成圖（PS7 vs. PL Dynamic vs. Static）。

### 4.2 書面報告與口頭簡報
- [ ] **最終書面報告（Final Report — IEEE 格式）**
  - 完整收錄：Abstract & Keywords、Introduction、Related Work、Proposed Method（Block Design + Batch `TLAST` + 門檻校正）、Experimental Methodology、Results and Discussion（實測總表、圖表、Trade-offs 與 `ap_fixed<16,6>` 溢位限制）、Conclusion and Future Work、References。
  - 全文核對單位（`µs`、`ms`、`ns`、`W`）、圖表編號與數據一致性。
- [ ] **最終口頭簡報（Final Presentation Slides）**
  - 完成精簡系統資料流架構圖、Week 2 → Week 3 效能突破對比頁、量化誤差診斷與門檻校正亮點頁、Vivado 硬體資源／時序／功耗總覽頁，以及教授 Q&A 預演。

### 4.3 實機 Demo 與 GitHub 專案收尾
- [ ] **Live Demo 彩排與備案影片**
  - 拍攝 PYNQ-Z2 實體硬體接線實作照片，並彩排現場 3 分鐘 Demo（依序展示 `t=0.315` 與 `t=0.325` 即時上板對比）。
  - 錄製 60～90 秒 1080p MP4 系統展示影片（實體板子特寫 + 終端機即時推論 + Vivado 報告摘要）。
- [ ] **GitHub Repository 整理與原始碼壓縮檔打包**
  - 更新根目錄 `README.md`（含環境需求、逐步執行教學與最終數據總表）與 `.gitignore`，將最終版程式碼、模型、`.bit`/`.hwh`、`.tcl`、佐證報告與圖表 commit & push 至 GitHub，並產出繳交用壓縮檔。

---

## Week 3 最終驗收成果對照表（Target vs. Achieved）

| 驗收指標 | Week 1 A9 軟體基準 | Week 2 FPGA（逐筆 `TLAST=1`） | Week 3 SW Float32 (`run 43`, $t=0.315$) | Week 3 FPGA 實測（未校正 $t=0.315$） | **Week 3 FPGA 最終成果（校正 $t=0.325$）** | 驗收結果 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Accuracy** | `0.9758` | `0.9740` | `0.9776` | `0.9658` | **`0.9745`** | ✅ 達標 |
| **Macro F1** | `0.5390` | `0.5616` | `0.8118` | `0.6636` | **`0.7963`** | ✅ 顯著提升 (`+0.2347`) |
| **Class 0 Recall** | – | `0.0809` | `0.7692` | `0.3550` | **`0.7732`** | ✅ 超越 SW 基準 |
| **HW / SW 一致率** | – | `99.55%` | – | `98.47%` | **`99.31%`** | ✅ 達標 (`≥ 99%`) |
| **Batch 平均延遲 (µs/flow)** | `9.36` *(Single: `327.72`)* | `593.767` | – | `1.983` | **`1.989`** | ✅ 超越 A9 Batch |
| **吞吐量 (samples/sec)** | `106,809.2` *(Single: `3,051.4`)* | `1,684.2` | – | `504,170.1` | **`502,777.7`** | ✅ 突破 50 萬筆/秒 |
| **加速比 (vs. A9 Single / Batch)** | `1.00× / 1.00×` | `0.55× / 0.02×` | – | `165.23× / 4.72×` | **`164.77× / 4.71×`** | ✅ 達標 |
| **FPGA 資源使用率** | – | LUT `12.95%` / DSP `29.55%` | – | – | **LUT `13.08%` / FF `9.08%` / BRAM `1.43%` / DSP `29.55%`** | ✅ 遠低於 80% |
| **時序與功耗 (@ 100 MHz)** | – | WNS `+1.088 ns` | – | – | **WNS `+1.577 ns` (0 Fail) / Total `1.614 W` (PL `0.218 W`)** | ✅ 零違規、低功耗 |

---

## Final Check-in 交付檢核清單（Final Deliverables）
- [x] 最佳化後之 NIDS MLP 模型（`run 43`）、最佳軟體門檻（`0.315`）與測試集交接檔（組員 1）
- [x] Batch `TLAST`（`1024`）硬體設計、最終版 `nids_mlp_final_1024.{bit,hwh}` 與 Vivado 4 張核心報告截圖（蘇芃瑄）
- [x] 升級版整批 DMA `nids_driver.py`、量化偏移診斷／門檻校正（`0.325`）與板端 20,000 筆實測紀錄（組員 2 & 蘇芃瑄）
- [ ] `results.csv`、`io_examples.csv`、Vivado `.tcl`/`.txt` 佐證報告與 Matplotlib 統計圖表（組員 2 & 蘇芃瑄）
- [ ] IEEE 格式 Final Report PDF 與 Final Presentation Slides（全員）
- [ ] 實體硬體照、Live Demo 彩排、60～90 秒備案錄影檔、專案壓縮檔與 GitHub `README.md` 同步（全員）