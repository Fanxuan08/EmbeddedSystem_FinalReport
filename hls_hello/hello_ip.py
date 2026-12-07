import tensorflow as tf
import hls4ml

# 1. 建立一個極簡的 MLP 測試模型（4 輸入 -> 8 隱藏層 -> 1 輸出）
model = tf.keras.Sequential([
    tf.keras.layers.Input(shape=(4,), name="input_1"),
    tf.keras.layers.Dense(8, activation="relu", name="fc1"),
    tf.keras.layers.Dense(1, activation="sigmoid", name="output"),
])

# 2. 產生 hls4ml 設定（使用 16-bit 定點數）
config = hls4ml.utils.config_from_keras_model(model, granularity="name")
config["Model"]["Precision"] = "ap_fixed<16,6>"
config["Model"]["ReuseFactor"] = 1

# 3. 轉換成 PYNQ-Z2 (xc7z020clg400-1) 的 Vitis HLS 專案
hls_model = hls4ml.converters.convert_from_keras_model(
    model,
    hls_config=config,
    output_dir="hello_ip_prj",
    part="xc7z020clg400-1",
    backend="Vitis",
)

# 4. 輸出 C++ 原始碼與 build_prj.tcl
hls_model.write()
print("Hello-IP 專案已產生！請檢查 hello_ip_prj 資料夾。")