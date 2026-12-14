import os
import numpy as np
import tensorflow as tf
from sklearn.metrics import accuracy_score, f1_score, classification_report
import hls4ml

# 1. Load dataset
DATA_DIR = "../sw_baseline"
X_train = np.load(os.path.join(DATA_DIR, "X_train.npy")).astype(np.float32)
y_train = np.load(os.path.join(DATA_DIR, "y_train.npy")).astype(np.int32)
X_test = np.load(os.path.join(DATA_DIR, "X_test.npy")).astype(np.float32)
y_test = np.load(os.path.join(DATA_DIR, "y_test.npy")).astype(np.int32)

num_features = X_train.shape[1]
print(f"Feature dimension: {num_features}, Training samples: {len(X_train)}, Test samples: {len(X_test)}")

# 2. Build lightweight Keras MLP (14 -> 32 -> 16 -> 1, suitable for PYNQ-Z2)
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

# Avoid extreme class_weight initially to ensure stable training (Team Member 1 can tune weights/thresholds later)
model.fit(
    X_train, y_train,
    validation_split=0.1,
    epochs=20,
    batch_size=256,
    callbacks=[early_stop],
    verbose=1,
)

# 3. Software floating-point (Float32) baseline evaluation
raw_sw = model.predict(X_test, batch_size=1024, verbose=0).ravel()
sw_preds = (raw_sw >= 0.5).astype(np.int32)

sw_acc = accuracy_score(y_test, sw_preds)
sw_macro_f1 = f1_score(y_test, sw_preds, average="macro")
print(f"\n[Keras Float32] Accuracy: {sw_acc:.4f} | Macro F1: {sw_macro_f1:.4f}")
print(classification_report(y_test, sw_preds, digits=4))

# 4. hls4ml conversion (ap_fixed<16,6> + io_stream for AXI DMA)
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

# Export the HLS project directly on Windows for Vitis HLS simulation and synthesis
hls_model.write()

# 5. Export model and board-level verification files
os.makedirs("board_test_data", exist_ok=True)
np.save("board_test_data/X_test.npy", X_test)
np.save("board_test_data/y_test.npy", y_test)
np.save("board_test_data/sw_preds.npy", sw_preds)
model.save("nids_mlp_float.keras")
print("Done! Successfully generated nids_ip_prj, nids_mlp_float.keras, and board_test_data/.")