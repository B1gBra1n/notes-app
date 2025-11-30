from flask import Flask, request, jsonify
import os
import psycopg2
from psycopg2.extras import RealDictCursor

DB_HOST = os.getenv("DB_HOST", "notes-db")
DB_NAME = os.getenv("DB_NAME", "notesdb")
DB_USER = os.getenv("DB_USER", "notesuser")
DB_PASSWORD = os.getenv("DB_PASSWORD", "notespwd")

app = Flask(__name__)

def get_conn():
    return psycopg2.connect(
        host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASSWORD
    )

def init_db():
    conn = get_conn(); cur = conn.cursor()
    cur.execute("""
        CREATE TABLE IF NOT EXISTS notes (
            id SERIAL PRIMARY KEY,
            text TEXT NOT NULL
        );
    """)
    conn.commit()
    cur.close(); conn.close()

@app.route("/notes", methods=["GET"])
def list_notes():
    conn = get_conn(); cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("SELECT id, text FROM notes ORDER BY id ASC")
    rows = cur.fetchall()
    cur.close(); conn.close()
    return jsonify(rows)

@app.route("/add", methods=["POST"])
def add_note():
    data = request.get_json(silent=True) or {}
    text = data.get("text", "").strip()
    if not text:
        return jsonify({"error": "text required"}), 400
    conn = get_conn(); cur = conn.cursor()
    cur.execute("INSERT INTO notes(text) VALUES(%s)", (text,))
    conn.commit()
    cur.close(); conn.close()
    return jsonify({"status": "ok"})

@app.route("/delete/<int:note_id>", methods=["DELETE"])
def delete_note(note_id):
    conn = get_conn(); cur = conn.cursor()
    cur.execute("DELETE FROM notes WHERE id=%s", (note_id,))
    conn.commit()
    cur.close(); conn.close()
    return jsonify({"status": "ok"})

@app.route("/health", methods=["GET"])
def health():
    try:
        init_db()
        return jsonify({"status": "healthy"})
    except Exception as e:
        return jsonify({"status": "error", "detail": str(e)}), 500

if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000)
