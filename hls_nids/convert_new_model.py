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
            print(f"[Notice] Skipping non-Dense layer: {cls_name} ({lcfg.get('name')})")

    model = tf.keras.Sequential(keras2_layers)

    # Collect all weight groups containing 'vars' in the h5 file and match them to the corresponding Dense layers by shape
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
                    print(f"Weights loaded successfully: {layer_name} <- {k} {expected_shapes}")
                    matched = True
                    break
            if not matched:
                raise RuntimeError(f"No weights found matching {layer_name} with shape {expected_shapes}!")

    return model


# 1. Load and inspect architecture and parameter count
model = load_keras3_mlp_in_keras2("nids_mlp_opt.keras")
model.summary()

# 2. Load test set and verify Macro F1
X_test = np.load("board_test_data/X_test.npy").astype(np.float32)
y_test = np.load("board_test_data/y_test.npy").astype(np.int32)
sw_preds = np.load("board_test_data/sw_preds.npy").astype(np.int32)

acc = accuracy_score(y_test, sw_preds)
macro_f1 = f1_score(y_test, sw_preds, average="macro")
print(f"\n[sw_preds.npy] Accuracy: {acc:.4f} | Macro F1: {macro_f1:.4f}")
print(classification_report(y_test, sw_preds, digits=4))

# Verify that the locally reconstructed model outputs probabilities in a normal range
raw_prob = model.predict(X_test[:5], verbose=0).ravel()
print("First 5 output probabilities from reconstructed model:", np.round(raw_prob, 4))

# 3. Convert to Vitis HLS project (reusing verified optimal resource settings)
config = hls4ml.utils.config_from_keras_model(model, granularity="model")
config["Model"]["Precision"] = "ap_fixed<16,6>"
config["Model"]["Strategy"] = "Resource"
config["Model"]["ReuseFactor"] = 16

hls_model = hls4ml.converters.convert_from_keras_model(
    model,
    hls_config=config,
    output_dir="nids_ip_prj_final",
    part="xc7z020clg400-1",
    io_type="io_stream",
    backend="Vitis",
)
hls_model.write()
print("Done! Successfully regenerated nids_ip_prj using the updated model.")