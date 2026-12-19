from pathlib import Path
import json, re, uuid
from flask import Flask, request, jsonify, send_from_directory
ROOT = Path(__file__).resolve().parent
app = Flask(__name__, static_folder=None)
app.config['MAX_CONTENT_LENGTH'] = 16384
CATALOG = {t['id']: t for t in json.loads((ROOT/'tournaments.json').read_text(encoding='utf-8'))}
@app.get('/')
def index():
    return send_from_directory(ROOT, 'index.html')
@app.get('/<name>')
def assets(name):
    if name not in {'style.css','app.js','tournaments.json'}:
        return '', 404
    return send_from_directory(ROOT, name)
@app.get('/api/tournaments')
def tournaments():
    return jsonify(list(CATALOG.values()))
@app.post('/api/applications')
def application():
    d = request.get_json(silent=True)
    def error(message): return jsonify(error=message), 400
    if not isinstance(d, dict): return error('Ожидается JSON-объект')
    for key in ('team','captain','email'):
        if not isinstance(d.get(key),str) or not 2 <= len(d[key].strip()) <= (120 if key=='email' else 80): return error('Проверьте поле '+key)
    if not re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+',d['email'].strip()): return error('Некорректный email')
    p=d.get('players'); ids=d.get('tournaments')
    if not isinstance(p,list) or len(p)!=5 or any(not isinstance(x,str) or not 1<=len(x.strip())<=80 for x in p) or len({x.strip().casefold() for x in p})!=5: return error('Требуются пять разных игроков')
    if not isinstance(ids,list) or not ids or any(not isinstance(x,str) or x not in CATALOG for x in ids) or len(set(ids))!=len(ids): return error('Некорректный список турниров')
    return jsonify(id=str(uuid.uuid4()),status='accepted_demo',total=sum(CATALOG[x]['fee'] for x in ids),persisted=False),201
if __name__=='__main__':
    app.run(host='127.0.0.1',port=5000)
