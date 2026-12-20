#!/usr/bin/env bash
# Pacote portátil do jogo, com os dados incorporados no executável x64.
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

# O Godot pode sair com código zero após uma exceção de GDScript. Verifique
# apenas os prefixos do motor, ignorando cores ANSI e nomes de recursos.
run_godot() {
    local logfile="$TMP/godot.log"
    "$GODOT" --headless "$@" 2>&1 | tee "$logfile"
    python3 - "$logfile" <<'PY'
import pathlib, re, sys
log = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace")
log = re.sub(r"\x1b\[[0-9;]*[mK]", "", log)
errors = [line for line in log.splitlines() if re.match(r"^\s*(?:SCRIPT ERROR|ERROR):", line)]
if errors:
    sys.exit("Erro de GDScript durante a compilação ou o teste. " + errors[0].strip())
PY
}

run_godot --path "$ROOT" --editor --import --quit
for suite in tests/*.gd; do
    echo "Teste de projeto: $suite"
    run_godot --path "$ROOT" --script "$suite"
done
run_godot --path "$ROOT" --export-release "Windows Desktop" "$EXE"
test -s "$EXE"
# Repetir os testes com os recursos do EXE, longe do projeto e do seu cache.
cp tests/smoke.gd "$TMP/smoke_export.gd"
(cd "$TMP" && run_godot --main-pack "$EXE" --script "$TMP/smoke_export.gd")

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
(cd "$TMP" && run_godot --script "$TMP/licenses.gd" -- "$TMP/GODOT-LICENCAS.txt")
test -s "$TMP/GODOT-LICENCAS.txt"

cat > "$TMP/LEIA-ME.txt" <<INFO
TIBARES & TORMENTAS | CONTOS DE MALPETRIM
Versão $VERSION · Windows x86-64 · Godot 4.8

Extraia o ZIP e abra Tibares-e-Tormentas-Windows-x64.exe no Windows.
O jogo inclui o motor e os arquivos de que precisa. Dispensa instalação.
O executável não possui assinatura digital.

PRIMEIRA SESSÃO

Em O Troco que Fugiu, quatro aventureiros tentam recuperar as moedas que
escaparam de uma taverna em Malpetrim. A campanha para iniciantes salva o
progresso por etapa. Quando voltar, retome do último ponto salvo.
Uma One-shot tem 1, 2 ou 4 episódios. O tempo sugerido é uma estimativa.
Em Malpetrim, aceite um pedido no Mural de contratos. Para descansar,
procure a Taverna. Veja o guia GUIA_V3.md para conhecer os outros serviços.
A V3 importa o progresso da V2 e salva em um arquivo separado.

CONTROLES

Direcional do controle ou setas     Percorrer opções e casas
A ou Enter                          Confirmar
B                                   Voltar
LB ou RB                            Alternar alvo ou página
Start ou Esc                        Pausar
View ou F11                         Alternar tela cheia
Mouse                               Apontar e clicar nas opções e casas

CONTEÚDO DO PACOTE

Use as imagens da pasta artes para personalizar a sua biblioteca.
A pasta som reúne a trilha original e o banco de efeitos do jogo.
Consulte CREDITOS.txt para conhecer as fontes e as licenças do projeto.

https://github.com/kiltonfernandes/Tibares-e-Tormentas
INFO

cat > "$TMP/CREDITOS.txt" <<'INFO'
TIBARES & TORMENTAS | CONTOS DE MALPETRIM

Projeto independente de fã. As referências ao cenário de Tormenta e a
Malpetrim pertencem aos respectivos titulares. Este projeto não tem
afiliação oficial com os detentores das marcas citadas.

MÚSICA E SOM
As oito músicas, as paisagens sonoras e os efeitos foram sintetizados
para este jogo. Os arquivos em som acompanham a versão portátil.

CÓDIGO, REGRAS E FONTES
O código original do projeto usa a licença MIT, disponível em LICENSE.txt.
GODOT-LICENCAS.txt traz os créditos e as licenças do motor Godot e de seus
componentes. A pasta licencas traz a Open Game License 1.0a e os créditos
das regras abertas em ogl.txt, além das licenças SIL Open Font License das
famílias tipográficas Alegreya, Atkinson Hyperlegible e Pixelify Sans.

AGRADECIMENTOS
À comunidade do Godot e aos autores das regras abertas e das fontes que
tornaram este jogo possível. A quem se senta à mesa para jogar, obrigado
por dar vida a Malpetrim.
INFO

python3 - "$ROOT" "$EXE" "$ZIP" "$TMP" <<'PY'
import hashlib, pathlib, sys, zipfile
root, exe, out, tmp = map(pathlib.Path, sys.argv[1:])
assets = root / 'assets'
entries = {exe.name: exe, 'LICENSE.txt': root / 'LICENSE', 'licencas/ogl.txt': root / 'data/ogl.txt'}
entries['GUIA_V3.md'] = root / 'docs/GUIA_V3.md'
for name in ('LEIA-ME.txt', 'CREDITOS.txt', 'GODOT-LICENCAS.txt'):
    entries[name] = tmp / name
for name in ('alegreya-OFL.txt', 'atkinsonhyperlegible-OFL.txt', 'pixelifysans-OFL.txt'):
    entries['licencas/' + name] = assets / 'fonts' / name
entries['artes/tibar.png'] = assets / 'world' / 'tibar.png'
for name in ('capa.png', 'hero-landscape.png', 'logo.png'):
    entries['artes/' + name] = assets / 'branding' / name
for name in ('menu.ogg', 'tavern.ogg', 'market.ogg', 'port.ogg', 'battle.ogg',
             'boss.ogg', 'victory.ogg', 'defeat.ogg', 'foley.wav'):
    entries['som/' + name] = assets / 'sound' / name
for path in entries.values():
    if not path.is_file() or path.stat().st_size == 0:
        sys.exit(f'Arquivo de distribuição ausente ou vazio: {path}')
with zipfile.ZipFile(out, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for name, path in entries.items():
        z.write(path, name)
with zipfile.ZipFile(out) as z:
    if set(z.namelist()) != set(entries) or z.testzip() is not None:
        sys.exit('Falha na validação do ZIP.')
with (out.parent / 'SHA256SUMS.txt').open('w', encoding='ascii') as sums:
    for path in (exe, out):
        with path.open('rb') as file:
            digest = hashlib.file_digest(file, 'sha256').hexdigest()
        sums.write(f'{digest}  {path.name}\n')
PY
(cd "$OUT" && sha256sum -c SHA256SUMS.txt)
printf 'Build concluída em %s (%s)\n' "$OUT" "$VERSION"
