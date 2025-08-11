from app import create_app
from gevent import pywsgi

if __name__ == '__main__':
    app = create_app()
    server = pywsgi.WSGIServer(('127.0.0.1', 9997), app)
    server.serve_forever()
