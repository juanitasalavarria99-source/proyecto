import numpy as np
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
import tensorflow as tf

# Cargar datos
iris = load_iris()
X = iris.data.astype(np.float32)
y = iris.target.astype(np.int32)
class_names = iris.target_names.tolist()

# Dividir datos
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

# Normalizar
scaler = StandardScaler()
X_train = scaler.fit_transform(X_train).astype(np.float32)
X_test = scaler.transform(X_test).astype(np.float32)

mean = scaler.mean_.astype(np.float32)
scale = scaler.scale_.astype(np.float32)

# Crear modelo
model = tf.keras.Sequential([
    tf.keras.layers.Input(shape=(4,)),
    tf.keras.layers.Dense(16, activation="relu"),
    tf.keras.layers.Dense(16, activation="relu"),
    tf.keras.layers.Dense(3, activation="softmax")
])

model.compile(
    optimizer="adam",
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"]
)

# Entrenar
print("Entrenando modelo...")
model.fit(X_train, y_train, epochs=80, batch_size=16, verbose=1)

# Evaluar
loss, acc = model.evaluate(X_test, y_test, verbose=0)
print(f"\n✅ Test accuracy: {acc:.4f}")

# Envolver normalización en el modelo
inp = tf.keras.Input(shape=(4,), dtype=tf.float32, name="features")
x = (inp - mean) / scale
out = model(x)
wrapped = tf.keras.Model(inp, out)

# Convertir a TFLite
converter = tf.lite.TFLiteConverter.from_keras_model(wrapped)
tflite_model = converter.convert()

# Guardar archivos
with open("iris_model.tflite", "wb") as f:
    f.write(tflite_model)

with open("labels.txt", "w") as f:
    for name in class_names:
        f.write(name + "\n")

print("\n✅ Exportado: iris_model.tflite y labels.txt")