from flask import Flask
app = Flask(__name__)

@app.route("/")
def api():
    return {"status": "API OK"}

app.run(host="0.0.0.0", port=5000)

