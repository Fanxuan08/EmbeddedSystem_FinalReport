import os
import sys
import time
import argparse
import numpy as np

BITSTREAM   = "nids_mlp.bit"   # Overlay filename (.hwh must share the same name in the same directory)
DMA_NAME    = "axi_dma_0"      # DMA instance name in Vivado Block Design
N_FEATURES  = 14               # Number of input features per sample

# Hardware uses hls4ml ap_fixed<16,6> (16-bit signed fixed-point, 10 fractional bits)
FRAC_BITS     = 10
FIXED_SCALE   = float(1 << FRAC_BITS)  # 1024.0
IN_DMA_DTYPE  = np.int16               # 14 * 2 bytes = 28 bytes/sample (aligned with 4->28B Data Width Converter)
OUT_DMA_DTYPE = np.uint32              # {16'b0, tdata[15:0]} = 4 bytes/sample (aligned with axis_tlast_gen)
PIPE_DEPTH    = 3                      # Measured hardware dataflow pipeline latency (3 samples)

THRESHOLD     = 0.5            # Override via --threshold when teammate 1 finalizes optimal threshold
DEFAULT_CHUNK = 256            # MUST match BATCH_SIZE synthesized in axis_tlast_gen.v

# Week 1 PYNQ-Z2 ARM Cortex-A9 software baselines
BASELINE_SINGLE_US = 327.72
BASELINE_BATCH_US  = 9.36
BASELINE_ACC       = 0.9758
BASELINE_F1        = 0.5390


def float_to_fixed(arr):
    """Quantize float32 features into int16 raw bits for ap_fixed<16,6>."""
    arr = np.asarray(arr, dtype=np.float32)
    return np.clip(np.round(arr * FIXED_SCALE), -32768, 32767).astype(np.int16)


def fixed_u32_to_float(arr):
    """Extract the lower 16 bits from 32-bit axis_tlast_gen packets and recover float32 probabilities."""
    u32 = np.atleast_1d(np.asarray(arr, dtype=np.uint32))
    low16 = (u32 & np.uint32(0xFFFF)).astype(np.uint16)
    return low16.view(np.int16).astype(np.float32) / FIXED_SCALE


