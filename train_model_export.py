"""
NeuroForge model training/export helper.
Requires scikit-learn and numpy. Uses sklearn's built-in digits dataset (8x8 grayscale).
The generated .mem files are already included in the offline pack; this script is optional.
"""
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split
from sklearn.neural_network import MLPClassifier
import numpy as np
from pathlib import Path

OUT = Path("weights")
OUT.mkdir(exist_ok=True)
SEED = 42
SCALE = 32

digits = load_digits()
X = digits.data.astype(np.float32) / 16.0
y = digits.target
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=SEED, stratify=y
)
model = MLPClassifier(
    hidden_layer_sizes=(16,), activation="relu", solver="adam",
    max_iter=500, random_state=SEED, early_stopping=True,
    n_iter_no_change=15, validation_fraction=0.15
)
model.fit(X_train, y_train)
W1, B1 = model.coefs_[0], model.intercepts_[0]
W2, B2 = model.coefs_[1], model.intercepts_[1]
QW1 = np.clip(np.round(W1 * SCALE), -128, 127).astype(np.int8)
QB1 = np.round(B1 * SCALE * 16).astype(np.int32)  # raw pixel range 0..16
QW2 = np.clip(np.round(W2 * SCALE), -128, 127).astype(np.int8)
QB2 = np.round(B2 * SCALE * SCALE * 16).astype(np.int32)

def export_mem(name, values, width):
    with open(OUT / name, "w") as f:
        for v in values:
            f.write(f"{int(v) & ((1 << width)-1):0{width//4}x}\n")

# Neuron-major order matches RTL array indexing.
export_mem("weights_hidden.mem", [QW1[p,h] for h in range(16) for p in range(64)], 8)
export_mem("bias_hidden.mem", QB1, 32)
export_mem("weights_output.mem", [QW2[h,o] for o in range(10) for h in range(16)], 8)
export_mem("bias_output.mem", QB2, 32)

# Software fixed-point reference accuracy
def fixed_predict(X):
    raw = np.round(X * 16).astype(np.int32)
    hidden = raw @ QW1.astype(np.int32) + QB1[None, :]
    hidden = np.maximum(hidden, 0)
    score = hidden @ QW2.astype(np.int32) + QB2[None, :]
    return score.argmax(axis=1)

print(f"Float model test accuracy: {model.score(X_test, y_test):.4f}")
print(f"Quantized model test accuracy: {(fixed_predict(X_test)==y_test).mean():.4f}")
print(f"Training iterations: {model.n_iter_}")
print("Export complete: weights/ folder")
