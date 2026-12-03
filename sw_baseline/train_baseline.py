import joblib
import numpy as np
from sklearn.metrics import accuracy_score, classification_report, f1_score
from sklearn.neural_network import MLPClassifier

# 1. 載入第 1 步存好的資料
X_train = np.load("X_train.npy")
y_train = np.load("y_train.npy")
X_test = np.load("X_test.npy")
y_test = np.load("y_test.npy")

# 2. 建立並訓練基礎 MLP 模型（兩層隱藏層：32 -> 16）
print("開始訓練 MLPClassifier...")
model = MLPClassifier(
    hidden_layer_sizes=(32, 16),
    activation="relu",
    max_iter=20,
    random_state=42,
    verbose=True
)
model.fit(X_train, y_train)

# 3. 檢查測試集準確率與 F1-score
y_pred = model.predict(X_test)
acc = accuracy_score(y_test, y_pred)
f1 = f1_score(y_test, y_pred, average="macro")

print(f"\nTest Accuracy : {acc:.4f}")
print(f"Macro F1-score: {f1:.4f}")
print("\n詳細分類報告：")
print(classification_report(y_test, y_pred, target_names=["normal (0)", "abnormal (1)"]))

# 4. 將訓練好的模型存檔
joblib.dump(model, "mlp_baseline.joblib")
print("完成！模型已儲存為 mlp_baseline.joblib")