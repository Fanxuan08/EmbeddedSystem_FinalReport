import time
import numpy as np

# 1. 載入權重與測試資料
w = np.load("mlp_weights.npz")
W0, b0 = w["W0"], w["b0"]
W1, b1 = w["W1"], w["b1"]
W2, b2 = w["W2"], w["b2"]

X_test = np.load("X_test.npy").astype(np.float32)
y_test = np.load("y_test.npy")

# 2. 與 scikit-learn MLPClassifier 完全相同的推論計算
def predict(x):
    h1 = np.maximum(0.0, x @ W0 + b0)
    h2 = np.maximum(0.0, h1 @ W1 + b1)
    logits = h2 @ W2 + b2
    return (logits.ravel() > 0.0).astype(np.int32)

def calc_macro_f1(y_true, y_pred):
    f1s = []
    for c in (0, 1):
        tp = np.sum((y_true == c) & (y_pred == c))
        fp = np.sum((y_true != c) & (y_pred == c))
        fn = np.sum((y_true == c) & (y_pred != c))
        denom = 2 * tp + fp + fn
        f1s.append((2 * tp / denom) if denom > 0 else 0.0)
    return sum(f1s) / 2.0

# 3. 批次推論測試 (20,000 筆)
t0 = time.perf_counter()
y_pred = predict(X_test)
t1 = time.perf_counter()

batch_time = t1 - t0
throughput = len(X_test) / batch_time
avg_batch_latency_us = (batch_time / len(X_test)) * 1e6

# 4. 單筆即時推論測試 (取前 1,000 筆平均)
N_SINGLE = 1000
t2 = time.perf_counter()
for i in range(N_SINGLE):
    _ = predict(X_test[i : i + 1])
t3 = time.perf_counter()

single_latency_us = ((t3 - t2) / N_SINGLE) * 1e6

# 5. 印出 A9 基準數據
print("====== PYNQ-Z2 (A9) Software Baseline ======")
print(f"Accuracy                 : {np.mean(y_pred == y_test):.4f}")
print(f"Macro F1-score           : {calc_macro_f1(y_test, y_pred):.4f}")
print(f"Batch Inference (20k)    : {batch_time:.4f} s")
print(f"Throughput (Batch)       : {throughput:.1f} flows/s")
print(f"Avg Latency (Batch)      : {avg_batch_latency_us:.2f} us/flow")
print(f"Single-flow Latency (1k) : {single_latency_us:.2f} us/flow")