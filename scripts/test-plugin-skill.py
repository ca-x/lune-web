"""Test the published Rust example itself, without installing an unsigned plugin."""
import ctypes as ffi
import json
import re
import subprocess
import tempfile
import tomllib
from pathlib import Path

skill = Path(__file__).resolve().parents[1] / 'public/skills/lune-plugin-development/SKILL.md'
text = skill.read_text(encoding='utf-8')
assert f'name: {skill.parent.name}\ndescription: Use when ' in text
blocks = dict(re.findall(r'^```(\w+)\n(.*?)^```$', text, re.S | re.M))
assert blocks.get('html', '').startswith('<!-- lune:account-menu:settings:v1 -->\n'), 'Missing account menu declaration'
assert '在账户菜单中显示' in text and '默认隐藏' in text
entry = json.loads(blocks['json'])
assert entry['id'] == entry['package'] == 'org.example.weekly'
assert entry['capability'] == 'lists' and entry['license'] == 'free'
for lang in ('zh', 'en'):
    for field, size in [('name', 160), ('description', 1000), ('start', 600)]:
        value = entry['profile'][lang][field]
        assert value.strip() and len(value.encode()) <= size

with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp)
    (path/'src').mkdir()
    (path/'Cargo.toml').write_text(blocks['toml'])
    (path/'src/lib.rs').write_text(blocks['rust'])
    subprocess.run(['cargo', 'build', '--release', '--target-dir', 'target'], cwd=path, check=True)
    name = tomllib.loads(blocks['toml'])['package']['name'].replace('-', '_')
    module = ffi.CDLL(path/f'target/release/lib{name}.so')
    module.plugin_api_version.restype = ffi.c_uint32
    assert module.plugin_api_version() == 2
    call = module.plugin_content_call
    call.argtypes, call.restype = [ffi.c_char_p], ffi.c_void_p
    free = module.plugin_free
    free.argtypes, free.restype = [ffi.c_void_p], None
    free(None)

    def invoke(request):
        ptr = call(request)
        assert ptr
        try:
            return json.loads(ffi.string_at(ptr))
        finally:
            free(ptr)

    for bad in (None, b'{', b'\xff', b'{"op":"library"}', b'{"op":"lists"}'):
        assert invoke(bad)['ok'] is False
    for _ in range(100):
        response = invoke(b'{"op":"lists","params":{},"storage":{}}')
        assert response['ok'] is True
        data = response['data']
        assert data['schema'] == 'lune-lists/v1'
        assert data['lists'] == [{'id':'weekly','name':'每周片单','items':[{'title':'月球之旅','year':1902}]}]
    print('PASS ABI 2, 5 invalid inputs, 100 lists calls, 105 result frees:', json.dumps(data, ensure_ascii=False))
