import os
import sys
import time
import argparse
import numpy as np

BITSTREAM   = "nids_mlp.bit"   # Overlay 檔名（.hwh 要同名放同資料夾）
DMA_NAME    = "axi_dma_0"      # Vivado Block Design 裡的 DMA 名稱
N_FEATURES  = 14               # 每筆輸入特徵數

# 硬體採用 hls4ml ap_fixed<16,6>（16-bit 有號定點數，小數位 10 bits）
FRAC_BITS     = 10
FIXED_SCALE   = float(1 << FRAC_BITS)  # 1024.0
IN_DMA_DTYPE  = np.int16               # 14 * 2 bytes = 28 bytes/筆（對齊 4->28B 轉接器）
OUT_DMA_DTYPE = np.uint32              # {16'b0, tdata[15:0]} = 4 bytes/筆（對齊 Subset Converter）
PIPE_DEPTH    = 3                      # 實測硬體 Dataflow 管線延遲為 3 筆

THRESHOLD     = 0.5            # 若組員 1 使用其他閾值，執行時加 --threshold 覆寫
DEFAULT_CHUNK = 256

BASELINE_SINGLE_US = 327.72
BASELINE_ACC       = 0.9758
BASELINE_F1        = 0.5390


def float_to_fixed(arr):
    """將 float32 特徵量化為 ap_fixed<16,6> 的 int16 原始位元。"""
    arr = np.asarray(arr, dtype=np.float32)
    return np.clip(np.round(arr * FIXED_SCALE), -32768, 32767).astype(np.int16)


def fixed_u32_to_float(arr):
    """從 Subset Converter 輸出的 32-bit 封包取低 16-bit，還原為 float32 機率。"""
    u32 = np.atleast_1d(np.asarray(arr, dtype=np.uint32))
    low16 = (u32 & np.uint32(0xFFFF)).astype(np.uint16)
    return low16.view(np.int16).astype(np.float32) / FIXED_SCALE


def to_labels(arr, threshold=THRESHOLD):
    """把模型輸出轉成 0/1 標籤：如果是機率就套閾值，如果已經是整數就直接用。"""
    arr = np.asarray(arr).reshape(-1)
    if np.issubdtype(arr.dtype, np.floating):
        is_prob = not np.all(np.isin(arr, (0.0, 1.0)))
        if is_prob:
            return (arr >= threshold).astype(np.int32)
    return arr.astype(np.int32)


def classification_metrics(y_true, y_pred, classes=(0, 1)):
    y_true = np.asarray(y_true).reshape(-1).astype(np.int32)
    y_pred = np.asarray(y_pred).reshape(-1).astype(np.int32)
    report = {}
    f1s = []
    for c in classes:
        tp = np.sum((y_pred == c) & (y_true == c))
        fp = np.sum((y_pred == c) & (y_true != c))
        fn = np.sum((y_pred != c) & (y_true == c))
        precision = tp / (tp + fp) if (tp + fp) > 0 else 0.0
        recall    = tp / (tp + fn) if (tp + fn) > 0 else 0.0
        f1 = (2 * precision * recall / (precision + recall)
              if (precision + recall) > 0 else 0.0)
        support = int(np.sum(y_true == c))
        report[c] = dict(precision=precision, recall=recall, f1=f1, support=support)
        f1s.append(f1)
    accuracy = float(np.mean(y_true == y_pred))
    macro_f1 = float(np.mean(f1s))
    return accuracy, macro_f1, report


def print_report(title, accuracy, macro_f1, report):
    print(f"\n----- {title} -----")
    print(f"{'class':>8} {'precision':>10} {'recall':>10} {'f1-score':>10} {'support':>9}")
    for c, r in report.items():
        print(f"{c:>8} {r['precision']:>10.4f} {r['recall']:>10.4f} "
              f"{r['f1']:>10.4f} {r['support']:>9d}")
    print(f"Accuracy : {accuracy:.4f}")
    print(f"Macro F1 : {macro_f1:.4f}")


