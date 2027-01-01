"""Train the banknote MLP (same settings as Projet_MLP) and save its weights.

usage: python3 export_weights.py path/to/data_banknote_authentication.txt
"""
import sys
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

data = pd.read_csv(sys.argv[1], header=None)
X_train, X_test, y_train, y_test = train_test_split(
    data.iloc[:, :4], data.iloc[:, 4], test_size=0.2, random_state=24)
scaler = StandardScaler()
X_train, X_test = scaler.fit_transform(X_train), scaler.transform(X_test)
y_train, y_test = y_train.to_numpy().reshape(-1, 1), y_test.to_numpy().reshape(-1, 1)

np.random.seed(42)
W1, b1 = np.random.randn(4, 8), np.zeros((1, 8))
W2, b2 = np.random.randn(8, 1), np.zeros((1, 1))
m, lr = len(X_train), 0.01

for epoch in range(1000):
    Z1 = X_train @ W1 + b1
    A1 = np.maximum(0, Z1)
    A2 = 1 / (1 + np.exp(-np.clip(A1 @ W2 + b2, -500, 500)))
    dZ2 = A2 - y_train
    dZ1 = (dZ2 @ W2.T) * (Z1 > 0)
    W2 -= lr * (A1.T @ dZ2) / m
    b2 -= lr * dZ2.sum(axis=0, keepdims=True) / m
    W1 -= lr * (X_train.T @ dZ1) / m
    b1 -= lr * dZ1.sum(axis=0, keepdims=True) / m

out = np.maximum(0, X_test @ W1 + b1) @ W2 + b2
print(f"test accuracy: {np.mean((out >= 0) == y_test) * 100:.2f}%")

# one line per neuron: its input weights, then its bias
with open("weights.txt", "w") as f:
    for W, b in ((W1, b1), (W2, b2)):
        for j in range(W.shape[1]):
            f.write(" ".join(f"{v:.17g}" for v in [*W[:, j], b[0, j]]) + "\n")
