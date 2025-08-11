# coding=utf-8
import os
from flask import Flask, g, request, render_template, Response, jsonify
from chatpdf import ask_question, read_file, read_url


# 跨域
def after_request(resp):
    resp.headers['Access-Control-Allow-Origin'] = '*'
    resp.headers['Access-Control-Allow-Methods'] = 'GET,POST,OPTIONS'
    resp.headers['Access-Control-Allow-Headers'] = 'x-requested-with,content-type'
    return resp


def create_app():
    app = Flask(__name__)
    app.after_request(after_request)
    # init_custom_router(app)
    app.config['SECRET_KEY'] = os.environ.get('PY_SERVER_SECRET', 'change_this_secret')
    init_router(app)

    return app


def init_router(app: Flask):
    @app.route("/")
    def index():
        return render_template('index.html')

    @app.route("/embed_file", methods=['POST'])
    def embed_file():
        data = request.get_json()
        if not data:
            return {'status': 'error', 'message': 'data error'}, 400
        file_path = data['filePath']
        out_file_path = data['outFilePath']
        token_usage = read_file(file_path, out_file_path)
        return {'status': 'ok', 'token_usage': token_usage}

    @app.route("/embed_url", methods=['POST'])
    def embed_url():
        data = request.get_json()
        if not data:
            return {'status': 'error', 'message': 'data error'}, 400
        url = data['url']
        out_file_path = data['outFilePath']
        token_usage = read_url(url, out_file_path)
        return {'status': 'ok', 'token_usage': token_usage}

    @app.route("/chat", methods=['POST'])
    def chat():
        data = request.get_json()
        if not data:
            return {'status': 'error', 'message': 'data error'}, 400
        question = data['question']
        file_path = data['filePath']
        print("data: ", data)

        return Response(ask_question(file_path, question), mimetype='text/event-stream')

    @app.before_request
    def before_request():
        if 'Authorization' not in request.headers:
            return jsonify({'error': 'Authorization header missing'}), 401
        auth_header = request.headers.get('Authorization')
        if not auth_header.startswith('Bearer '):
            return jsonify({'error': 'Invalid authorization header'}), 401
        token = auth_header.split(' ')[1]
        if token != app.config['SECRET_KEY']:
            return {'status': 'error', 'message': 'token error'}, 401
