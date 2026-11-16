# Usa o Flutter fixado pelo flake (.toolchain) quando existir; senão o do PATH.
export LD_LIBRARY_PATH := env_var_or_default("LD_LIBRARY_PATH", "") + (if path_exists(justfile_directory() / ".sqlite/lib") == "true" { ":" + justfile_directory() / ".sqlite/lib" } else { "" })
export FLUTTER_ROOT := env_var_or_default("FLUTTER_ROOT", if path_exists(justfile_directory() / ".toolchain") == "true" { "" + (justfile_directory() / ".toolchain") } else { "" })
flutter := if path_exists(".toolchain/bin/flutter") == "true" { ".toolchain/bin/flutter" } else { "flutter" }
dart := if path_exists(".toolchain/bin/dart") == "true" { ".toolchain/bin/dart" } else { "dart" }
# teste travado vira falha em 60 s; 2 processos de teste por vez (RAM)
test_flags := "--timeout 60s --concurrency 2"

default:
    @just --list

# cria/atualiza o symlink .toolchain com o Flutter do flake
toolchain:
    nix build .#flutter -o .toolchain
    nix build --inputs-from . nixpkgs#sqlite.out -o .sqlite

# baixa dependências do pub
deps:
    {{flutter}} pub get

# gera código (drift, freezed, json_serializable)
gen:
    {{flutter}} pub run build_runner build --delete-conflicting-outputs

# gera os ícones do app para Android
icon:
    {{dart}} run flutter_launcher_icons

# formata o código
fmt:
    {{dart}} format lib test

# quality gate rápido: formatação + análise estática + testes
gate:
    {{dart}} format --output=none --set-exit-if-changed lib test
    {{flutter}} analyze
    {{flutter}} test {{test_flags}}

# roda no celular conectado (requer devShell android)
run:
    nix develop .#android -c flutter run

# gera APK debug em build/app/outputs/flutter-apk/ (requer devShell android)
apk-debug:
    nix develop .#android -c flutter build apk --debug

# gera APK release (requer devShell android)
apk:
    nix develop .#android -c flutter build apk --release

# valida os SVGs de assets/ (compatíveis com flutter_svg)
svg-gate:
    python3 tool/svg_gate.py assets 35

# gate de um módulo do domínio: format + analyze + testes só de test/core/<mod>
gate-mod mod:
    {{dart}} format --output=none --set-exit-if-changed lib test
    {{flutter}} analyze
    {{flutter}} test {{test_flags}} test/core/{{mod}}

# gate de telas: format + analyze + testes de test/features/<f> (aceita várias; gate dos workers)
gate-feature +fs:
    {{dart}} format --output=none --set-exit-if-changed lib test
    {{flutter}} analyze
    {{flutter}} test {{test_flags}} $(for f in {{fs}}; do printf 'test/features/%s ' "$f"; done)
