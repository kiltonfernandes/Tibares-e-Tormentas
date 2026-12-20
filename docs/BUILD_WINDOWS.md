# Padrão de distribuição do Godot

A edição ativa de Tibares & Tormentas utiliza Godot 4.8 e Windows x86-64 como alvo portátil principal. A ROM Mega Drive é histórica e fica preservada sem alterações.

## Jogador

- O arquivo EXE contém a engine de execução e os dados do jogo incorporados. Você pode executá-lo sem instalar o editor.
- O ZIP contém o mesmo EXE, as artes de divulgação, o ícone, oito músicas, o banco de efeitos, instruções e licenças.
- A resolução inicial é 1280 × 720. Use F11 ou o botão View/Back do controle para alternar tela cheia.
- Os arquivos de distribuição não são assinados digitalmente. A incorporação do PCK pode causar alertas de reputação no Windows.
- O projeto permanece disponível para desenvolvedores. RetroArch usa a ROM histórica separada, enquanto o EXE roda nativamente no Windows.

## Desenvolvedor

Instale o Godot 4.8 padrão e seus templates oficiais de exportação. No Linux, com Python 3.11 ou superior, rode o comando abaixo.

```sh
bash scripts/build_windows.sh
```

O script importa recursos, executa os testes em `tests/*.gd`, exporta o executável x64 e executa novamente `tests/smoke.gd` usando os dados incorporados no EXE, fora do diretório do projeto. Em seguida gera o ZIP e os hashes SHA-256 em `dist/windows/`. O diretório é ignorado pelo Git. A execução do teste com o runtime Linux valida o pacote exportado, mas não substitui o teste da aplicação Windows.

## Regra de release

- A cada push na branch main, o workflow Windows x64 portable executa a mesma rotina com Godot 4.8 fixado e hashes oficiais dos downloads verificados.
- Depois da exportação, um segundo trabalho no Windows x64 verifica o hash e inicia o EXE sozinho por 30 quadros em modo headless. Se o processo falhar ou o registro indicar um erro do motor ou do jogo, a publicação é interrompida. O último trabalho verifica os dois hashes e publica os arquivos testados. O tag inclui a versão e a numeração da execução.
- Os nomes de download permanecem fixos, mantendo válidos os links de release latest do README.
- O changelog do README deve ser atualizado sempre que a versão em `project.godot` mudar.


O teste no Windows confirma a inicialização sem janela. As interações visuais, o áudio e o uso de um controle físico precisam de testes próprios. A edição do Windows mantém o progresso em `%APPDATA%\Godot\app_userdata\Tibares & Tormentas\malpetrim-v3.json`. A V3 lê a gravação da V2 quando a nova ainda não existe. O ZIP também inclui o guia de jogo. Consulte o [relatório de validação](VALIDACAO_V3.md).
