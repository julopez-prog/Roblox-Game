import json,zstandard,base64
from pathlib import Path
p=Path(__file__).resolve().parent
a=json.loads((p/'Aster.json').read_bytes())
a.update(json.loads((p/'Crown'/'Crown.json').read_bytes()))
for name,(count,parts) in a.items():
 assert count==sum(len(v[1])//4 for v in parts.values())
raw=json.dumps(a,separators=(',',':')).encode()
b=base64.b64encode(zstandard.ZstdCompressor(level=12).compress(raw)).decode()
(p/'AsterAtlas.luau').write_text('local c=game:GetService("EncodingService")\nlocal raw=c:Base64Decode(buffer.fromstring("'+b+'"))\nreturn game:GetService("HttpService"):JSONDecode(buffer.tostring(c:DecompressBuffer(raw,Enum.CompressionAlgorithm.Zstd)))\n')