class NidsAccelerator:
    """包住 Overlay / DMA / Buffer 的操作（對齊 ap_fixed<16,6>、單筆 TLAST 與 3 筆管線深度）。"""

    def __init__(self, bitstream, chunk):
        from pynq import Overlay, allocate  # 只在上板時才 import

        print(f"[HW] 載入 Overlay: {bitstream}")
        self.ol = Overlay(bitstream)
        self.dma = getattr(self.ol, DMA_NAME)
        self.chunk = chunk

        # 整批輸入 Buffer：chunk x 14 個 int16 = chunk x 28 bytes
        self.in_buf    = allocate(shape=(chunk, N_FEATURES), dtype=IN_DMA_DTYPE)
        # 管線預熱用單筆 Buffer：1 x 14 個 int16 = 28 bytes
        self.in_single = allocate(shape=(1, N_FEATURES), dtype=IN_DMA_DTYPE)
        # 單筆推論 Buffer：1 筆真實特徵 + PIPE_DEPTH 筆 0 沖洗管線
        self.in_one    = allocate(shape=(1 + PIPE_DEPTH, N_FEATURES), dtype=IN_DMA_DTYPE)
        self.in_one[:] = 0
        # 單筆輸出 Buffer：1 個 uint32 = 4 bytes（因 Subset Converter 每筆拉高 TLAST=1）
        self.out_one   = allocate(shape=(1,), dtype=OUT_DMA_DTYPE)

        print(f"[HW] Buffer 配置完成 (chunk={chunk}, in=int16/28B, out=uint32/4B, pipe_depth={PIPE_DEPTH})")
        self._prime_pipeline()

    @staticmethod
    def _flush(buf):
        if hasattr(buf, "flush"):
            buf.flush()

    @staticmethod
    def _invalidate(buf):
        if hasattr(buf, "invalidate"):
            buf.invalidate()

    @staticmethod
    def _wait_timeout(channel, timeout=2.0, name="DMA"):
        t0 = time.perf_counter()
        while not channel.idle:
            if time.perf_counter() - t0 > timeout:
                raise TimeoutError(f"{name} 等待超過 {timeout} 秒，請檢查硬體連線。")

    def _prime_pipeline(self):
        """預熱管線：先填滿 PIPE_DEPTH 筆虛擬資料並驗證回傳通路，確保後續每次送 1 筆就吐 1 筆。"""
        self.in_single[:] = 0
        self._flush(self.in_single)
        self.dma.recvchannel.transfer(self.out_one)
        for i in range(PIPE_DEPTH + 1):
            self.dma.sendchannel.transfer(self.in_single)
            self._wait_timeout(self.dma.sendchannel, timeout=2.0, name=f"MM2S prime #{i+1}")
        self._wait_timeout(self.dma.recvchannel, timeout=2.0, name="S2MM prime")
        self._invalidate(self.out_one)
        print(f"[HW] 管線預熱與健康檢查通過（dummy 輸出={fixed_u32_to_float(self.out_one)[0]:.4f}）")

    def infer_one(self, x_q):
        """單筆端對端推論：送入 1 筆特徵 + PIPE_DEPTH 筆 0 沖出結果，回傳 float32 機率。"""
        if x_q.dtype != IN_DMA_DTYPE:
            x_q = float_to_fixed(x_q)
        self.in_one[0, :] = x_q.reshape(N_FEATURES)
        self._flush(self.in_one)

        n_steps = 1 + PIPE_DEPTH
        self.dma.recvchannel.transfer(self.out_one)
        self.dma.sendchannel.transfer(self.in_one)

        raw = np.uint32(0)
        for j in range(n_steps):
            self.dma.recvchannel.wait()
            if j == n_steps - 1:
                self._invalidate(self.out_one)
                raw = self.out_one[0]
            else:
                self.dma.recvchannel.transfer(self.out_one)

        self.dma.sendchannel.wait()
        return float(fixed_u32_to_float(raw)[0])

    def infer_batch(self, X_q):
        """整批串流推論：尾端自動補 PIPE_DEPTH 筆 0 沖出最後幾筆結果，並自動對齊索引。"""
        if X_q.dtype != IN_DMA_DTYPE:
            X_q = float_to_fixed(X_q)
        n = X_q.shape[0]
        X_padded = np.vstack([X_q, np.zeros((PIPE_DEPTH, N_FEATURES), dtype=IN_DMA_DTYPE)])
        total_len = n + PIPE_DEPTH
        raw_u32 = np.empty(n, dtype=OUT_DMA_DTYPE)

        for start in range(0, total_len, self.chunk):
            end = min(start + self.chunk, total_len)
            m = end - start
            self.in_buf[:m] = X_padded[start:end]
            if m < self.chunk:
                self.in_buf[m:] = 0  # 補齊 chunk 筆

            self._flush(self.in_buf)
            self.dma.recvchannel.transfer(self.out_one)
            self.dma.sendchannel.transfer(self.in_buf)

            for j in range(self.chunk):
                self.dma.recvchannel.wait()
                sample_idx = start + j - PIPE_DEPTH
                if 0 <= sample_idx < n:
                    self._invalidate(self.out_one)
                    raw_u32[sample_idx] = self.out_one[0]
                if j + 1 < self.chunk:
                    self.dma.recvchannel.transfer(self.out_one)

            self.dma.sendchannel.wait()

        return fixed_u32_to_float(raw_u32)

    def close(self):
        for b in (self.in_buf, self.in_single, self.in_one, self.out_one):
            if hasattr(b, "freebuffer"):
                b.freebuffer()


