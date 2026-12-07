import base64, gzip, json, pathlib, re, sys

src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
out = pathlib.Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)

def block(name):
    pattern = rf'<script type="__bundler/{name}">\s*(.*?)\s*</script>'
    return json.loads(re.search(pattern, src, re.S).group(1))

ext = {"text/html": ".html", "text/css": ".css", "font/woff2": ".woff2",
       "text/javascript": ".js", "application/javascript": ".js"}
for key, item in block("manifest").items():
    data = base64.b64decode(item["data"])
    if item.get("compressed"):
        data = gzip.decompress(data)
    (out / (key + ext.get(item["mime"], ".bin"))).write_bytes(data)
(out / "template.html").write_text(block("template"), encoding="utf-8")
