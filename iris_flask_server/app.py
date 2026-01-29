from flask import Flask, request, jsonify
from flask_cors import CORS
import sqlite3
from datetime import datetime

app = Flask(__name__)
CORS(app)

DB = "server_predictions.db"

def init_db():
    """Inicializar la base de datos"""
    con = sqlite3.connect(DB)
    cur = con.cursor()
    cur.execute("""
        CREATE TABLE IF NOT EXISTS predictions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            created_at TEXT NOT NULL,
            sl REAL NOT NULL,
            sw REAL NOT NULL,
            pl REAL NOT NULL,
            pw REAL NOT NULL,
            label TEXT NOT NULL,
            confidence REAL NOT NULL
        )
    """)
    con.commit()
    con.close()
    print("✅ Base de datos del servidor inicializada")

@app.get("/health")
def health():
    """Health check endpoint"""
    return jsonify({"ok": True, "message": "Servidor Flask funcionando"})

@app.post("/predict-log")
def predict_log():
    """Guardar una predicción en el servidor"""
    data = request.get_json(force=True, silent=True) or {}
    
    required = ["created_at", "sl", "sw", "pl", "pw", "label", "confidence"]
    missing = [k for k in required if k not in data]
    
    if missing:
        return jsonify({
            "ok": False,
            "error": f"Faltan campos: {missing}"
        }), 400
    
    try:
        con = sqlite3.connect(DB)
        cur = con.cursor()
        cur.execute("""
            INSERT INTO predictions(created_at, sl, sw, pl, pw, label, confidence)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        """, (
            data["created_at"],
            data["sl"],
            data["sw"],
            data["pl"],
            data["pw"],
            data["label"],
            data["confidence"]
        ))
        con.commit()
        con.close()
        
        print(f"✅ Predicción guardada: {data['label']}")
        return jsonify({"ok": True, "message": "Predicción guardada exitosamente"})
    
    except Exception as e:
        print(f"❌ Error: {e}")
        return jsonify({"ok": False, "error": str(e)}), 500

@app.get("/predict-log")
def get_predictions():
    """Obtener todas las predicciones"""
    try:
        con = sqlite3.connect(DB)
        con.row_factory = sqlite3.Row
        cur = con.cursor()
        cur.execute("SELECT * FROM predictions ORDER BY created_at DESC")
        rows = cur.fetchall()
        con.close()
        
        predictions = [dict(row) for row in rows]
        return jsonify({"ok": True, "predictions": predictions, "count": len(predictions)})
    
    except Exception as e:
        return jsonify({"ok": False, "error": str(e)}), 500

@app.get("/stats")
def stats():
    """Obtener estadísticas por etiqueta"""
    try:
        con = sqlite3.connect(DB)
        cur = con.cursor()
        cur.execute("SELECT label, COUNT(*) FROM predictions GROUP BY label")
        rows = cur.fetchall()
        con.close()
        
        counts = {label: count for label, count in rows}
        total = sum(counts.values())
        
        return jsonify({
            "ok": True,
            "counts": counts,
            "total": total
        })
    
    except Exception as e:
        return jsonify({"ok": False, "error": str(e)}), 500

if __name__ == "__main__":
    init_db()
    print("\n" + "="*50)
    print("🚀 Servidor Flask iniciado")
    print("="*50)
    print("📡 Endpoints disponibles:")
    print("   GET  /health       - Health check")
    print("   POST /predict-log  - Guardar predicción")
    print("   GET  /predict-log  - Obtener predicciones")
    print("   GET  /stats        - Estadísticas")
    print("="*50)
    print("🌐 Servidor corriendo en: http://0.0.0.0:5000")
    print("="*50 + "\n")
    app.run(host="0.0.0.0", port=5000, debug=True)