class MockAccelerator:
    """模擬模式：沒有板子時用軟體預測當作硬體輸出，用來驗證程式邏輯。"""

    def __init__(self, sw_preds):
        print("[MOCK] 模擬模式：以 sw_preds 當作硬體輸出（延遲數字無意義）")
        self.sw = np.asarray(sw_preds).reshape(-1).astype(np.float32)
        self._idx = 0

    def infer_one(self, x):
        v = self.sw[self._idx % len(self.sw)]
        self._idx += 1
        return float(v)

    def infer_batch(self, X):
        return self.sw[:X.shape[0]].copy()

    def close(self):
        pass


def measure_single(acc, X_q, runs, warmup=10):
    runs = min(runs, X_q.shape[0])
    for i in range(warmup):
        acc.infer_one(X_q[i])
    times = np.empty(runs)
    for i in range(runs):
        t0 = time.perf_counter()
        acc.infer_one(X_q[i])
        times[i] = time.perf_counter() - t0
    return times * 1e6  # µs


def measure_batch(acc, X_q):
    t0 = time.perf_counter()
    out = acc.infer_batch(X_q)
    total = time.perf_counter() - t0
    return out, total * 1e6  # µs


def main(argv=None):
    p = argparse.ArgumentParser(description="PYNQ-Z2 NIDS accelerator test")
    p.add_argument("--mock", action="store_true", help="不用板子，模擬模式")
    p.add_argument("--bit", default=BITSTREAM, help="bitstream 檔名")
    p.add_argument("--chunk", type=int, default=DEFAULT_CHUNK, help="每次 DMA 傳幾筆")
    p.add_argument("--single-runs", type=int, default=1000, help="單筆量測次數")
    p.add_argument("--threshold", type=float, default=THRESHOLD, help="分類閾值")
    p.add_argument("--data-dir", default=None, help="資料檔所在資料夾（預設為腳本所在資料夾）")
    args = p.parse_args(argv)

    if args.data_dir:
        os.chdir(args.data_dir)
    elif "__file__" in globals():
        os.chdir(os.path.dirname(os.path.abspath(__file__)))

    # ---------- 讀資料並預先量化為 ap_fixed<16,6> (int16) ----------
    X_test_f = np.load("X_test.npy").astype(np.float32)
    X_test_q = float_to_fixed(X_test_f)
    y_test   = np.load("y_test.npy").reshape(-1).astype(np.int32)
    sw_raw   = np.load("sw_preds.npy")
    sw_preds = to_labels(sw_raw, args.threshold)
    N = X_test_q.shape[0]
    assert X_test_q.shape[1] == N_FEATURES, f"特徵維度應為 {N_FEATURES}，實際 {X_test_q.shape}"
    assert len(y_test) == N and len(sw_preds) == N, "X_test / y_test / sw_preds 筆數不一致"
    print(f"[DATA] X_test {X_test_q.shape} (int16 ap_fixed<16,6>), y_test {y_test.shape}, sw_preds {sw_preds.shape}")

    # ---------- 建立加速器 ----------
    acc = MockAccelerator(sw_raw) if args.mock else NidsAccelerator(args.bit, args.chunk)

    try:
        # ---------- Single-flow 延遲 ----------
        single_us = measure_single(acc, X_test_q, args.single_runs)
        single_mean = float(np.mean(single_us))
        print(f"[HW] Single-flow 測速完成 ({single_mean:.2f} µs)，開始執行 Batch ({N} 筆)...")

        # ---------- Batch 推論 + 延遲 ----------
        hw_raw, batch_total_us = measure_batch(acc, X_test_q)
        batch_per_us = batch_total_us / N
    finally:
        acc.close()

    print(f"[SANITY] 硬體前 5 筆輸出機率: {np.round(hw_raw[:5], 4)}")
    hw_preds = to_labels(hw_raw, args.threshold)
    np.save("hw_preds.npy", hw_preds)

    # ---------- 指標 ----------
    sw_acc, sw_f1, sw_rep = classification_metrics(y_test, sw_preds)
    hw_acc, hw_f1, hw_rep = classification_metrics(y_test, hw_preds)
    agree = float(np.mean(hw_preds == sw_preds))
    n_diff = int(np.sum(hw_preds != sw_preds))

    print_report("Software (Float32, sw_preds.npy)", sw_acc, sw_f1, sw_rep)
    print_report("Hardware (PYNQ-Z2 FPGA, ap_fixed<16,6>)", hw_acc, hw_f1, hw_rep)

    print("\n----- HW vs SW 一致性 -----")
    print(f"一致率   : {agree * 100:.2f}%  （不一致 {n_diff} / {N} 筆）")
    if n_diff:
        idx = np.where(hw_preds != sw_preds)[0][:10]
        print(f"前幾個不一致的 index: {idx.tolist()}")

    print("\n----- 延遲 -----")
    print(f"Single-flow 平均 : {single_mean:.2f} µs  "
          f"(min {np.min(single_us):.2f} / max {np.max(single_us):.2f}, n={len(single_us)})")
    print(f"Batch 總時間     : {batch_total_us / 1000:.2f} ms  ({N} 筆, chunk={args.chunk})")
    print(f"Batch 平均每筆   : {batch_per_us:.3f} µs")
    if single_mean > 0:
        print(f"Speedup (Single) : {BASELINE_SINGLE_US / single_mean:.2f}x  (vs A9 {BASELINE_SINGLE_US} µs)")
    if batch_per_us > 0:
        print(f"Speedup (Batch)  : {BASELINE_SINGLE_US / batch_per_us:.2f}x")

    # ---------- 可直接貼進報告的 Markdown 表格 ----------
    print("\n----- Markdown 表格 -----")
    print("| 項目 | Week 1 A9 軟體 | Week 2 軟體 Float32 | PYNQ-Z2 FPGA |")
    print("|---|---|---|---|")
    print(f"| Accuracy | {BASELINE_ACC:.4f} | {sw_acc:.4f} | {hw_acc:.4f} |")
    print(f"| Macro F1 | {BASELINE_F1:.4f} | {sw_f1:.4f} | {hw_f1:.4f} |")
    print(f"| Single-flow 延遲 (µs) | {BASELINE_SINGLE_US} | – | {single_mean:.2f} |")
    print(f"| Batch 平均延遲 (µs/筆) | – | – | {batch_per_us:.3f} |")
    print(f"| Speedup (Single) | 1x | – | {BASELINE_SINGLE_US / single_mean:.2f}x |"
          if single_mean > 0 else "| Speedup (Single) | 1x | – | – |")
    print(f"| HW/SW 一致率 | – | – | {agree * 100:.2f}% |")

    if args.mock:
        print("\n[MOCK] 模擬模式完成：指標邏輯正常；延遲數字請以上板實測為準。")

    return dict(hw_acc=hw_acc, hw_f1=hw_f1, agree=agree,
                single_us=single_mean, batch_us=batch_per_us)


if __name__ == "__main__":
    main()