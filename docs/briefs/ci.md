# CI no GitHub Actions

## Objetivo
Workflow que roda os mesmos checks do `just gate` + `just svg-gate` em push e PR.

## Escopo
- Criar: `.github/workflows/ci.yml`. Alterar: `README.md` (badge). NÃO alterar `lib/`, `test/`.

## Requisitos
1. Ubuntu, Flutter 3.47.x (subosito/flutter-action, canal stable, cache), `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze`, `flutter test`, `python3 tool/svg_gate.py assets 35`.
2. Concurrency cancelando execuções antigas do mesmo ref.

## Critério de pronto
- `just gate` continua passando e o YAML é válido (`python3 -c "import yaml,sys; yaml.safe_load(open('.github/workflows/ci.yml'))"` se pyyaml existir; senão revisão manual).