def to_labels(arr, threshold=THRESHOLD):
    """Convert model outputs to 0/1 labels: apply threshold if probabilities, otherwise cast directly."""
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
    """Wrapper for Overlay / DMA / Buffer operations (aligned with ap_fixed<16,6>, Batch TLAST, and 3-sample pipeline depth)."""

    def __init__(self, bitstream, chunk):
        from pynq import Overlay, allocate  # Import only when running on the board

        assert chunk > PIPE_DEPTH, f"chunk ({chunk}) must be greater than PIPE_DEPTH ({PIPE_DEPTH})"

        print(f"[HW] Loading Overlay: {bitstream}")
        self.ol = Overlay(bitstream)
        self.dma = getattr(self.ol, DMA_NAME)
        self.chunk = chunk

        # Batch input buffer: chunk x 14 int16 = chunk x 28 bytes
        self.in_buf  = allocate(shape=(chunk, N_FEATURES), dtype=IN_DMA_DTYPE)
        # Pipeline fill buffer used once during priming: PIPE_DEPTH x 14 int16 = 84 bytes
        self.in_pad  = allocate(shape=(PIPE_DEPTH, N_FEATURES), dtype=IN_DMA_DTYPE)
        # Single-flow padded burst buffer: 1 real sample at row 0 + (chunk - 1) zeros to trigger Batch TLAST
        self.in_one  = allocate(shape=(chunk, N_FEATURES), dtype=IN_DMA_DTYPE)
        self.in_one[:] = 0
        # Batch output buffer: chunk uint32 = chunk x 4 bytes (single S2MM DMA transfer per batch)
        self.out_buf = allocate(shape=(chunk,), dtype=OUT_DMA_DTYPE)

        print(f"[HW] Buffers allocated (batch_tlast_chunk={chunk}, in=int16/28B, out=uint32/4B, pipe_depth={PIPE_DEPTH})")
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
                raise TimeoutError(
                    f"{name} timed out after {timeout} s. "
                    f"Check hardware wiring and verify --chunk matches axis_tlast_gen BATCH_SIZE."
                )

    def _prime_pipeline(self):
        """
        Prime the pipeline and synchronize the Batch TLAST counter:
        Send PIPE_DEPTH + chunk zeros (e.g., 3 + 256 = 259 samples) while receiving 1 full chunk (256 outputs).
        After completion:
          - myproject_0 holds exactly PIPE_DEPTH (3) samples in-flight
          - axis_tlast_gen counter wraps cleanly back to 0
        """
        self.in_pad[:] = 0
        self.in_buf[:] = 0
        self._flush(self.in_pad)
        self._flush(self.in_buf)

        # Arm S2MM first so outputs can drain immediately without backpressure
        self.dma.recvchannel.transfer(self.out_buf)

        # Step 1: Fill the 3-stage pipeline (0 outputs emitted)
        self.dma.sendchannel.transfer(self.in_pad)
        self._wait_timeout(self.dma.sendchannel, timeout=2.0, name="MM2S prime (pipe fill)")

        # Step 2: Stream 1 full chunk of zeros -> emits exactly `chunk` outputs and asserts TLAST once
        self.dma.sendchannel.transfer(self.in_buf)
        self._wait_timeout(self.dma.sendchannel, timeout=2.0, name="MM2S prime (batch align)")
        self._wait_timeout(self.dma.recvchannel, timeout=2.0, name="S2MM prime (batch TLAST)")

        self._invalidate(self.out_buf)
        dummy_out = float(fixed_u32_to_float(self.out_buf[0])[0])
        print(f"[HW] Batch-TLAST pipeline warm-up & health check passed (dummy output={dummy_out:.4f})")

    def infer_one(self, x_q):
        """
        Single-flow end-to-end inference under fixed Batch TLAST:
        Places 1 real feature vector at row 0 of a zero-padded chunk burst (1 DMA round-trip).
        Because PIPE_DEPTH samples were already in-flight, the result lands at out_buf[PIPE_DEPTH].
        """
        if x_q.dtype != IN_DMA_DTYPE:
            x_q = float_to_fixed(x_q)
        self.in_one[0, :] = x_q.reshape(N_FEATURES)
        self._flush(self.in_one)

        self.dma.recvchannel.transfer(self.out_buf)
        self.dma.sendchannel.transfer(self.in_one)
        self.dma.sendchannel.wait()
        self.dma.recvchannel.wait()

        self._invalidate(self.out_buf)
        return float(fixed_u32_to_float(self.out_buf[PIPE_DEPTH])[0])

    def infer_batch(self, X_q):
        """
        True batch streaming inference:
        Each chunk executes a single MM2S + single S2MM DMA transfer (no per-sample wait loop).
        Appends PIPE_DEPTH tail zeros to flush the final samples and aligns indices automatically.
        """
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
                self.in_buf[m:] = 0  # Zero-pad final chunk to trigger Batch TLAST

            self._flush(self.in_buf)
            self.dma.recvchannel.transfer(self.out_buf)
            self.dma.sendchannel.transfer(self.in_buf)
            self.dma.sendchannel.wait()
            self.dma.recvchannel.wait()
            self._invalidate(self.out_buf)

            # Vectorized index alignment accounting for PIPE_DEPTH shift
            dst_start = max(0, start - PIPE_DEPTH)
            dst_end   = min(n, start + self.chunk - PIPE_DEPTH)
            if dst_start < dst_end:
                src_start = dst_start - (start - PIPE_DEPTH)
                src_end   = src_start + (dst_end - dst_start)
                raw_u32[dst_start:dst_end] = self.out_buf[src_start:src_end]

        return fixed_u32_to_float(raw_u32)

    def close(self):
        for b in (self.in_buf, self.in_pad, self.in_one, self.out_buf):
            if hasattr(b, "freebuffer"):
                b.freebuffer()


