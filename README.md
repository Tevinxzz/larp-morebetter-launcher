# LARP More Better Launcher (PT-BR)

Launcher não oficial para o [LARP More Better](https://github.com/larp-more-better/larp-more-better), com a interface do launcher do [VODKA](https://github.com/skuza-oss/vodka).

## O que faz

- **Jogar**: perfil de configurações, console Series S/X, add-ons, gráficos rápidos, desempenho da última partida ou ao vivo (lido do `logs\play.log.err`, as mesmas amostras do painel F9) e botão "Jogar sem Kerosene".
- **Configurações**: todas as opções do `options.ini` (validadas pelo `bin\launch.ps1`) e do `settings.ini` (as mesmas do F10, pelas linhas `; Values:` do template), com busca, filtro "Alteradas", HUD e F10, e editor de teclas (`bindings.ini`). Se o F10 do jogo gravar o `settings.ini`, o launcher atualiza sozinho.
- **Perfis**: perfis próprios, presets do More Better e backups com restauração.
- **Saves**: onde estão os saves, cópia de segurança e abertura do Save Garage ou do GTA VI Save Lab depois da cópia.
- **Mods**: instalar arquivos ou .zip em `mods\`, ligar e desligar .asi e .dll.
- **Runtimes**: DLSS, Streamline, MFG Unlocker, FSR, XeSS, D3D12, SDL3 e o motor, com versão, conferência SHA-256 contra o `SHA256SUMS.txt` e reparo a partir do pacote oficial.
- **Atualizações**: lê as versões do GitHub oficial, baixa, confere o SHA-256, faz backup e instala, preservando `options.ini`, `bindings.ini`, `launcher.ini`, `env.ini`, `game-dir.txt` e os saves.
- **Sistema** e **Logs** (filtro, erros, avisos, engasgos, FPS, ao vivo, copiar).

Toda gravação faz backup antes em `optimization\backups\` e recusa gravar com o jogo aberto.

## Instalar

**Jeito fácil:** baixe o `larp-morebetter-launcher-v*.zip` na aba [Releases](https://github.com/Tevinxzz/larp-morebetter-launcher/releases), extraia dentro da pasta do LARP More Better (a que tem `bin\launch.ps1`) e abra o `LARP-MoreBetter-Launcher.exe`. Depois disso, o launcher avisa e se atualiza sozinho pelas releases deste repositório.

**Compilando:**

1. Copie a pasta `launcher-morebetter` e o `build.cmd` para a pasta do LARP More Better (a que tem `bin\launch.ps1`).
2. Rode `build.cmd`. Ele cria `LARP-MoreBetter-Launcher.exe`.
3. Abra o `LARP-MoreBetter-Launcher.exe`. Precisa do WebView2 Runtime da Microsoft (já vem no Windows 11).

## Licença

GPL-3.0-or-later. A interface usa o CSS, a fonte e os ícones do launcher do VODKA (GPL-3.0-or-later, skuza). A fonte Archivo é SIL OFL (`ui/vodka/fonts/OFL.txt`). As DLLs em `launcher-morebetter/runtime` são do SDK WebView2 da Microsoft (`WebView2-LICENSE.txt`).
