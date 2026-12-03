import time
import joblib
import numpy as np
from sklearn.metrics import accuracy_score, f1_score

# 1. 載入模型與測試資料
model = joblib.load("mlp_baseline.joblib")
X_test = np.load("X_test.npy")
y_test = np.load("y_test.npy")

# 2. 批次推論測試（一次預測全部 20,000 筆，測最高吞吐量）
t0 = time.perf_counter()
y_pred = model.predict(X_test)
t1 = time.perf_counter()

batch_time = t1 - t0
throughput = len(X_test) / batch_time
avg_batch_latency_us = (batch_time / len(X_test)) * 1e6

# 3. 單筆即時推論測試（模擬真實網路封包逐筆進來，取前 1,000 筆平均）
N_SINGLE = 1000
t2 = time.perf_counter()
for i in range(N_SINGLE):
    _ = model.predict(X_test[i : i + 1])
t3 = time.perf_counter()

single_latency_us = ((t3 - t2) / N_SINGLE) * 1e6

# 4. 印出基準數據
print("====== Software Baseline Results ======")
print(f"Accuracy                 : {accuracy_score(y_test, y_pred):.4f}")
print(f"Macro F1-score           : {f1_score(y_test, y_pred, average='macro'):.4f}")
print(f"Batch Inference (20k)    : {batch_time:.4f} s")
print(f"Throughput (Batch)       : {throughput:.1f} flows/s")
print(f"Avg Latency (Batch)      : {avg_batch_latency_us:.2f} us/flow")
print(f"Single-flow Latency (1k) : {single_latency_us:.2f} us/flow")