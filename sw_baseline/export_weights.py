import joblib
import numpy as np

model = joblib.load("mlp_baseline.joblib")

weights = {}
for i, (W, b) in enumerate(zip(model.coefs_, model.intercepts_)):
    weights[f"W{i}"] = W.astype(np.float32)
    weights[f"b{i}"] = b.astype(np.float32)

np.savez("mlp_weights.npz", **weights)
print("匯出完成！已產生 mlp_weights.npz")