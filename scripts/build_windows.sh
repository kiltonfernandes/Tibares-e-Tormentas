#!/usr/bin/env bash
# Build a self-contained Windows x64 executable and a portable ZIP.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
cd "$ROOT"
VERSION="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
test -n "$VERSION"
mkdir -p dist/windows
touch dist/.gdignore
OUT="$ROOT/dist/windows"
EXE="$OUT/Tibares-e-Tormentas-Windows-x64.exe"
ZIP="$OUT/Tibares-e-Tormentas-Windows-x64.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
rm -f "$EXE" "$ZIP" "$OUT/SHA256SUMS.txt"
"$GODOT" --headless --path "$ROOT" --editor --import --quit
"$GODOT" --headless --path "$ROOT" --script tests/smoke.gd
"$GODOT" --headless --path "$ROOT" --export-release "Windows Desktop" "$EXE"
test -s "$EXE"
# Check the actual embedded data, rather than the source tree.
cp tests/smoke.gd "$TMP/smoke_export.gd"
(cd "$TMP" && "$GODOT" --headless --main-pack "$EXE" --script "$TMP/smoke_export.gd")
cat > "$TMP/licenses.gd" <<'GDSCRIPT'
extends SceneTree
func _initialize() -> void:
	var f = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("Godot Engine\n\n" + Engine.get_license_text() + "\n\n")
	var licenses = Engine.get_license_info()
	for key in licenses:
		f.store_string(str(key) + "\n" + str(licenses[key]) + "\n\n")
	f.store_string("Copyright information:\n" + JSON.stringify(Engine.get_copyright_info(), "\t"))
	f.close()
	quit()
GDSCRIPT
(cd "$TMP" && "$GODOT" --headless --script "$TMP/licenses.gd" -- "$TMP/GODOT-LICENCAS.txt")
test -s "$TMP/GODOT-LICENCAS.txt"
cat > "$TMP/LEIA-ME.txt" <<INFO
TIBARES & TORMENTAS: CONTOS DE MALPETRIM
Versão $VERSION | Windows x86-64 | Godot 4.8

Extraia o ZIP e abra Tibares-e-Tormentas-Windows-x64.exe.
O arquivo EXE contém o jogo e o runtime; não requer o editor Godot.
F11 ou botão View/Back alterna entre janela e tela cheia.
D-pad/setas: selecionar. A/Enter: confirmar. B/Esc: voltar.
Mouse: selecionar e clicar. Salvar partida ainda não está disponível.
O executável não possui assinatura digital.
Código-fonte: https://github.com/kiltonfernandes/Tibares-e-Tormentas
Licenças do jogo e da engine estão nesta pasta.
INFO
python3 - "$ROOT" "$EXE" "$ZIP" "$TMP" <<'PY'
import hashlib, pathlib, sys, zipfile
root, exe, out, tmp = map(pathlib.Path, sys.argv[1:])
with zipfile.ZipFile(out, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    z.write(exe, exe.name)
    z.write(root/'LICENSE', 'LICENSE.txt')
    for name in ('LEIA-ME.txt', 'GODOT-LICENCAS.txt'):
        z.write(tmp/name, name)
    for name in ('capa.png', 'hero-landscape.png', 'logo.png'):
        z.write(root/'assets'/'branding'/name, 'artes/'+name)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
for path in (exe, out):
    with path.open('rb') as f: digest = hashlib.file_digest(f, 'sha256').hexdigest()
    with (out.parent/'SHA256SUMS.txt').open('a') as f: f.write(f'{digest}  {path.name}\n')
PY
(cd "$OUT" && sha256sum -c SHA256SUMS.txt)
printf 'Build concluída: %s (%s)\n' "$OUT" "$VERSION"
