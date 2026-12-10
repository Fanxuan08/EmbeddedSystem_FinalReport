import json
import tempfile
import zipfile
import h5py
import numpy as np
import tensorflow as tf
from sklearn.metrics import accuracy_score, f1_score, classification_report
import hls4ml


def load_keras3_mlp_in_keras2(keras_path):
    with zipfile.ZipFile(keras_path, "r") as zf:
        cfg = json.loads(zf.read("config.json").decode("utf-8"))
        with tempfile.NamedTemporaryFile(suffix=".h5", delete=False) as tmp:
            tmp.write(zf.read("model.weights.h5"))
            weights_path = tmp.name

    layers_cfg = cfg["config"]["layers"]
    keras2_layers = []
    dense_names = []

    for layer in layers_cfg:
        cls_name = layer["class_name"]
        lcfg = layer["config"]
        if cls_name == "InputLayer":
            shape = lcfg.get("batch_shape") or lcfg.get("batch_input_shape")
            keras2_layers.append(
                tf.keras.layers.Input(shape=tuple(shape[1:]), name=lcfg["name"])
            )
        elif cls_name == "Dense":
            keras2_layers.append(
                tf.keras.layers.Dense(
                    units=lcfg["units"],
                    activation=lcfg["activation"],
                    use_bias=lcfg.get("use_bias", True),
                    name=lcfg["name"],
                )
            )
            dense_names.append(lcfg["name"])
        else:
            print(f"[注意] 跳過非 Dense 層: {cls_name} ({lcfg.get('name')})")

    model = tf.keras.Sequential(keras2_layers)

    # 收集 h5 內所有含 vars 的權重組，依形狀 (shape) 配對回對應 Dense 層
    with h5py.File(weights_path, "r") as f:
        layers_grp = f["layers"]
        candidates = []
        for k in layers_grp.keys():
            if "vars" in layers_grp[k] and len(layers_grp[k]["vars"]) > 0:
                vars_grp = layers_grp[k]["vars"]
                w_list = [vars_grp[str(i)][:] for i in range(len(vars_grp))]
                candidates.append((k, w_list))

        used = set()
        for layer_name in dense_names:
            layer = model.get_layer(layer_name)
            expected_shapes = [w.shape for w in layer.get_weights()]
            matched = False
            for idx, (k, w_list) in enumerate(candidates):
                if idx not in used and [w.shape for w in w_list] == expected_shapes:
                    layer.set_weights(w_list)
                    used.add(idx)
                    print(f"權重載入成功: {layer_name} <- {k} {expected_shapes}")
                    matched = True
                    break
            if not matched:
                raise RuntimeError(f"找不到符合 {layer_name} 形狀 {expected_shapes} 的權重！")

    return model


# 1. 載入並檢查架構與參數量
model = load_keras3_mlp_in_keras2("nids_mlp_float.keras")
model.summary()

# 2. 載入測試集，驗證 Macro F1
X_test = np.load("board_test_data/X_test.npy").astype(np.float32)
y_test = np.load("board_test_data/y_test.npy").astype(np.int32)
sw_preds = np.load("board_test_data/sw_preds.npy").astype(np.int32)

acc = accuracy_score(y_test, sw_preds)
macro_f1 = f1_score(y_test, sw_preds, average="macro")
print(f"\n[sw_preds.npy] Accuracy: {acc:.4f} | Macro F1: {macro_f1:.4f}")
print(classification_report(y_test, sw_preds, digits=4))

# 確認本機重建後的模型輸出機率範圍正常
raw_prob = model.predict(X_test[:5], verbose=0).ravel()
print("重建模型前 5 筆輸出機率:", np.round(raw_prob, 4))

# 3. 轉成 Vitis HLS 專案（沿用驗證過的最佳資源設定）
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
hls_model.write()
print("完成！已使用新版模型重新產出 nids_ip_prj。")