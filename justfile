# Usa o Flutter fixado pelo flake (.toolchain) quando existir; senão o do PATH.
flutter := if path_exists(".toolchain/bin/flutter") == "true" { ".toolchain/bin/flutter" } else { "flutter" }
dart := if path_exists(".toolchain/bin/dart") == "true" { ".toolchain/bin/dart" } else { "dart" }

default:
    @just --list

# cria/atualiza o symlink .toolchain com o Flutter do flake
toolchain:
    nix build .#flutter -o .toolchain

# baixa dependências do pub
deps:
    {{flutter}} pub get

# gera código (drift, freezed, json_serializable)
gen:
    {{dart}} run build_runner build --delete-conflicting-outputs

# formata o código
fmt:
    {{dart}} format lib test

# quality gate rápido: formatação + análise estática + testes
gate:
    {{dart}} format --output=none --set-exit-if-changed lib test
    {{flutter}} analyze
    {{flutter}} test

# roda no celular conectado (requer devShell android)
run:
    nix develop .#android -c flutter run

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
    {{flutter}} test test/core/{{mod}}

# gate de uma tela: format + analyze + testes de test/features/<f>
gate-feature f:
    {{dart}} format --output=none --set-exit-if-changed lib test
    {{flutter}} analyze
    {{flutter}} test test/features/{{f}}