class MockAccelerator:
    """Mock mode: use software predictions as hardware outputs to verify script logic without the board."""

    def __init__(self, sw_preds):
        print("[MOCK] Running in mock mode: using sw_preds as hardware output (latency numbers are meaningless)")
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


def measure_batch(acc, X_q, warmup_batches=1):
    # Warm up caches before timing full batch
    for _ in range(warmup_batches):
        acc.infer_batch(X_q[:acc.chunk] if hasattr(acc, "chunk") else X_q[:DEFAULT_CHUNK])
    t0 = time.perf_counter()
    out = acc.infer_batch(X_q)
    total = time.perf_counter() - t0
    return out, total * 1e6  # µs


def main(argv=None):
    p = argparse.ArgumentParser(description="PYNQ-Z2 NIDS Batch-DMA accelerator benchmark")
    p.add_argument("--mock", action="store_true", help="Run in mock mode without the FPGA board")
    p.add_argument("--bit", default=BITSTREAM, help="Bitstream filename")
    p.add_argument("--chunk", type=int, default=DEFAULT_CHUNK, help="Batch size (must match axis_tlast_gen BATCH_SIZE)")
    p.add_argument("--single-runs", type=int, default=500, help="Number of single-flow padded burst runs")
    p.add_argument("--threshold", type=float, default=THRESHOLD, help="Classification probability threshold")
    p.add_argument("--sw-probs", default="sw_probs.npy", help="Optional Float32 software probabilities file for error check")
    p.add_argument("--data-dir", default=None, help="Directory containing test data files (defaults to script directory)")
    args = p.parse_args(argv)

    if args.data_dir:
        os.chdir(args.data_dir)
    elif "__file__" in globals():
        os.chdir(os.path.dirname(os.path.abspath(__file__)))

    # ---------- Load data and pre-quantize to ap_fixed<16,6> (int16) ----------
    X_test_f = np.load("X_test.npy").astype(np.float32)
    X_test_q = float_to_fixed(X_test_f)
    y_test   = np.load("y_test.npy").reshape(-1).astype(np.int32)
    sw_raw   = np.load("sw_preds.npy")
    sw_preds = to_labels(sw_raw, args.threshold)
    N = X_test_q.shape[0]
    assert X_test_q.shape[1] == N_FEATURES, f"Expected {N_FEATURES} features, got {X_test_q.shape}"
    assert len(y_test) == N and len(sw_preds) == N, "Sample count mismatch among X_test, y_test, and sw_preds"
    print(f"[DATA] X_test {X_test_q.shape} (int16 ap_fixed<16,6>), y_test {y_test.shape}, sw_preds {sw_preds.shape}, threshold={args.threshold}")

    # Load optional software probabilities for quantization error analysis
    sw_probs = None
    if args.sw_probs and os.path.exists(args.sw_probs):
        sw_probs = np.load(args.sw_probs).reshape(-1).astype(np.float32)
    elif np.issubdtype(sw_raw.dtype, np.floating) and not np.all(np.isin(sw_raw, (0.0, 1.0))):
        sw_probs = sw_raw.reshape(-1).astype(np.float32)

    # ---------- Initialize accelerator ----------
    acc = MockAccelerator(sw_probs if sw_probs is not None else sw_raw) if args.mock else NidsAccelerator(args.bit, args.chunk)

    try:
        # ---------- Single-flow (padded burst) latency ----------
        single_us = measure_single(acc, X_test_q, args.single_runs)
        single_mean = float(np.mean(single_us))
        print(f"[HW] Single-flow burst benchmark done ({single_mean:.2f} µs), running Batch ({N} samples, chunk={args.chunk})...")

        # ---------- Batch inference + latency ----------
        hw_raw, batch_total_us = measure_batch(acc, X_test_q)
        batch_per_us = batch_total_us / N
        batch_throughput = N / (batch_total_us * 1e-6) if batch_total_us > 0 else 0.0
    finally:
        acc.close()

    print(f"[SANITY] First 5 HW output probabilities: {np.round(hw_raw[:5], 4)}")
    if sw_probs is not None and len(sw_probs) == N:
        abs_err = np.abs(hw_raw - sw_probs)
        print(f"[SANITY] First 5 SW output probabilities: {np.round(sw_probs[:5], 4)}")
        print(f"[SANITY] Quantization Prob Error        : MAE={np.mean(abs_err):.6f}, MaxAE={np.max(abs_err):.6f}")

    hw_preds = to_labels(hw_raw, args.threshold)
    np.save("hw_preds.npy", hw_preds)
    np.save("hw_probs.npy", hw_raw)

    # ---------- Metrics ----------
    sw_acc, sw_f1, sw_rep = classification_metrics(y_test, sw_preds)
    hw_acc, hw_f1, hw_rep = classification_metrics(y_test, hw_preds)
    agree = float(np.mean(hw_preds == sw_preds))
    n_diff = int(np.sum(hw_preds != sw_preds))

    print_report("Software (Float32, sw_preds.npy)", sw_acc, sw_f1, sw_rep)
    print_report("Hardware (PYNQ-Z2 FPGA, ap_fixed<16,6>)", hw_acc, hw_f1, hw_rep)

    print("\n----- HW vs SW Agreement -----")
    print(f"Agreement Rate   : {agree * 100:.2f}%  ({n_diff} / {N} mismatches)")
    if n_diff:
        idx = np.where(hw_preds != sw_preds)[0][:10]
        print(f"First mismatched indices: {idx.tolist()}")

    print("\n----- Latency & Throughput -----")
    print(f"Single-flow Burst: {single_mean:.2f} µs  "
          f"(min {np.min(single_us):.2f} / max {np.max(single_us):.2f}, n={len(single_us)}, padded to {args.chunk})")
    print(f"Batch Total Time : {batch_total_us / 1000:.2f} ms  ({N} samples, chunk={args.chunk})")
    print(f"Batch Avg/Sample : {batch_per_us:.3f} µs/flow")
    print(f"Batch Throughput : {batch_throughput:,.1f} samples/sec")
    if batch_per_us > 0:
        print(f"Speedup vs A9 Single ({BASELINE_SINGLE_US} µs) : {BASELINE_SINGLE_US / batch_per_us:.2f}x")
        print(f"Speedup vs A9 Batch  ({BASELINE_BATCH_US} µs)   : {BASELINE_BATCH_US / batch_per_us:.2f}x")

    # ---------- Markdown table ready for report ----------
    print("\n----- Markdown Table -----")
    print("| Metric | Week 1 A9 SW | Week 3 SW Float32 | Week 3 PYNQ-Z2 FPGA (Batch TLAST) |")
    print("|---|---|---|---|")
    print(f"| Accuracy | {BASELINE_ACC:.4f} | {sw_acc:.4f} | {hw_acc:.4f} |")
    print(f"| Macro F1 | {BASELINE_F1:.4f} | {sw_f1:.4f} | {hw_f1:.4f} |")
    print(f"| Batch Avg Latency (µs/flow) | {BASELINE_BATCH_US:.2f} | – | {batch_per_us:.3f} |")
    print(f"| Batch Throughput (samples/sec) | 106,809.2 | – | {batch_throughput:,.1f} |")
    print(f"| Speedup (vs A9 Single {BASELINE_SINGLE_US} µs) | 1.00x | – | {BASELINE_SINGLE_US / batch_per_us:.2f}x |"
          if batch_per_us > 0 else "| Speedup (vs A9 Single) | 1.00x | – | – |")
    print(f"| Speedup (vs A9 Batch {BASELINE_BATCH_US} µs) | 1.00x | – | {BASELINE_BATCH_US / batch_per_us:.2f}x |"
          if batch_per_us > 0 else "| Speedup (vs A9 Batch) | 1.00x | – | – |")
    print(f"| HW/SW Agreement | – | – | {agree * 100:.2f}% |")

    if args.mock:
        print("\n[MOCK] Mock mode complete: metric logic verified; refer to on-board runs for actual latency.")

    return dict(hw_acc=hw_acc, hw_f1=hw_f1, agree=agree,
                single_us=single_mean, batch_us=batch_per_us, throughput=batch_throughput)


if __name__ == "__main__":
    main()