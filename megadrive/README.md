# Edição Mega Drive / Genesis

Cartucho experimental nativo 68000 (64 KiB). A pasta `../builds` contém a ROM compilada. Abra-a em um emulador compatível com ROMs .bin; não é necessário instalar Godot.

O jogo usa o VDP em 320×224, fonte 5×7 e peças pixeladas originais, paletas, controle de três botões, gerenciamento de PV/PM, iniciativa de cada unidade, grade isométrica 6×6, bloqueios, quatro classes fixas, seis famílias de missões, seis locais, seis contratantes, quatro complicações, dois testes narrativos e IA.

## Gerar ROM

Ambiente comprovado: Linux, Python 3, Zig 0.13.0 (frontend C), libLLVM 19 com backend M68k ativo.

```bash
# Python: pip install ziglang==0.13.0 unicorn==2.1.4
# Instalar libLLVM 19 do sistema (nome do pacote varia conforme distribuição).
# Definir ZIG se o executável estiver fora do PATH.
ZIG=zig ./build.sh
python3 smoke_rom.py ../builds/Tibares-e-Tormentas-MegaDrive.bin
```

O frontend gera LLVM IR específico do M68k; a biblioteca LLVM 19 emite um objeto ELF big-endian. A etapa `link_rom.py` resolve um conjunto restrito de relocations e acrescenta vetores, cabeçalho Sega, checksum e preenchimento. Compilação sem otimização foi escolhida após testes, pois a otimização do backend disponível produziu instruções incorretas em uma rotina. O entrypoint configura interrupções, VDP, paletas, fontes e controle antes de iniciar o loop. Não utiliza API do Godot ou código copiado de jogos comerciais.

O smoke test executa o código de máquina com o Unicorn, CPU M68000, RAM e registradores de VDP/controle simulados. Verifica o cabeçalho/checksum, título, controle, escolha narrativa, batalha, movimento, ataques, consumo de PM e nova sessão. O harness é simplificado. Testes em Genesis Plus GX, BlastEm, Mesen, outros emuladores e console real permanecem necessários. A ROM não possui áudio, SRAM ou interface de personalização de personagens nesta versão.
