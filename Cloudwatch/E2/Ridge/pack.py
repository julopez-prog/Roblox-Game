from pathlib import Path
import json,base64,zstandard,re
base=Path(__file__).resolve().parent
file=base.parent/'FrontierAtlas.luau'
models=json.loads((base/'Frontier.json').read_bytes()) | json.loads((base/'PassageModels.json').read_bytes())
models.update(json.loads((base/'FieldService.json').read_bytes()))
models.update(json.loads((base/'Bastion.json').read_bytes()))
models.update(json.loads((base/'Regalia.json').read_bytes()))
models.update(json.loads((base/'Biomes.json').read_bytes()))
payload=base64.b64encode(zstandard.ZstdCompressor(level=16).compress(json.dumps(models,separators=(',',':')).encode())).decode()
file.write_bytes(re.sub(r'fromstring\("[^"]+"\)','fromstring("'+payload+'")',file.read_text('utf8')).encode())
print('Frontier models',len(models))
