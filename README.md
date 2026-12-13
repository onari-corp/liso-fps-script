# Liso FPS · script do Windows

Código aberto do arquivo que o [Liso FPS](https://liso-fps.guilhermeborgesgv.workers.dev) entrega para otimizar o Windows para jogos. É um script PowerShell em texto puro: dá para ler cada linha antes de rodar.

## O que o arquivo faz

- Muda só as configurações do Windows que você marcou no site.
- Antes de mexer, cria um ponto de restauração do Windows.
- Guarda como cada configuração estava, em `C:\ProgramData\LisoFPS\backups`, para o menu **Desfazer** voltar tudo.
- Mostra cada passo na tela e pede confirmação antes de aplicar.

## O que ele nunca faz

- Não baixa nem instala programas.
- Não envia dados para nós nem para ninguém.
- Não tem código escondido ou embaralhado.
- Não desliga o antivírus, o firewall nem as atualizações do Windows.

O único ajuste que reduz uma proteção do Windows é o da proteção VBS, no perfil Avançado. Ele avisa isso no próprio nome e pode ser desmarcado.

## Arquivos

| Arquivo | Para que serve |
| --- | --- |
| [`Liso-FPS.ps1`](Liso-FPS.ps1) | O modelo com todo o código. O site só troca o bloco `LISO:SELECAO` (perfil e lista de ajustes). |
| [`Liso-Connection.ps1`](Liso-Connection.ps1) | O Liso Connection, arquivo único e igual para todos: escolhe o DNS mais rápido, testa a conexão, limpa o cache de DNS e ajusta a placa de rede. É exatamente o arquivo que o site entrega em `/conexao`. |
| [`Liso-FPS-Diagnostico.ps1`](Liso-FPS-Diagnostico.ps1) | O Diagnóstico do Assistente Liso: só lê o PC (Windows, processador, placa de vídeo, memória e algumas configurações) e salva um relatório em texto. Não muda nada. É exatamente o arquivo que o site entrega. |
| [`perfis/`](perfis) | Os arquivos oficiais de cada perfil, exatamente iguais aos que o site entrega. |
| [`SHA256SUMS.txt`](SHA256SUMS.txt) | A impressão digital (SHA-256) de cada arquivo oficial. |

## Como conferir o arquivo que você baixou

1. Abra o PowerShell na pasta do arquivo.
2. Rode `Get-FileHash .\Liso-FPS-Basico.ps1` (troque pelo nome do seu arquivo).
3. O resultado tem que ser igual ao de `SHA256SUMS.txt`. Você também pode buscar esse código no [VirusTotal](https://www.virustotal.com).

Se você mudar os ajustes de um perfil no site, o arquivo é montado no seu navegador a partir deste mesmo modelo. Só muda a lista de ajustes no começo dele.

## Ajustes por perfil

Cada ajuste tem quatro partes no script: **Detectar** (salva o estado atual), **Aplicar**, **Verificar** e **Reverter**. Para ver exatamente o que um ajuste altera, procure por `Register-LisoAjuste -Id '<id>'` em `Liso-FPS.ps1`.

### Básico

| Ajuste | O que muda | Id no script |
| --- | --- | --- |
| Ligar o Modo de Jogo do Windows | Liga o Modo de Jogo. Com ele, o Windows dá prioridade ao jogo aberto e segura tarefas de fundo. | `jogo` |
| Parar a gravação automática de jogos | Desliga a gravação em segundo plano, que fica gravando os últimos minutos do jogo sem você pedir. | `captura` |
| Desligar a barra do Xbox (Win + G) | Desliga a barra do Xbox que abre por cima do jogo com Win + G ou com o botão do controle. | `gamebar` |
| PC não reinicia sozinho para atualizar (10h-4h) | O Windows continua se atualizando, mas não reinicia sozinho entre 10h e 4h. Assim ele não desliga no meio da partida. | `horario` |
| Tirar a aceleração do mouse | Desliga a opção Aumentar precisão do ponteiro, que acelera o cursor conforme a velocidade do movimento. Jogos que leem o mouse direto já ignoram essa opção. | `ponteiro` |
| Tirar transparência e animações | Desliga a transparência e as animações de janelas e da barra de tarefas. O Windows fica mais leve. | `visuais` |
| Shift não abre janela no meio do jogo | Desliga os atalhos de acessibilidade que abrem uma janela quando você aperta Shift cinco vezes ou segura uma tecla. Os recursos continuam disponíveis nas Configurações. | `teclas-aderentes` |
| Desligar dicas e propagandas do Windows | Para as sugestões no menu Iniciar, as dicas, a tela de "terminar de configurar" e a instalação automática de apps sugeridos. | `dicas` |
| Menos atraso em jogos no modo janela | Liga as otimizações para jogos em janela do Windows 11. Jogos em janela ou tela cheia sem bordas ficam com menos atraso, quase como em tela cheia. | `janela` |
| Limpar arquivos inúteis (libera espaço) | Apaga arquivos temporários, downloads antigos do Windows Update, relatórios de erro e esvazia a lixeira. Só apaga arquivos com mais de 1 hora e nunca mexe em Downloads, Documentos ou no cache de shaders dos jogos. | `limpeza` |

### Intermediário (inclui o anterior)

| Ajuste | O que muda | Id no script |
| --- | --- | --- |
| Modo de energia do Windows no máximo | Ativa o plano Alto desempenho do Windows. O PC passa a priorizar desempenho em vez de economizar energia, também no notebook. | `modo-energia` |
| Processador acelera mais rápido | O processador sobe a velocidade assim que o jogo pede, sem esperar. Gasta um pouco mais de energia. | `preferencia-cpu` |
| Todos os efeitos visuais no mínimo | Usa a opção do Windows Ajustar para obter melhor desempenho, que desliga sombras, animações e suavizações de uma vez. | `visual-desempenho` |
| Desligar a hibernação (libera espaço) | Desliga a hibernação e apaga o arquivo dela, que ocupa vários GB no disco. O PC passa a desligar por completo. | `hibernacao` |
| Placa de vídeo organiza o próprio trabalho | Liga o agendamento de GPU por hardware: a placa de vídeo passa a organizar a própria fila de trabalho, o que pode reduzir atraso. Depende do Windows e do driver. | `gpu-hardware` |
| Programas abrem sem espera ao ligar o PC | Tira a espera que o Windows coloca antes de abrir os programas que iniciam com o PC. | `inicializacao` |
| Escolher programas que abrem com o Windows | Mostra a lista de programas que abrem sozinhos com o Windows e você escolhe quais desligar, do mesmo jeito que o Gerenciador de Tarefas. O antivírus nunca aparece na lista. | `inicio-programas` |
| Bloquear apps rodando escondidos | Impede que os apps da Microsoft Store fiquem rodando em segundo plano quando estão fechados. | `apps-fundo` |
| Edge não fica aberto escondido | Impede que o Microsoft Edge abra junto com o Windows e continue rodando depois de fechado. Ele só abre quando você clicar. | `edge-fundo` |
| Tirar widgets e notícias da barra de tarefas | Desliga os widgets e o painel de notícias e clima, que ficam carregando conteúdo da internet o tempo todo. | `widgets` |
| Menu Iniciar sem resultados da internet | A pesquisa do menu Iniciar passa a procurar só no seu PC, sem buscar no Bing. Fica mais rápida e não abre o navegador sem querer. | `pesquisa-web` |
| Parar de enviar atualizações a outros PCs | O Windows para de usar a sua internet para enviar atualizações a outros computadores. Você continua recebendo as suas normalmente. | `entrega` |
| Enviar menos dados de uso para a Microsoft | Reduz os dados de diagnóstico ao mínimo permitido e desliga anúncios e dicas personalizados com base no seu uso. | `telemetria` |

### Avançado (inclui o anterior)

| Ajuste | O que muda | Id no script |
| --- | --- | --- |
| Instalar o plano de energia do Liso | Cria e ativa o plano de energia Liso FPS, com processador, USB e SSD ajustados para jogos. | `energia` |
| Turbo do processador sempre no máximo | Deixa o turbo (boost) do processador sempre liberado no máximo, também no notebook. Gasta mais energia. | `turbo` |
| Windows não corta a energia do jogo | Desliga a limitação de energia do Windows, que reduz a energia de programas para economizar. | `limitacao` |
| Jogos com prioridade no processador e na placa | Ajusta o agendador multimídia do Windows para dar mais prioridade às tarefas marcadas como jogo e reservar menos tempo para tarefas de fundo. O efeito varia conforme a versão do Windows. | `prioridade-jogos` |
| Relógio do Windows mais preciso nos jogos | Faz o Windows 11 respeitar a precisão de tempo que o jogo pede, mesmo com a janela em segundo plano. Ajuda a manter o tempo entre quadros estável. | `timer` |
| SSD sem modo de economia | O SSD NVMe para de entrar em modo de economia, para responder sempre rápido. Depende do controlador do SSD. | `nvme` |
| Portas USB sem modo de economia | As portas USB param de desligar para economizar, evitando cortes no mouse, teclado e headset. | `usb` |
| Desligar a compressão de memória (16 GB+) | Só em PCs com 16 GB de RAM ou mais. O processador deixa de comprimir a memória e fica com mais folga. | `compressao` |
| Processador sem modo de descanso (+temperatura) | O processador não entra em modo de descanso e responde na hora. Aumenta o consumo e a temperatura. | `ociosidade` |
| Desligar a proteção VBS (+FPS, -segurança) | Desliga a segurança baseada em virtualização e a integridade de memória. Pode dar alguns FPS a mais em processadores mais antigos, mas o Windows fica menos protegido contra ataques avançados. | `vbs` |
Itens marcados como "em breve" no script (NVIDIA, placa de vídeo, HDR, não perturbe) ainda não fazem nada e não aparecem no site.

## Liso Connection

Arquivo separado do Liso FPS, para a conexão. Cada ação pede confirmação, e o menu **Desfazer** volta o DNS e a placa de rede como estavam (o estado original fica em `C:\ProgramData\LisoFPS\connection`).

- **Escolher o DNS mais rápido:** testa Cloudflare, Google, Quad9, OpenDNS, AdGuard e o DNS atual no seu PC e troca pelo que você escolher. Não baixa o ping dentro do jogo: acelera sites, launchers e busca de partida.
- **Testar minha conexão:** ping, oscilação e perda de pacotes até o roteador e até a internet.
- **Limpar o cache de DNS.**
- **Placa de rede no máximo:** tira o modo de economia de energia da placa.
- **Dados sem espera (opcional):** só ajuda jogos antigos que usam TCP.

O arquivo só envia consultas de DNS e pings de teste, e nunca baixa nem instala nada. Para conferir, rode `Get-FileHash .\Liso-Connection.ps1` e compare com `SHA256SUMS.txt`.

## Achou um problema?

Abra uma [issue](../../issues), escreva para onari.support@gmail.com ou chame no [Discord](https://discord.gg/vSeW6UWsyF).

## Licença

[MIT](LICENSE). Feito pela Onari, no Brasil. Projeto independente, sem ligação com a Microsoft.
