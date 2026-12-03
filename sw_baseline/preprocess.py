import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

# 1. 讀取 Parquet 檔
PARQUET_PATH = "cidds-001-externalserver.parquet"
df = pd.read_parquet(PARQUET_PATH)

print("原始資料總筆數:", len(df))
print("label 分布:\n", df["label"].value_counts())

# 若資料超過 10 萬筆，先隨機抽樣 10 萬筆加速 Week 1 開發
if len(df) > 100000:
    df = df.sample(n=100000, random_state=42)

# 2. 處理標籤（二元分類：normal -> 0，其餘 suspicious / attacker / victim / unknown -> 1）
df["label"] = df["label"].astype(str).str.strip().str.lower()
y = (df["label"] != "normal").astype(np.int32).values

# 3. 移除標籤相關欄位與常數欄位 flows
drop_cols = ["flows", "label", "attack_type", "attack_id"]
X_df = df.drop(columns=[c for c in drop_cols if c in df.columns])

# 4. 將類別欄位 proto 做 One-Hot Encoding
if "proto" in X_df.columns:
    X_df["proto"] = X_df["proto"].astype(str).str.strip()
    X_df = pd.get_dummies(X_df, columns=["proto"], dtype=np.float32)

# 確保所有特徵都是浮點數，若有空值則補 0
X_df = X_df.apply(pd.to_numeric, errors="coerce").fillna(0.0)

# 5. 切分訓練集 (80%) 與測試集 (20%)
X_train, X_test, y_train, y_test = train_test_split(
    X_df.values.astype(np.float32), y, test_size=0.2, random_state=42, stratify=y
)

# 6. 特徵標準化
scaler = StandardScaler()
X_train = scaler.fit_transform(X_train).astype(np.float32)
X_test = scaler.transform(X_test).astype(np.float32)

# 7. 存成 .npy 檔
np.save("X_train.npy", X_train)
np.save("y_train.npy", y_train)
np.save("X_test.npy", X_test)
np.save("y_test.npy", y_test)

# 8. 驗證輸出
print("\n前處理完成！")
print("X_train shape:", X_train.shape)
print("X_test shape :", X_test.shape)
print("X_test NaN count:", np.isnan(X_test).sum())
print("y_test 類別分布 (0=normal, 1=異常):", np.bincount(y_test))