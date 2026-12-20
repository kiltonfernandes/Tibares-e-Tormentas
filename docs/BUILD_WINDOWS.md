# Padrão de distribuição do Godot

A edição ativa de Tibares & Tormentas utiliza Godot 4.8 e Windows x86-64 como alvo portátil principal. A ROM Mega Drive é histórica e fica preservada sem alterações.

## Jogador

- O arquivo EXE contém a engine de execução e os dados do jogo incorporados; o editor Godot não é necessário.
- O ZIP contém o mesmo EXE, as três artes para a biblioteca do jogador, instruções e licenças.
- A resolução inicial é 1280 × 720. Use F11 ou o botão View/Back do controle para alternar tela cheia.
- Os arquivos de distribuição não são assinados digitalmente. A incorporação do PCK pode causar alertas de reputação no Windows.
- O projeto permanece disponível para desenvolvedores. RetroArch usa a ROM histórica separada, enquanto o EXE roda nativamente no Windows.

## Desenvolvedor

Instale o Godot 4.8 padrão e seus templates oficiais de exportação. No Linux, execute:

```sh
bash scripts/build_windows.sh
```

O script importa recursos, executa o teste automatizado, exporta o executável x64 e executa novamente o teste usando os dados incorporados no EXE, fora do diretório do projeto. Em seguida gera o ZIP e os hashes SHA-256 em `dist/windows/`. O diretório é ignorado pelo Git. A execução do teste com o runtime Linux valida o pacote exportado, mas não substitui o teste da aplicação Windows.

## Regra de release

- A cada push na branch main, o workflow Windows x64 portable executa a mesma rotina com Godot 4.8 fixado e hashes oficiais dos downloads verificados.
- Somente um build bem-sucedido é publicado como a release mais recente. O tag inclui a versão e a numeração da execução.
- Os nomes de download permanecem fixos, mantendo válidos os links de release latest do README.
- O changelog do README deve ser atualizado sempre que a versão em `project.godot` mudar.
