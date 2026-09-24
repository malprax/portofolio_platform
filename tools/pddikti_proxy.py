#!/usr/bin/env python3
"""
PDDikti Local CORS Proxy Server
Meneruskan request Flutter Web ke https://pddikti.kemdiktisaintek.go.id
Menghindari blokir CORS browser dan Cloudflare/WAF 403 Forbidden
dengan mensimulasikan header Referer & Origin resmi kementerian.
"""
import http.cookiejar
import http.server
import json
import socketserver
import sys
import urllib.parse
import urllib.request

PORT = 8787
TARGET_BASE = 'https://pddikti.kemdiktisaintek.go.id'

cookie_jar = http.cookiejar.CookieJar()
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cookie_jar))

class PddiktiProxyHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        sys.stdout.write(f"[PDDikti Proxy] {self.address_string()} - {format % args}\n")
        sys.stdout.flush()

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Authorization, Accept, X-Requested-With, Origin')
        self.send_header('Access-Control-Max-Age', '86400')
        self.end_headers()

    def do_GET(self):
        target_url = TARGET_BASE + self.path
        headers = {
            'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'application/json, text/plain, */*',
            'Referer': 'https://pddikti.kemdiktisaintek.go.id/search/',
            'Origin': 'https://pddikti.kemdiktisaintek.go.id',
        }
        for attempt in range(2):
            try:
                req = urllib.request.Request(target_url, headers=headers)
                with opener.open(req, timeout=15) as res:
                    content = res.read()
                    self.send_response(res.status)
                    self.send_header('Access-Control-Allow-Origin', '*')
                    self.send_header('Content-Type', res.headers.get('Content-Type', 'application/json'))
                    self.end_headers()
                    self.wfile.write(content)
                    return
            except urllib.error.HTTPError as e:
                err_content = e.read()
                self.send_response(e.code)
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(err_content)
                return
            except Exception as e:
                if attempt == 0:
                    continue
                sys.stdout.write(f"[PDDikti Proxy GET Error] {e}\n")
                sys.stdout.flush()
                self.send_response(502)
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({'status': 'error', 'message': str(e)}).encode())

    def do_POST(self):
        content_len = int(self.headers.get('Content-Length', 0))
        post_body = self.rfile.read(content_len) if content_len > 0 else None

        # Ekstrak dosen id dari body jika ada untuk membentuk Referer detail-dosen
        dosen_id = ''
        if post_body:
            try:
                parsed = json.loads(post_body.decode('utf-8'))
                dosen_id = parsed.get('id', '')
            except Exception:
                pass

        referer = f'https://pddikti.kemdiktisaintek.go.id/detail-dosen/{dosen_id}' if dosen_id else 'https://pddikti.kemdiktisaintek.go.id/'

        target_url = TARGET_BASE + self.path
        headers = {
            'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Content-Type': self.headers.get('Content-Type', 'application/json'),
            'Accept': 'application/json, text/plain, */*',
            'Referer': referer,
            'Origin': 'https://pddikti.kemdiktisaintek.go.id',
        }

        for attempt in range(2):
            try:
                req = urllib.request.Request(target_url, data=post_body, headers=headers, method='POST')
                with opener.open(req, timeout=15) as res:
                    content = res.read()
                    self.send_response(res.status)
                    self.send_header('Access-Control-Allow-Origin', '*')
                    self.send_header('Content-Type', res.headers.get('Content-Type', 'application/json'))
                    self.end_headers()
                    self.wfile.write(content)
                    return
            except urllib.error.HTTPError as e:
                err_content = e.read()
                self.send_response(e.code)
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(err_content)
                return
            except Exception as e:
                if attempt == 0:
                    continue
                sys.stdout.write(f"[PDDikti Proxy POST Error] {e}\n")
                sys.stdout.flush()
                self.send_response(502)
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({'status': 'error', 'message': str(e)}).encode())

class ThreadingHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True

if __name__ == '__main__':
    with ThreadingHTTPServer(('127.0.0.1', PORT), PddiktiProxyHandler) as httpd:
        print(f"PDDikti CORS Proxy is running at http://127.0.0.1:{PORT}")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nShutting down PDDikti CORS Proxy...")
