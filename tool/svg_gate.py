"""Gate de assets: SVGs válidos e compatíveis com flutter_svg.

Uso: python3 tool/svg_gate.py <pasta> [mínimo_de_arquivos]
"""
import glob
import re
import sys
import xml.etree.ElementTree as ET

pasta = sys.argv[1]
minimo = int(sys.argv[2]) if len(sys.argv) > 2 else 1
arquivos = sorted(glob.glob(pasta + '/**/*.svg', recursive=True))
proibido = re.compile(
    r'<(style|text|tspan|filter|feGaussianBlur|animate\w*|script|foreignObject|image)\b|\sclass=|\sstyle=',
    re.I,
)
erros = []
for f in arquivos:
    src = open(f, encoding='utf-8').read()
    try:
        raiz = ET.fromstring(src)
    except ET.ParseError as e:
        erros.append(f'{f}: XML inválido ({e})')
        continue
    if not raiz.get('viewBox'):
        erros.append(f'{f}: falta viewBox')
    m = proibido.search(src)
    if m:
        erros.append(f'{f}: elemento/atributo proibido "{m.group(0).strip()}"')
    if len(src) > 20000:
        erros.append(f'{f}: {len(src)} bytes (máx 20000)')
if len(arquivos) < minimo:
    erros.append(f'{pasta}: {len(arquivos)} SVGs, esperado >= {minimo}')
print('\n'.join(erros) or f'OK: {len(arquivos)} SVGs válidos em {pasta}')
sys.exit(1 if erros else 0)
