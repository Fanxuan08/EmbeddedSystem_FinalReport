import os
import numpy as np
import tensorflow as tf
from sklearn.metrics import accuracy_score, f1_score, classification_report
import hls4ml

# 1. 載入資料集
DATA_DIR = "../sw_baseline"
X_train = np.load(os.path.join(DATA_DIR, "X_train.npy")).astype(np.float32)
y_train = np.load(os.path.join(DATA_DIR, "y_train.npy")).astype(np.int32)
X_test = np.load(os.path.join(DATA_DIR, "X_test.npy")).astype(np.float32)
y_test = np.load(os.path.join(DATA_DIR, "y_test.npy")).astype(np.int32)

num_features = X_train.shape[1]
print(f"特徵維度: {num_features}, 訓練筆數: {len(X_train)}, 測試筆數: {len(X_test)}")

# 2. 建立輕量化 Keras MLP（14 -> 32 -> 16 -> 1，適合 PYNQ-Z2）
tf.random.set_seed(42)
model = tf.keras.Sequential([
    tf.keras.layers.Input(shape=(num_features,), name="input_1"),
    tf.keras.layers.Dense(32, activation="relu", name="fc1"),
    tf.keras.layers.Dense(16, activation="relu", name="fc2"),
    tf.keras.layers.Dense(1, activation="sigmoid", name="output"),
])

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
    loss="binary_crossentropy",
    metrics=["accuracy"],
)

early_stop = tf.keras.callbacks.EarlyStopping(
    monitor="val_loss", patience=5, restore_best_weights=True
)

# 先不用極端 class_weight，確保訓練穩定（後續可由組員 1 針對權重/閾值調優）
model.fit(
    X_train, y_train,
    validation_split=0.1,
    epochs=20,
    batch_size=256,
    callbacks=[early_stop],
    verbose=1,
)

# 3. 軟體浮點數（Float32）基準評估
raw_sw = model.predict(X_test, batch_size=1024, verbose=0).ravel()
sw_preds = (raw_sw >= 0.5).astype(np.int32)

sw_acc = accuracy_score(y_test, sw_preds)
sw_macro_f1 = f1_score(y_test, sw_preds, average="macro")
print(f"\n[Keras Float32] Accuracy: {sw_acc:.4f} | Macro F1: {sw_macro_f1:.4f}")
print(classification_report(y_test, sw_preds, digits=4))

# 4. hls4ml 轉換（ap_fixed<16,6> + io_stream 供 AXI DMA 使用）
config = hls4ml.utils.config_from_keras_model(model, granularity="model")
config["Model"]["Precision"] = "ap_fixed<16,6>"
config["Model"]["Strategy"] = "Resource"
config["Model"]["ReuseFactor"] = 16

hls_model = hls4ml.converters.convert_from_keras_model(
    model,
    hls_config=config,
    output_dir="nids_ip_prj",
    part="xc7z020clg400-1",
    io_type="io_stream",
    backend="Vitis",
)

# Windows 直接輸出 HLS 專案，交給 Vitis HLS 跑模擬與合成
hls_model.write()

# 5. 匯出模型與板端驗證檔
os.makedirs("board_test_data", exist_ok=True)
np.save("board_test_data/X_test.npy", X_test)
np.save("board_test_data/y_test.npy", y_test)
np.save("board_test_data/sw_preds.npy", sw_preds)
model.save("nids_mlp_float.keras")
print("完成！已成功產出 nids_ip_prj、nids_mlp_float.keras 與 board_test_data/。")