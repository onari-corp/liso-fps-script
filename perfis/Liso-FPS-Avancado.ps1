<#
    Liso FPS · Otimizador de Windows para jogos
    https://lisofps.com.br

    Este arquivo é o modelo do script que o site entrega. O site preenche o bloco
    "LISO:SELECAO" com o perfil e os ajustes escolhidos; o resto é igual para todos.

    Como executar (o site mostra o mesmo passo a passo):
      Arquivo baixado: botão direito no arquivo > Executar com PowerShell.
      Sem baixar nada: copie o comando do site, abra o Terminal (botão direito no
      Iniciar > Terminal), cole e pressione Enter.
    Nos dois casos o script pede permissão de administrador sozinho.

    Nada é alterado sem a sua confirmação. Antes de aplicar, o script cria um ponto
    de restauração do Windows e salva o estado atual de cada ajuste para poder desfazer.
#>

# >>> LISO:SELECAO (preenchido pelo site; não edite à mão)
$LisoPerfil = 'Avançado'
$LisoOrigem = ''
$LisoItens = @(
    @{ Id = 'jogo'; Nome = 'Ligar o Modo de Jogo do Windows' }
    @{ Id = 'captura'; Nome = 'Parar a gravação automática de jogos' }
    @{ Id = 'gamebar'; Nome = 'Desligar a barra do Xbox (Win + G)' }
    @{ Id = 'horario'; Nome = 'PC não reinicia sozinho para atualizar (10h-4h)' }
    @{ Id = 'ponteiro'; Nome = 'Tirar a aceleração do mouse' }
    @{ Id = 'visuais'; Nome = 'Tirar transparência e animações' }
    @{ Id = 'teclas-aderentes'; Nome = 'Shift não abre janela no meio do jogo' }
    @{ Id = 'dicas'; Nome = 'Desligar dicas e propagandas do Windows' }
    @{ Id = 'janela'; Nome = 'Menos atraso em jogos no modo janela' }
    @{ Id = 'limpeza'; Nome = 'Limpar arquivos inúteis (libera espaço)' }
    @{ Id = 'modo-energia'; Nome = 'Modo de energia do Windows no máximo' }
    @{ Id = 'preferencia-cpu'; Nome = 'Processador acelera mais rápido' }
    @{ Id = 'visual-desempenho'; Nome = 'Todos os efeitos visuais no mínimo' }
    @{ Id = 'hibernacao'; Nome = 'Desligar a hibernação (libera espaço)' }
    @{ Id = 'gpu-hardware'; Nome = 'Placa de vídeo organiza o próprio trabalho' }
    @{ Id = 'inicializacao'; Nome = 'Programas abrem sem espera ao ligar o PC' }
    @{ Id = 'inicio-programas'; Nome = 'Escolher programas que abrem com o Windows' }
    @{ Id = 'apps-fundo'; Nome = 'Bloquear apps rodando escondidos' }
    @{ Id = 'edge-fundo'; Nome = 'Edge não fica aberto escondido' }
    @{ Id = 'widgets'; Nome = 'Tirar widgets e notícias da barra de tarefas' }
    @{ Id = 'pesquisa-web'; Nome = 'Menu Iniciar sem resultados da internet' }
    @{ Id = 'entrega'; Nome = 'Parar de enviar atualizações a outros PCs' }
    @{ Id = 'telemetria'; Nome = 'Enviar menos dados de uso para a Microsoft' }
    @{ Id = 'energia'; Nome = 'Instalar o plano de energia do Liso' }
    @{ Id = 'turbo'; Nome = 'Turbo do processador sempre no máximo' }
    @{ Id = 'limitacao'; Nome = 'Windows não corta a energia do jogo' }
    @{ Id = 'prioridade-jogos'; Nome = 'Jogos com prioridade no processador e na placa' }
    @{ Id = 'timer'; Nome = 'Relógio do Windows mais preciso nos jogos' }
    @{ Id = 'nvme'; Nome = 'SSD sem modo de economia' }
    @{ Id = 'usb'; Nome = 'Portas USB sem modo de economia' }
    @{ Id = 'compressao'; Nome = 'Desligar a compressão de memória (16 GB+)' }
    @{ Id = 'ociosidade'; Nome = 'Processador sem modo de descanso (+temperatura)' }
    @{ Id = 'vbs'; Nome = 'Desligar a proteção VBS (+FPS, -segurança)' }
    @{ Id = 'copilot-ia'; Nome = 'Tirar o Copilot e os recursos de IA do Windows' }
    @{ Id = 'mpo'; Nome = 'Imagem da tela sem camadas extras (menos travadas)' }
)
# <<< LISO:SELECAO

$LisoVersao = '0.1.0'
$LisoSite = 'https://lisofps.com.br'
$LisoDiscord = 'https://discord.gg/vSeW6UWsyF'
$LisoEmail = 'onari.support@gmail.com'
$LisoPasta = Join-Path $env:ProgramData 'LisoFPS'
$LisoBackups = Join-Path $LisoPasta 'backups'
$LisoLogs = Join-Path $LisoPasta 'logs'

# ---------------------------------------------------------------------------
# Preparação: acentos, janela, 64 bits e administrador
# ---------------------------------------------------------------------------

try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
try { $Host.UI.RawUI.WindowTitle = "Liso FPS $LisoVersao" } catch { }

function Test-LisoAdmin {
    $identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
    return ([Security.Principal.WindowsPrincipal]$identidade).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Reabre o script do jeito certo: em 64 bits e como administrador.
# Pelo arquivo, usa o próprio caminho; pelo comando do site, baixa de novo da mesma origem.
function Restart-Liso {
    param([string]$Motivo)
    $powershell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
        $powershell = Join-Path $env:WINDIR 'Sysnative\WindowsPowerShell\v1.0\powershell.exe'
    }
    if ($PSCommandPath) {
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    } elseif ($LisoOrigem) {
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$LisoOrigem' | iex`""
    } else {
        Write-Host ''
        Write-Host "  $Motivo" -ForegroundColor Yellow
        Write-Host '  Abra o Terminal como administrador e execute o Liso FPS novamente.' -ForegroundColor Yellow
        [void](Read-Host '  Pressione Enter para sair')
        exit 1
    }
    try {
        Start-Process -FilePath $powershell -ArgumentList $argumentos -Verb RunAs
    } catch {
        Write-Host ''
        Write-Host '  O Liso FPS precisa de permissão de administrador para ajustar o Windows.' -ForegroundColor Yellow
        Write-Host '  A permissão foi recusada. Nada foi alterado.' -ForegroundColor Yellow
        [void](Read-Host '  Pressione Enter para sair')
    }
    exit
}

if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
    Restart-Liso 'Este PowerShell é de 32 bits.'
}
if (-not (Test-LisoAdmin)) {
    Restart-Liso 'O Liso FPS precisa ser executado como administrador.'
}

# Arquivo baixado pelo navegador vem marcado como "da internet". Tirar a marca evita
# avisos ao abrir de novo pelo mesmo arquivo.
if ($PSCommandPath) { Unblock-File -LiteralPath $PSCommandPath -ErrorAction SilentlyContinue }

foreach ($pasta in @($LisoPasta, $LisoBackups, $LisoLogs)) {
    if (-not (Test-Path -LiteralPath $pasta)) { New-Item -ItemType Directory -Path $pasta -Force | Out-Null }
}
$LisoLogAtual = Join-Path $LisoLogs ("liso-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))

# ---------------------------------------------------------------------------
# Registro (log) e componentes visuais
# ---------------------------------------------------------------------------

$Cor = @{
    Marca  = 'Cyan'
    Texto  = 'White'
    Suave  = 'DarkGray'
    Ok     = 'Green'
    Aviso  = 'Yellow'
    Erro   = 'Red'
    Info   = 'Cyan'
}

function Write-LisoLog {
    param([string]$Mensagem, [string]$Nivel = 'INFO')
    $linha = '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f (Get-Date), $Nivel, $Mensagem
    try { Add-Content -LiteralPath $LisoLogAtual -Value $linha -Encoding UTF8 } catch { }
}

# Etiqueta colorida, o nome do ajuste e, depois de uma barra vertical, o detalhe (aviso, motivo ou situação).
function Write-LisoStatus {
    param([string]$Etiqueta, [string]$Mensagem, [string]$CorEtiqueta = $Cor.Ok, [string]$Detalhe = '', [string]$CorMensagem = $Cor.Texto)
    Write-Host '  ' -NoNewline
    Write-Host ('{0,-9}' -f $Etiqueta) -ForegroundColor $CorEtiqueta -NoNewline
    Write-Host " $Mensagem" -ForegroundColor $CorMensagem -NoNewline
    if ($Detalhe) {
        Write-Host ' | ' -ForegroundColor $Cor.Suave -NoNewline
        Write-Host $Detalhe -ForegroundColor $CorMensagem -NoNewline
    }
    Write-Host ''
    Write-LisoLog ($(if ($Detalhe) { "$Etiqueta $Mensagem | $Detalhe" } else { "$Etiqueta $Mensagem" }))
}

function Show-LisoLogo {
    $liso = @(
        '██╗     ██╗███████╗ ██████╗ ',
        '██║     ██║██╔════╝██╔═══██╗',
        '██║     ██║███████╗██║   ██║',
        '██║     ██║╚════██║██║   ██║',
        '███████╗██║███████║╚██████╔╝',
        '╚══════╝╚═╝╚══════╝ ╚═════╝ '
    )
    $fps = @(
        '   ███████╗██████╗ ███████╗',
        '   ██╔════╝██╔══██╗██╔════╝',
        '   █████╗  ██████╔╝███████╗',
        '   ██╔══╝  ██╔═══╝ ╚════██║',
        '   ██║     ██║     ███████║',
        '   ╚═╝     ╚═╝     ╚══════╝'
    )
    Write-Host ''
    for ($i = 0; $i -lt $liso.Count; $i++) {
        Write-Host '   ' -NoNewline
        Write-Host $liso[$i] -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $fps[$i] -ForegroundColor $Cor.Marca
    }
    Write-Host ''
    Write-Host "   Otimizador de Windows para jogos  ·  versão $LisoVersao" -ForegroundColor $Cor.Suave
    Write-Host ''
}

function Write-LisoLinha {
    Write-Host ('   ' + ('─' * 58)) -ForegroundColor $Cor.Suave
}

function Write-LisoTitulo {
    param([string]$Titulo)
    Clear-Host
    Show-LisoLogo
    Write-Host "   $Titulo" -ForegroundColor $Cor.Texto
    Write-LisoLinha
    Write-Host ''
}

function Write-LisoCampo {
    param([string]$Rotulo, [string]$Valor, [string]$CorValor = $Cor.Texto)
    Write-Host ('   {0,-14}' -f $Rotulo) -ForegroundColor $Cor.Suave -NoNewline
    Write-Host $Valor -ForegroundColor $CorValor
}

function Read-LisoTecla {
    param([string]$Pergunta = '   Escolha uma opção')
    Write-Host ''
    Write-Host "$Pergunta " -ForegroundColor $Cor.Suave -NoNewline
    try {
        $tecla = [Console]::ReadKey($true).KeyChar
        Write-Host $tecla
        return [string]$tecla
    } catch {
        return (Read-Host)
    }
}

function Confirm-Liso {
    param([string]$Pergunta)
    $resposta = Read-LisoTecla "   $Pergunta [S/N]"
    return ($resposta -match '^[sSyY]')
}

function Wait-Liso {
    Write-Host ''
    Write-Host '   Pressione qualquer tecla para voltar ao menu...' -ForegroundColor $Cor.Suave -NoNewline
    try { [void][Console]::ReadKey($true) } catch { [void](Read-Host) }
}

# ---------------------------------------------------------------------------
# Ajustes: cada item do catálogo do site tem uma entrada aqui, pela mesma Id.
# Contrato de cada ajuste (todos recebem o próprio ajuste em $A):
#   Aplicavel -> $true, ou um texto dizendo por que não vale para este PC
#   Detectar  -> devolve o estado atual (o que for preciso para desfazer depois)
#   Aplicar   -> faz a alteração
#   Verificar -> devolve $true se o estado desejado foi atingido
#   Reverter  -> recebe o estado salvo por Detectar ($E) e devolve o Windows a ele
# Atalhos: -Registro (lista de LisoReg) e -Energia (lista de En, valores do plano
# de energia ativo, na tomada e na bateria) montam as quatro partes sozinhos.
# Sem Aplicar, o ajuste aparece como "em breve" e nada é alterado.
# A ordem de registro é a ordem de aplicação (energia antes dos ajustes finos).
# ---------------------------------------------------------------------------

$LisoAjustes = @{}
$LisoOrdem = New-Object System.Collections.ArrayList

function Register-LisoAjuste {
    param(
        [Parameter(Mandatory)][string]$Id,
        [string]$Nome = '',
        [bool]$Reinicio = $false,
        [bool]$SemDesfazer = $false,
        [object[]]$Registro = @(),
        [object[]]$Energia = @(),
        [scriptblock]$Aplicavel = { $true },
        [scriptblock]$Detectar,
        [scriptblock]$Aplicar,
        [scriptblock]$Verificar,
        [scriptblock]$Reverter
    )
    if ($Registro.Count) {
        $Detectar = $LisoRegDetectar; $Aplicar = $LisoRegAplicar; $Verificar = $LisoRegVerificar; $Reverter = $LisoRegReverter
    }
    if ($Energia.Count) {
        $Detectar = $LisoEnergiaDetectar; $Aplicar = $LisoEnergiaAplicar; $Verificar = $LisoEnergiaVerificar; $Reverter = $LisoEnergiaReverter
        if ($Aplicavel.ToString().Trim() -eq '$true') { $Aplicavel = $LisoEnergiaAplicavel }
    }
    $LisoAjustes[$Id] = [pscustomobject]@{
        Id = $Id; Nome = $(if ($Nome) { $Nome } else { $Id }); Implementado = [bool]$Aplicar; Reinicio = $Reinicio; SemDesfazer = $SemDesfazer
        Registro = $Registro; Energia = $Energia; Aplicavel = $Aplicavel
        Detectar = $Detectar; Aplicar = $Aplicar; Verificar = $Verificar; Reverter = $Reverter
    }
    [void]$LisoOrdem.Add($Id)
}

function Get-LisoBuild {
    return [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).CurrentBuildNumber
}

# --- Registro -------------------------------------------------------------

function Get-LisoRegValor {
    param([string]$Caminho, [string]$Nome)
    $chave = Get-Item -LiteralPath $Caminho -ErrorAction SilentlyContinue
    if (-not $chave -or ($chave.GetValueNames() -notcontains $Nome)) {
        return [pscustomobject]@{ Caminho = $Caminho; Nome = $Nome; Existia = $false; Valor = $null; Tipo = $null }
    }
    [pscustomobject]@{
        Caminho = $Caminho; Nome = $Nome; Existia = $true
        Valor = $chave.GetValue($Nome, $null, 'DoNotExpandEnvironmentNames'); Tipo = $chave.GetValueKind($Nome).ToString()
    }
}

function Set-LisoRegValor {
    param([string]$Caminho, [string]$Nome, $Valor, [string]$Tipo)
    if (-not (Test-Path -LiteralPath $Caminho)) { New-Item -Path $Caminho -Force | Out-Null }
    if ($Tipo -eq 'Binary') { $Valor = [byte[]]@($Valor) }
    New-ItemProperty -LiteralPath $Caminho -Name $Nome -Value $Valor -PropertyType $Tipo -Force -ErrorAction Stop | Out-Null
}

function Test-LisoRegIgual {
    param($Atual, $Desejado)
    if (-not $Atual.Existia) { return $false }
    return ((@($Atual.Valor) -join ',') -eq (@($Desejado.Valor) -join ','))
}

$LisoRegDetectar = { param($A) foreach ($v in $A.Registro) { Get-LisoRegValor $v.Caminho $v.Nome } }
$LisoRegAplicar = { param($A) foreach ($v in $A.Registro) { Set-LisoRegValor $v.Caminho $v.Nome $v.Valor $v.Tipo } }
$LisoRegVerificar = {
    param($A)
    foreach ($v in $A.Registro) { if (-not (Test-LisoRegIgual (Get-LisoRegValor $v.Caminho $v.Nome) $v)) { return $false } }
    return $true
}
$LisoRegReverter = {
    param($A, $E)
    foreach ($v in @($E)) {
        if (-not $v) { continue }
        if ($v.Existia) { Set-LisoRegValor $v.Caminho $v.Nome $v.Valor $v.Tipo }
        else { Remove-ItemProperty -LiteralPath $v.Caminho -Name $v.Nome -ErrorAction SilentlyContinue }
    }
}

function LisoReg { param([string]$Caminho, [string]$Nome, $Valor, [string]$Tipo = 'DWord')
    [pscustomobject]@{ Caminho = $Caminho; Nome = $Nome; Valor = $Valor; Tipo = $Tipo }
}

# --- Plano de energia -----------------------------------------------------
# powercfg sai no idioma do Windows; por isso lemos só os GUIDs e os números 0x.

$LisoGuidAlto = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
$LisoGuidAltoCopia = '4c15f950-1150-4f95-a150-11505f9550a1'
$LisoGuidPlano = '4c15f950-1150-4f95-a150-11505f9550f9'
$LisoGuidEquilibrado = '381b4222-f694-41f0-9685-ff5bb260df2e'
$LisoRegexGuid = '[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}'

function Get-LisoPlanoAtivo {
    $saida = (powercfg /getactivescheme) | Out-String
    if ($saida -match $LisoRegexGuid) { return $Matches[0].ToLower() }
}

function Test-LisoPlanoExiste { param([string]$Guid) return ((powercfg /list | Out-String) -match [regex]::Escape($Guid)) }

function Get-LisoEnergiaValor {
    param([string]$Plano, [string]$Sub, [string]$Config, [switch]$Bateria)
    # /qh mostra também as configurações ocultas; /query é o plano B.
    foreach ($modo in @('/qh', '/query')) {
        $saida = (powercfg $modo $Plano $Sub $Config 2>$null) | Out-String
        $hex = [regex]::Matches($saida, '0x[0-9a-fA-F]+')
        if ($LASTEXITCODE -eq 0 -and $hex.Count -ge 2) { break }
    }
    if ($hex.Count -lt 2) { return $null }
    # Os dois últimos números são o valor na tomada e o valor na bateria.
    return [Convert]::ToInt64($hex[$hex.Count - $(if ($Bateria) { 1 } else { 2 })].Value, 16)
}

# O foco é desempenho: o mesmo valor vale na tomada e na bateria (o site avisa que o notebook gasta mais bateria).
function Set-LisoEnergiaValor {
    param([string]$Plano, [string]$Sub, [string]$Config, [int64]$Valor, $ValorBateria = $null)
    if ($null -eq $ValorBateria) { $ValorBateria = $Valor }
    powercfg /setacvalueindex $Plano $Sub $Config $Valor 2>$null | Out-Null
    powercfg /setdcvalueindex $Plano $Sub $Config ([int64]$ValorBateria) 2>$null | Out-Null
}

function En { param([string]$Sub, [string]$Config, [int64]$AC) [pscustomobject]@{ Sub = $Sub; Config = $Config; AC = $AC } }

$LisoEnergiaAplicavel = {
    param($A)
    $plano = Get-LisoPlanoAtivo
    foreach ($c in $A.Energia) { if ($null -ne (Get-LisoEnergiaValor $plano $c.Sub $c.Config)) { return $true } }
    return 'Este PC não tem essa configuração de energia.'
}
$LisoEnergiaDetectar = {
    param($A)
    $plano = Get-LisoPlanoAtivo
    foreach ($c in $A.Energia) {
        [pscustomobject]@{ Plano = $plano; Sub = $c.Sub; Config = $c.Config
            AC = (Get-LisoEnergiaValor $plano $c.Sub $c.Config); DC = (Get-LisoEnergiaValor $plano $c.Sub $c.Config -Bateria) }
    }
}
$LisoEnergiaAplicar = {
    param($A)
    $plano = Get-LisoPlanoAtivo
    foreach ($c in $A.Energia) { Set-LisoEnergiaValor $plano $c.Sub $c.Config $c.AC }
    powercfg /setactive $plano | Out-Null
}
$LisoEnergiaVerificar = {
    param($A)
    $plano = Get-LisoPlanoAtivo
    foreach ($c in $A.Energia) {
        foreach ($atual in @((Get-LisoEnergiaValor $plano $c.Sub $c.Config), (Get-LisoEnergiaValor $plano $c.Sub $c.Config -Bateria))) {
            if ($null -ne $atual -and $atual -ne $c.AC) { return $false }
        }
    }
    return $true
}
$LisoEnergiaReverter = {
    param($A, $E)
    foreach ($v in @($E)) { if ($v -and $null -ne $v.AC) { Set-LisoEnergiaValor $v.Plano $v.Sub $v.Config $v.AC $v.DC } }
    powercfg /setactive (Get-LisoPlanoAtivo) | Out-Null
}

# Plano de energia do Liso: parte do Alto desempenho e usa os mesmos valores na tomada e na bateria.
# Quem escolhe o Liso quer desempenho; em notebook isso gasta mais bateria e esquenta mais.
$LisoPlanoConfig = @(
    (En SUB_PROCESSOR PERFEPP 0), (En SUB_PROCESSOR PERFEPP1 0),             # prioridade total a desempenho
    (En SUB_PROCESSOR PERFBOOSTMODE 2), (En SUB_PROCESSOR PERFBOOSTPOL 100),  # turbo agressivo
    (En SUB_PROCESSOR PROCTHROTTLEMIN 100), (En SUB_PROCESSOR PROCTHROTTLEMIN1 100),
    (En SUB_PROCESSOR PROCTHROTTLEMAX 100), (En SUB_PROCESSOR PROCTHROTTLEMAX1 100),
    (En SUB_PROCESSOR CPMINCORES 100), (En SUB_PROCESSOR CPMINCORES1 100),    # sem estacionar núcleos
    (En SUB_PROCESSOR PERFINCPOL 2), (En SUB_PROCESSOR PERFDECPOL 1),         # sobe rápido, desce devagar
    (En SUB_PROCESSOR PERFINCTHRESHOLD 10), (En SUB_PROCESSOR PERFDECTHRESHOLD 8),
    (En SUB_PROCESSOR PERFINCTIME 1), (En SUB_PROCESSOR PERFDECTIME 1), (En SUB_PROCESSOR PERFCHECK 15),
    (En SUB_PROCESSOR LATENCYHINTPERF 99), (En SUB_PROCESSOR LATENCYHINTUNPARK 100),
    (En SUB_PROCESSOR IDLEDEMOTE 80), (En SUB_PROCESSOR IDLEPROMOTE 100), (En SUB_PROCESSOR IDLESCALING 0),
    (En SUB_PROCESSOR SYSCOOLPOL 1),                                          # ventoinha antes de reduzir clock
    (En SUB_NONE DEVICEIDLE 0),
    (En SUB_SLEEP STANDBYIDLE 0), (En SUB_SLEEP HIBERNATEIDLE 0), (En SUB_DISK DISKIDLE 0),
    (En SUB_PCIEXPRESS ASPM 0),                                               # PCI Express sem economia
    (En '2a737441-1930-4402-8d77-b2bebba308a3' '48e6b7a6-50f5-4782-a5d4-53bb8f07e226' 0),  # USB: suspensão seletiva
    (En '2a737441-1930-4402-8d77-b2bebba308a3' 'd4e98f31-5ffe-4ce1-be31-1b38b384c009' 0),  # USB 3: link power
    (En '19cbb8fa-5279-450e-9fac-8a3d5fedd0c1' '12bbebe6-58d6-4636-95bb-3217ef867c1a' 0)   # Wi-Fi em desempenho máximo
)

# --- Básico ---------------------------------------------------------------

Register-LisoAjuste -Id 'jogo' -Nome 'Ligar o Modo de Jogo do Windows' -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1),
    (LisoReg 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode' 1)
)
Register-LisoAjuste -Id 'captura' -Nome 'Parar a gravação automática de jogos' -Registro @(
    (LisoReg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'HistoricalCaptureEnabled' 0)
)
Register-LisoAjuste -Id 'gamebar' -Nome 'Desligar a barra do Xbox (Win + G)' -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\GameBar' 'UseNexusForGameBarEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\GameBar' 'ShowStartupPanel' 0)
)
Register-LisoAjuste -Id 'horario' -Nome 'PC não reinicia sozinho para atualizar (10h-4h)' -Registro @(
    (LisoReg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'SmartActiveHoursState' 0),
    (LisoReg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'ActiveHoursStart' 10),
    (LisoReg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'ActiveHoursEnd' 4)
)
Register-LisoAjuste -Id 'ponteiro' -Nome 'Tirar a aceleração do mouse' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Control Panel\Mouse' 'MouseSpeed' '0' 'String'),
    (LisoReg 'HKCU:\Control Panel\Mouse' 'MouseThreshold1' '0' 'String'),
    (LisoReg 'HKCU:\Control Panel\Mouse' 'MouseThreshold2' '0' 'String')
)
Register-LisoAjuste -Id 'visuais' -Nome 'Tirar transparência e animações' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0),
    (LisoReg 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0' 'String'),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 0)
)

# Atalho do Shift 5 vezes (teclas de aderência) e parentes: abrem uma janela por cima do jogo.
Register-LisoAjuste -Id 'teclas-aderentes' -Nome 'Shift não abre janela no meio do jogo' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags' '506' 'String'),
    (LisoReg 'HKCU:\Control Panel\Accessibility\ToggleKeys' 'Flags' '58' 'String'),
    (LisoReg 'HKCU:\Control Panel\Accessibility\Keyboard Response' 'Flags' '122' 'String')
)
Register-LisoAjuste -Id 'dicas' -Nome 'Desligar dicas e propagandas do Windows' -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338388Enabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338389Enabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-353694Enabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-353696Enabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SystemPaneSuggestionsEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SilentInstalledAppsEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SoftLandingEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement' 'ScoobeSystemSettingEnabled' 0)
)

# Otimizações para jogos em janela (Windows 11): a opção vive dentro de um texto "chave=valor;".
$LisoDxCaminho = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
function Get-LisoDxTexto { $v = Get-LisoRegValor $LisoDxCaminho 'DirectXUserGlobalSettings'; if ($v.Existia) { [string]$v.Valor } else { '' } }
Register-LisoAjuste -Id 'janela' -Nome 'Menos atraso em jogos no modo janela' `
    -Aplicavel { if ((Get-LisoBuild) -ge 22000) { $true } else { 'Só existe no Windows 11.' } } `
    -Detectar { Get-LisoRegValor $LisoDxCaminho 'DirectXUserGlobalSettings' } `
    -Aplicar {
        $partes = @((Get-LisoDxTexto) -split ';' | Where-Object { $_ -and $_ -notmatch '^SwapEffectUpgradeEnable=' })
        Set-LisoRegValor $LisoDxCaminho 'DirectXUserGlobalSettings' ((@($partes) + 'SwapEffectUpgradeEnable=1' -join ';') + ';') 'String'
    } `
    -Verificar { (Get-LisoDxTexto) -match '(^|;)SwapEffectUpgradeEnable=1(;|$)' } `
    -Reverter $LisoRegReverter

# --- Intermediário --------------------------------------------------------

Register-LisoAjuste -Id 'modo-energia' -Nome 'Modo de energia do Windows no máximo' `
    -Detectar { [pscustomobject]@{ Plano = (Get-LisoPlanoAtivo); CopiaExistia = (Test-LisoPlanoExiste $LisoGuidAltoCopia) } } `
    -Aplicar {
        powercfg /setactive $LisoGuidAlto 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            # Alguns notebooks escondem o Alto desempenho: criamos uma cópia com GUID fixo.
            if (-not (Test-LisoPlanoExiste $LisoGuidAltoCopia)) { powercfg /duplicatescheme $LisoGuidAlto $LisoGuidAltoCopia 2>$null | Out-Null }
            powercfg /setactive $LisoGuidAltoCopia 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) { throw 'O Windows não permitiu ativar o plano Alto desempenho neste PC.' }
        }
    } `
    -Verificar { @($LisoGuidAlto, $LisoGuidAltoCopia, $LisoGuidPlano) -contains (Get-LisoPlanoAtivo) } `
    -Reverter {
        param($A, $E)
        powercfg /setactive $E.Plano | Out-Null
        if (-not $E.CopiaExistia -and $E.Plano -ne $LisoGuidAltoCopia) { powercfg /delete $LisoGuidAltoCopia 2>$null | Out-Null }
    }

# --- Avançado: plano do Liso (aplicado antes dos ajustes finos de energia) ---

Register-LisoAjuste -Id 'energia' -Nome 'Instalar o plano de energia do Liso' `
    -Detectar { [pscustomobject]@{ Plano = (Get-LisoPlanoAtivo); PlanoExistia = (Test-LisoPlanoExiste $LisoGuidPlano) } } `
    -Aplicar {
        if (-not (Test-LisoPlanoExiste $LisoGuidPlano)) {
            powercfg /duplicatescheme $LisoGuidAlto $LisoGuidPlano 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) { powercfg /duplicatescheme $LisoGuidEquilibrado $LisoGuidPlano 2>$null | Out-Null }
            if ($LASTEXITCODE -ne 0) { throw 'O Windows não permitiu criar o plano de energia.' }
        }
        powercfg /changename $LisoGuidPlano 'Liso FPS' 'Plano de energia do Liso FPS para jogos.' | Out-Null
        foreach ($c in $LisoPlanoConfig) { Set-LisoEnergiaValor $LisoGuidPlano $c.Sub $c.Config $c.AC }
        powercfg /setactive $LisoGuidPlano | Out-Null
    } `
    -Verificar { (Get-LisoPlanoAtivo) -eq $LisoGuidPlano } `
    -Reverter {
        param($A, $E)
        if ($E.Plano -and $E.Plano -ne $LisoGuidPlano) { powercfg /setactive $E.Plano | Out-Null }
        if (-not $E.PlanoExistia) { powercfg /delete $LisoGuidPlano 2>$null | Out-Null }
    }

# --- Intermediário (continua) ---------------------------------------------

Register-LisoAjuste -Id 'preferencia-cpu' -Nome 'Processador acelera mais rápido' -Energia @(
    (En SUB_PROCESSOR PERFEPP 0), (En SUB_PROCESSOR PERFEPP1 0)
)
Register-LisoAjuste -Id 'visual-desempenho' -Nome 'Todos os efeitos visuais no mínimo' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 2),
    (LisoReg 'HKCU:\Control Panel\Desktop' 'UserPreferencesMask' ([byte[]](0x90, 0x12, 0x03, 0x80, 0x10, 0x00, 0x00, 0x00)) 'Binary')
)
Register-LisoAjuste -Id 'hibernacao' -Nome 'Desligar a hibernação (libera espaço)' `
    -Detectar { Get-LisoRegValor 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled' } `
    -Aplicar { powercfg /hibernate off | Out-Null } `
    -Verificar { (Get-LisoRegValor 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled').Valor -eq 0 } `
    -Reverter { param($A, $E) if ($E.Existia -and $E.Valor -eq 1) { powercfg /hibernate on | Out-Null } }
Register-LisoAjuste -Id 'gpu-hardware' -Nome 'Placa de vídeo organiza o próprio trabalho' -Reinicio $true -Registro @(
    (LisoReg 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2)
)
Register-LisoAjuste -Id 'inicializacao' -Nome 'Programas abrem sem espera ao ligar o PC' -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'StartupDelayInMSec' 0)
)
Register-LisoAjuste -Id 'entrega' -Nome 'Parar de enviar atualizações a outros PCs' -Registro @(
    (LisoReg 'Registry::HKEY_USERS\S-1-5-20\Software\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Settings' 'DownloadMode' 0)
)
Register-LisoAjuste -Id 'apps-fundo' -Nome 'Bloquear apps rodando escondidos' -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' 1),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BackgroundAppGlobalToggle' 0)
)
# Widgets e notícias: chave normal da barra de tarefas (as de política fariam o Windows dizer
# "gerenciado pela sua organização"). No Windows 11 a chave é protegida em algumas versões.
$LisoBarraAvancado = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$LisoBarraFeeds = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds'
Register-LisoAjuste -Id 'widgets' -Nome 'Tirar widgets e notícias da barra de tarefas' `
    -Detectar { (Get-LisoRegValor $LisoBarraAvancado 'TaskbarDa'), (Get-LisoRegValor $LisoBarraFeeds 'ShellFeedsTaskbarViewMode') } `
    -Aplicar {
        if ((Get-LisoBuild) -lt 22000) { Set-LisoRegValor $LisoBarraFeeds 'ShellFeedsTaskbarViewMode' 2 'DWord'; return }
        # Nas versões novas do Windows 11 a chave é protegida e a gravação falha (ou não pega).
        try { Set-LisoRegValor $LisoBarraAvancado 'TaskbarDa' 0 'DWord' } catch { }
        if ((Get-LisoRegValor $LisoBarraAvancado 'TaskbarDa').Valor -ne 0) {
            $script:LisoManual = 'o Windows não deixa mudar. Desligue em Configurações > Personalização > Barra de tarefas > Widgets'
        }
    } `
    -Verificar {
        if ((Get-LisoBuild) -lt 22000) { return ((Get-LisoRegValor $LisoBarraFeeds 'ShellFeedsTaskbarViewMode').Valor -eq 2) }
        return ((Get-LisoRegValor $LisoBarraAvancado 'TaskbarDa').Valor -eq 0)
    } `
    -Reverter $LisoRegReverter
Register-LisoAjuste -Id 'pesquisa-web' -Nome 'Menu Iniciar sem resultados da internet' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'CortanaConsent' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings' 'IsDynamicSearchBoxEnabled' 0)
)

# Edge escondido: desliga a entrada dele na inicialização (mesmo jeito do Gerenciador de Tarefas) e a opção
# "continuar rodando em segundo plano" no arquivo de configurações do próprio Edge, sem chave de política.
$LisoEdgeEstado = Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data\Local State'
$LisoEdgeRegex = '"background_mode":\{"enabled":(true|false)\}'
function Get-LisoEdgeInicio { Get-LisoProgramasInicio | Where-Object { $_.Nome -like 'MicrosoftEdgeAutoLaunch*' } }
function Get-LisoEdgeFundo {
    if (-not (Test-Path -LiteralPath $LisoEdgeEstado)) { return 'sem-edge' }
    $t = [IO.File]::ReadAllText($LisoEdgeEstado)
    if ($t -match $LisoEdgeRegex) { return $Matches[1] }
    return $null
}
function Set-LisoEdgeFundo {
    param([string]$Valor)
    if (-not (Test-Path -LiteralPath $LisoEdgeEstado)) { return }
    $t = [IO.File]::ReadAllText($LisoEdgeEstado)
    $novo = '"background_mode":{"enabled":' + $Valor + '}'
    if ($t -match $LisoEdgeRegex) { $t = $t -replace $LisoEdgeRegex, $novo }
    elseif ($t.TrimStart().StartsWith('{') -and $t.Trim().Length -gt 2) { $t = '{' + $novo + ',' + $t.TrimStart().Substring(1) }
    else { return }
    [IO.File]::WriteAllText($LisoEdgeEstado, $t, (New-Object System.Text.UTF8Encoding $false))
}
Register-LisoAjuste -Id 'edge-fundo' -Nome 'Edge não fica aberto escondido' `
    -Detectar { [pscustomobject]@{ Registro = @(foreach ($p in Get-LisoEdgeInicio) { Get-LisoRegValor $p.Aprovacao $p.ValorAprovacao }); Fundo = (Get-LisoEdgeFundo) } } `
    -Aplicar {
        # Edge sem janela aberta (só rodando escondido): fecha para poder gravar a configuração dele.
        $edge = @(Get-Process -Name msedge -ErrorAction SilentlyContinue)
        if ($edge | Where-Object { $_.MainWindowHandle -ne 0 }) {
            $script:LisoManual = 'feche o Edge e aplique de novo'
            return
        }
        if ($edge) {
            $edge | Stop-Process -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 800
        }
        foreach ($p in Get-LisoEdgeInicio) {
            Set-LisoRegValor $p.Aprovacao $p.ValorAprovacao ([byte[]]((3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::Now.ToFileTime()))) 'Binary'
        }
        Set-LisoEdgeFundo 'false'
    } `
    -Verificar {
        foreach ($p in Get-LisoEdgeInicio) { if (-not (Test-LisoInicioDesligado $p)) { return $false } }
        return ((Get-LisoEdgeFundo) -in @('false', 'sem-edge'))
    } `
    -Reverter {
        param($A, $E)
        & $LisoRegReverter $A $E.Registro
        if ($E.Fundo -ne 'false' -and $E.Fundo -ne 'sem-edge' -and -not (Get-Process -Name msedge -ErrorAction SilentlyContinue)) { Set-LisoEdgeFundo 'true' }
    }

# Dados de uso: o mesmo lugar que a tela de Privacidade do Windows usa (não é chave de política).
Register-LisoAjuste -Id 'telemetria' -Nome 'Enviar menos dados de uso para a Microsoft' -Registro @(
    (LisoReg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection' 'AllowTelemetry' 1),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 0),
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0)
)
# Auto HDR é preferência de imagem, não otimização: fica para a pessoa escolher no site depois.
Register-LisoAjuste -Id 'hdr' -Nome 'HDR automático nos jogos'

# --- Avançado -------------------------------------------------------------

Register-LisoAjuste -Id 'turbo' -Nome 'Turbo do processador sempre no máximo' -Energia @(
    (En SUB_PROCESSOR PERFBOOSTMODE 2), (En SUB_PROCESSOR PERFBOOSTPOL 100)
)
Register-LisoAjuste -Id 'usb' -Nome 'Portas USB sem modo de economia' -Energia @(
    (En '2a737441-1930-4402-8d77-b2bebba308a3' '48e6b7a6-50f5-4782-a5d4-53bb8f07e226' 0),
    (En '2a737441-1930-4402-8d77-b2bebba308a3' 'd4e98f31-5ffe-4ce1-be31-1b38b384c009' 0)
)
Register-LisoAjuste -Id 'nvme' -Nome 'SSD sem modo de economia' -Energia @(
    (En SUB_DISK 'd639518a-e56d-4345-8af2-b9f32fb26109' 0),
    (En SUB_DISK 'd3d55efd-c1ff-424e-9dc3-441be7833010' 0)
)
Register-LisoAjuste -Id 'ociosidade' -Nome 'Processador sem modo de descanso (+temperatura)' -Energia @(
    (En SUB_PROCESSOR IDLEDISABLE 1)
)
Register-LisoAjuste -Id 'limitacao' -Nome 'Windows não corta a energia do jogo' -Registro @(
    (LisoReg 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff' 1)
)
# Agendador multimídia do Windows: dá mais prioridade às tarefas marcadas como jogo.
$LisoMmcss = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
Register-LisoAjuste -Id 'prioridade-jogos' -Nome 'Jogos com prioridade no processador e na placa' -Reinicio $true -Registro @(
    (LisoReg $LisoMmcss 'SystemResponsiveness' 10),
    (LisoReg "$LisoMmcss\Tasks\Games" 'GPU Priority' 8),
    (LisoReg "$LisoMmcss\Tasks\Games" 'Priority' 6),
    (LisoReg "$LisoMmcss\Tasks\Games" 'Scheduling Category' 'High' 'String'),
    (LisoReg "$LisoMmcss\Tasks\Games" 'SFIO Priority' 'High' 'String')
)
# Se o Windows negar a leitura, falha em vez de parecer que o ajuste já está aplicado.
function Get-LisoMMAgent {
    $agente = Get-MMAgent -ErrorAction Stop
    if ($null -eq $agente -or $null -eq $agente.MemoryCompression) { throw 'Não foi possível ler a compressão de memória.' }
    $agente
}
Register-LisoAjuste -Id 'compressao' -Nome 'Desligar a compressão de memória (16 GB+)' -Reinicio $true `
    -Aplicavel { $gb = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB; if ($gb -ge 15.5) { $true } else { 'Só vale com 16 GB de RAM ou mais.' } } `
    -Detectar { [pscustomobject]@{ Ativa = [bool](Get-LisoMMAgent).MemoryCompression } } `
    -Aplicar { Disable-MMAgent -MemoryCompression -ErrorAction Stop } `
    -Verificar { -not (Get-LisoMMAgent).MemoryCompression } `
    -Reverter { param($A, $E) if ($E.Ativa) { Enable-MMAgent -MemoryCompression } }
Register-LisoAjuste -Id 'timer' -Nome 'Relógio do Windows mais preciso nos jogos' -Reinicio $true `
    -Aplicavel { if ((Get-LisoBuild) -ge 22000) { $true } else { 'Só faz diferença no Windows 11.' } } `
    -Registro @((LisoReg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel' 'GlobalTimerResolutionRequests' 1))
Register-LisoAjuste -Id 'vbs' -Nome 'Desligar a proteção VBS (+FPS, -segurança)' -Reinicio $true -Registro @(
    (LisoReg 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled' 0),
    (LisoReg 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' 'EnableVirtualizationBasedSecurity' 0)
)
# Copilot e recursos de IA: botão da barra, Copilot, Recall (análise de tela) e Click to Do. Usa as chaves de política do Windows.
Register-LisoAjuste -Id 'copilot-ia' -Nome 'Tirar o Copilot e os recursos de IA do Windows' -Reinicio $true -Registro @(
    (LisoReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 0),
    (LisoReg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1),
    (LisoReg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1),
    (LisoReg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableClickToDo' 1)
)
# MPO (sobreposição de vídeo): em alguns PCs com G-Sync/FreeSync ou 2 monitores causa piscadas e travadas.
Register-LisoAjuste -Id 'mpo' -Nome 'Imagem da tela sem camadas extras (menos travadas)' -Reinicio $true -Registro @(
    (LisoReg 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' 5)
)
# Configurações do driver da NVIDIA e do hardware da placa ficam fora do script por enquanto
# (precisam de ferramenta do fabricante). Seguem registrados para o site e o script falarem a mesma língua.
Register-LisoAjuste -Id 'nv-global' -Nome 'Configurações NVIDIA para todos os jogos'
Register-LisoAjuste -Id 'nv-latencia' -Nome 'Baixa latência da NVIDIA'
Register-LisoAjuste -Id 'nv-cache' -Nome 'Cache de shaders maior'
Register-LisoAjuste -Id 'dlss' -Nome 'Versão mais nova do DLSS'
Register-LisoAjuste -Id 'nv-jogo' -Nome 'Configurações NVIDIA para um jogo'
Register-LisoAjuste -Id 'gpu-auto' -Nome 'Ajuste automático da placa de vídeo'
Register-LisoAjuste -Id 'gpu-perfis' -Nome 'Overclock e undervolt da placa'
Register-LisoAjuste -Id 'ventoinhas' -Nome 'Ventoinhas da placa de vídeo'

# --- Limpeza e programas de inicialização (mexem em arquivos e pedem escolha; ficam por último) ---

function Format-LisoTamanho {
    param([double]$Bytes)
    if ($Bytes -ge 1GB) { return ('{0:N1} GB' -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ('{0:N0} MB' -f ($Bytes / 1MB)) }
    return ('{0:N0} KB' -f ($Bytes / 1KB))
}

# Pastas que a limpeza esvazia. Só arquivos com mais de 1 hora, para não mexer no que um instalador acabou de criar.
# Nunca entram: Downloads, Documentos, Área de Trabalho e o cache de shaders (apagar causa travadas).
function Get-LisoPastasLimpeza {
    $pastas = @(
        $env:TEMP,
        (Join-Path $env:WINDIR 'Temp'),
        (Join-Path $env:WINDIR 'SoftwareDistribution\Download'),
        (Join-Path $env:WINDIR 'Minidump'),
        (Join-Path $env:LOCALAPPDATA 'CrashDumps'),
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\WER'),
        (Join-Path $env:ProgramData 'Microsoft\Windows\WER\ReportQueue'),
        (Join-Path $env:ProgramData 'Microsoft\Windows\WER\ReportArchive')
    )
    foreach ($p in $pastas) {
        # Trava de segurança: só pastas reais, com caminho longo (nunca a raiz de um disco).
        if ($p -and $p.Length -gt 12 -and (Test-Path -LiteralPath $p -PathType Container)) { $p }
    }
}

function Get-LisoArquivosLimpeza {
    $limite = (Get-Date).AddHours(-1)
    foreach ($pasta in Get-LisoPastasLimpeza) {
        Get-ChildItem -LiteralPath $pasta -Recurse -Force -File -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $limite }
    }
}

function Get-LisoTamanhoLixeira {
    try {
        $soma = 0
        foreach ($item in (New-Object -ComObject Shell.Application).NameSpace(10).Items()) { $soma += [double]$item.Size }
        return $soma
    } catch { return 0 }
}

function Get-LisoBytesLimpeza {
    $soma = (Get-LisoArquivosLimpeza | Measure-Object -Property Length -Sum).Sum
    return ([double]$soma + (Get-LisoTamanhoLixeira))
}

$LisoLimpezaFeita = $false

Register-LisoAjuste -Id 'limpeza' -Nome 'Limpar arquivos inúteis (libera espaço)' -SemDesfazer $true `
    -Aplicavel { if ((Get-LisoBytesLimpeza) -gt 50MB) { $true } else { 'Não há arquivos inúteis para limpar.' } } `
    -Detectar { $null } `
    -Aplicar {
        $antes = Get-LisoBytesLimpeza
        # O Windows Update guarda downloads antigos; para limpar essa pasta, pausamos os serviços e depois religamos.
        $servicos = @('wuauserv', 'bits' | ForEach-Object { Get-Service -Name $_ -ErrorAction SilentlyContinue } | Where-Object { $_.Status -eq 'Running' })
        try {
            foreach ($s in $servicos) { Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue -WarningAction SilentlyContinue }
            Get-LisoArquivosLimpeza | Remove-Item -Force -ErrorAction SilentlyContinue
            foreach ($pasta in Get-LisoPastasLimpeza) {
                # Remove as pastas que ficaram vazias, das mais fundas para as mais rasas (a pasta principal fica).
                Get-ChildItem -LiteralPath $pasta -Recurse -Force -Directory -ErrorAction SilentlyContinue |
                    Sort-Object { $_.FullName.Length } -Descending |
                    Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue) } |
                    Remove-Item -Force -ErrorAction SilentlyContinue
            }
            Clear-RecycleBin -Force -ErrorAction SilentlyContinue
        } finally {
            foreach ($s in $servicos) { Start-Service -Name $s.Name -ErrorAction SilentlyContinue -WarningAction SilentlyContinue }
        }
        $liberado = [math]::Max(0, $antes - (Get-LisoBytesLimpeza))
        $script:LisoLimpezaFeita = $true
        Write-LisoStatus 'LIBEROU' (Format-LisoTamanho $liberado) $Cor.Info
    } `
    -Verificar { $script:LisoLimpezaFeita } `
    -Reverter { }

# --- Programas que abrem com o Windows ---

$LisoInicioEscolha = $null
$LisoInicioBase = 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved'

function Test-LisoInicioDesligado {
    param($Programa)
    $v = Get-LisoRegValor $Programa.Aprovacao $Programa.ValorAprovacao
    return ($v.Existia -and $v.Valor -is [array] -and $v.Valor.Count -gt 0 -and (([int]$v.Valor[0] -band 1) -eq 1))
}

function Get-LisoProgramasInicio {
    $lista = New-Object System.Collections.ArrayList
    $runs = @(
        @{ Chave = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'; Aprovacao = "HKCU:\$LisoInicioBase\Run" },
        @{ Chave = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'; Aprovacao = "HKLM:\$LisoInicioBase\Run" },
        @{ Chave = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'; Aprovacao = "HKLM:\$LisoInicioBase\Run32" }
    )
    foreach ($r in $runs) {
        $chave = Get-Item -LiteralPath $r.Chave -ErrorAction SilentlyContinue
        if (-not $chave) { continue }
        foreach ($nome in $chave.GetValueNames()) {
            if (-not $nome) { continue }
            [void]$lista.Add([pscustomobject]@{ Nome = $nome; Comando = [string]$chave.GetValue($nome); Aprovacao = $r.Aprovacao; ValorAprovacao = $nome })
        }
    }
    $pastas = @(
        @{ Caminho = [Environment]::GetFolderPath('Startup'); Aprovacao = "HKCU:\$LisoInicioBase\StartupFolder" },
        @{ Caminho = [Environment]::GetFolderPath('CommonStartup'); Aprovacao = "HKLM:\$LisoInicioBase\StartupFolder" }
    )
    foreach ($p in $pastas) {
        if (-not $p.Caminho -or -not (Test-Path -LiteralPath $p.Caminho)) { continue }
        foreach ($f in Get-ChildItem -LiteralPath $p.Caminho -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' }) {
            [void]$lista.Add([pscustomobject]@{ Nome = $f.BaseName; Comando = $f.FullName; Aprovacao = $p.Aprovacao; ValorAprovacao = $f.Name })
        }
    }
    # Segurança do Windows e do antivírus ficam de fora: desligar isso deixaria o PC sem proteção.
    $lista | Where-Object { $_.Nome -notmatch 'SecurityHealth|Defender|Antivirus|Antivírus' -and $_.Comando -notmatch 'Windows Defender|SecurityHealth' }
}

Register-LisoAjuste -Id 'inicio-programas' -Nome 'Escolher programas que abrem com o Windows' `
    -Aplicavel { if (@(Get-LisoProgramasInicio | Where-Object { -not (Test-LisoInicioDesligado $_) }).Count) { $true } else { 'Nenhum programa para desligar.' } } `
    -Detectar { foreach ($p in Get-LisoProgramasInicio) { Get-LisoRegValor $p.Aprovacao $p.ValorAprovacao } } `
    -Aplicar {
        $ativos = @(Get-LisoProgramasInicio | Where-Object { -not (Test-LisoInicioDesligado $_) })
        Write-Host ''
        Write-LisoLinha
        Write-Host '   PROGRAMAS QUE ABREM JUNTO COM O WINDOWS' -ForegroundColor $Cor.Marca
        Write-LisoLinha
        Write-Host ''
        for ($i = 0; $i -lt $ativos.Count; $i++) {
            Write-Host ('   {0,2}. ' -f ($i + 1)) -ForegroundColor $Cor.Suave -NoNewline
            Write-Host $ativos[$i].Nome -ForegroundColor $Cor.Texto
        }
        Write-Host ''
        Write-Host '   Digite os números dos que você NÃO quer abrindo sozinhos (ex.: 1,3,5).' -ForegroundColor $Cor.Aviso
        Write-Host '   ' -NoNewline
        Write-Host 'T' -ForegroundColor $Cor.Marca -NoNewline; Write-Host ' desliga todos   ' -ForegroundColor $Cor.Texto -NoNewline
        Write-Host 'Enter' -ForegroundColor $Cor.Marca -NoNewline; Write-Host ' deixa como está   ' -ForegroundColor $Cor.Texto -NoNewline
        Write-Host 'Dá para ligar de novo em Desfazer.' -ForegroundColor $Cor.Texto
        $resposta = (Read-Host '   Sua escolha').Trim()
        Write-Host ''
        Write-LisoLinha
        Write-Host ''
        $escolhidos = @()
        if ($resposta -match '^[tT]') { $escolhidos = $ativos }
        elseif ($resposta) {
            foreach ($n in ($resposta -split '[,; ]+')) {
                if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $ativos.Count) { $escolhidos += $ativos[[int]$n - 1] }
            }
        }
        foreach ($p in $escolhidos) {
            # Mesmo formato que o Gerenciador de Tarefas usa: 03 no primeiro byte = desativado, mais a hora.
            $bytes = [byte[]]((3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::Now.ToFileTime()))
            Set-LisoRegValor $p.Aprovacao $p.ValorAprovacao $bytes 'Binary'
        }
        $script:LisoInicioEscolha = @($escolhidos)
        if ($escolhidos.Count) { Write-LisoStatus 'ESCOLHA' ("{0} programa(s) desligado(s) na inicialização" -f $escolhidos.Count) $Cor.Info }
        else { $script:LisoSemMudanca = $true }
    } `
    -Verificar {
        if ($null -eq $script:LisoInicioEscolha) { return $false }
        foreach ($p in $script:LisoInicioEscolha) { if (-not (Test-LisoInicioDesligado $p)) { return $false } }
        return $true
    } `
    -Reverter $LisoRegReverter

# Silenciar notificações só durante o jogo ainda não tem como ser feito por script: o Windows guarda essa regra
# num bloco binário interno. Fica registrado para o site e o script falarem a mesma língua.
Register-LisoAjuste -Id 'nao-perturbe' -Nome 'Não perturbe durante o jogo'

# Aplica na ordem de registro, não na ordem do site (o plano de energia vem antes dos ajustes finos).
function Get-LisoSelecao {
    $nomes = @{}
    foreach ($item in $LisoItens) { $nomes[$item.Id] = $item.Nome }
    foreach ($id in $LisoOrdem) {
        # O nome do script é escrito como ação ("Desligar...", "Tirar..."), então ele vale mais que o do site.
        if ($nomes.ContainsKey($id)) { [pscustomobject]@{ Id = $id; Nome = $(if ($LisoAjustes[$id]) { $LisoAjustes[$id].Nome } else { $nomes[$id] }); Ajuste = $LisoAjustes[$id] } }
    }
}

# ---------------------------------------------------------------------------
# Checagens: coisas que pesam muito no FPS mas o script não deve mudar sozinho.
# Só detectam e explicam o que fazer.
# ---------------------------------------------------------------------------

$LisoTelaCodigo = @'
using System;
using System.Runtime.InteropServices;
public static class LisoTela {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplaySettings(string device, int mode, ref DEVMODE dm);
    // Devolve: taxa atual, maior taxa na mesma resolução, largura, altura (tela principal).
    public static int[] Taxas() {
        DEVMODE atual = new DEVMODE();
        atual.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        if (!EnumDisplaySettings(null, -1, ref atual)) return new int[] { 0, 0, 0, 0 };
        int maxima = atual.dmDisplayFrequency;
        for (int i = 0; ; i++) {
            DEVMODE modo = new DEVMODE();
            modo.dmSize = atual.dmSize;
            if (!EnumDisplaySettings(null, i, ref modo)) break;
            if (modo.dmPelsWidth == atual.dmPelsWidth && modo.dmPelsHeight == atual.dmPelsHeight && modo.dmDisplayFrequency > maxima)
                maxima = modo.dmDisplayFrequency;
        }
        return new int[] { atual.dmDisplayFrequency, maxima, atual.dmPelsWidth, atual.dmPelsHeight };
    }
}
'@

function Get-LisoChecagens {
    # Monitor: taxa de atualização em uso x maior taxa disponível na mesma resolução.
    try {
        if (-not ('LisoTela' -as [type])) { Add-Type -TypeDefinition $LisoTelaCodigo -ErrorAction Stop }
        $t = [LisoTela]::Taxas()
        if ($t[0] -gt 0) {
            $ok = $t[0] -ge $t[1] - 1
            [pscustomobject]@{
                Nome = 'Taxa do monitor'; Ok = $ok
                Detalhe = "$($t[0]) Hz em uso, até $($t[1]) Hz disponível ($($t[2])x$($t[3]))"
                Dica = $(if ($ok) { '' } else { "Configurações > Sistema > Tela > Tela avançada > escolha $($t[1]) Hz." })
            }
        }
    } catch { }

    # Driver de vídeo: data do driver de cada placa dedicada.
    foreach ($placa in @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'NVIDIA|AMD|Radeon|Intel\(R\) Arc' })) {
        if (-not $placa.DriverDate) { continue }
        $dias = [int]((Get-Date) - $placa.DriverDate).TotalDays
        $link = switch -Regex ($placa.Name) {
            'NVIDIA' { 'https://www.nvidia.com/pt-br/drivers/' }
            'AMD|Radeon' { 'https://www.amd.com/pt/support/download/drivers.html' }
            default { 'https://www.intel.com.br/content/www/br/pt/support/detect.html' }
        }
        [pscustomobject]@{
            Nome = 'Driver de vídeo'; Ok = ($dias -le 180)
            Detalhe = "$($placa.Name): driver de $($placa.DriverDate.ToString('dd/MM/yyyy'))"
            Dica = $(if ($dias -le 180) { '' } else { "Driver com mais de 6 meses. Atualize em $link" })
        }
    }

    # Memória RAM: velocidade em uso x velocidade do pente; DDR4 a 2666 ou menos e DDR5 a 4800 ou menos
    # quase sempre indicam XMP/EXPO desligado na BIOS.
    $pentes = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
    if ($pentes.Count) {
        $p = $pentes[0]
        $tipo = switch ($p.SMBIOSMemoryType) { 26 { 'DDR4' } 34 { 'DDR5' } default { 'DDR' } }
        $uso = [int]$p.ConfiguredClockSpeed; $nominal = [int]$p.Speed
        $suspeito = ($uso -and $nominal -and $uso -lt $nominal) -or ($tipo -eq 'DDR4' -and $uso -le 2666) -or ($tipo -eq 'DDR5' -and $uso -le 4800)
        [pscustomobject]@{
            Nome = 'Memória RAM'; Ok = -not $suspeito
            Detalhe = "$($pentes.Count) pente(s) $tipo a $uso MT/s"
            Dica = $(if ($suspeito) { 'A memória pode estar abaixo da velocidade de fábrica. Ative o XMP (Intel) ou EXPO (AMD) na BIOS.' } else { '' })
        }
    }
}

function Write-LisoChecagens {
    param([object[]]$Lista)
    foreach ($c in $Lista) {
        Write-Host '   ' -NoNewline
        if ($c.Ok) { Write-Host ' OK ' -ForegroundColor $Cor.Ok -NoNewline } else { Write-Host ' !! ' -ForegroundColor $Cor.Aviso -NoNewline }
        Write-Host (' {0,-16}' -f $c.Nome) -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $c.Detalhe -ForegroundColor $Cor.Suave
        if ($c.Dica) { Write-Host "        $($c.Dica)" -ForegroundColor $Cor.Aviso }
    }
}

# ---------------------------------------------------------------------------
# Informações do PC (usadas no menu e no diagnóstico)
# ---------------------------------------------------------------------------

function Get-LisoSistema {
    $so = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $gpus = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notmatch 'Basic Display|Remote|Virtual' }
    $versao = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue).DisplayVersion
    $ram = if ($so) { [math]::Round($so.TotalVisibleMemorySize / 1MB) } else { 0 }
    $plano = ''
    try { $plano = [string]((powercfg /getactivescheme) -replace '^.*\((.*)\).*$', '$1') } catch { }
    [pscustomobject]@{
        Windows   = if ($so) { "$($so.Caption -replace 'Microsoft ', '') $versao (build $($so.BuildNumber))" } else { 'Windows' }
        Build     = if ($so) { [int]$so.BuildNumber } else { 0 }
        Processador = if ($cpu) { ($cpu.Name -replace '\s+', ' ').Trim() } else { 'desconhecido' }
        Placas    = @($gpus | ForEach-Object { $_.Name })
        Memoria   = "$ram GB"
        Energia   = $plano
    }
}

function Get-LisoUltimaSessao {
    Get-ChildItem -LiteralPath $LisoBackups -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending | Select-Object -First 1
}

# ---------------------------------------------------------------------------
# Ponto de restauração
# ---------------------------------------------------------------------------

function New-LisoPontoRestauracao {
    param([string]$Descricao = 'Liso FPS - antes de otimizar')
    $chave = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $anterior = (Get-ItemProperty -LiteralPath $chave -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
        # O Windows só permite um ponto a cada 24 h; liberamos só durante esta criação.
        Set-ItemProperty -LiteralPath $chave -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description $Descricao -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        Write-LisoStatus 'OK' 'Ponto de restauração do Windows criado.'
        return $true
    } catch {
        Write-LisoStatus 'AVISO' "Não foi possível criar o ponto de restauração: $($_.Exception.Message)" $Cor.Aviso
        return $false
    } finally {
        if ($null -eq $anterior) {
            Remove-ItemProperty -LiteralPath $chave -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue
        } else {
            Set-ItemProperty -LiteralPath $chave -Name SystemRestorePointCreationFrequency -Value $anterior -Type DWord -ErrorAction SilentlyContinue
        }
    }
}

# ---------------------------------------------------------------------------
# 1. Aplicar
# ---------------------------------------------------------------------------

function Invoke-LisoAplicar {
    $script:LisoLimpezaFeita = $false
    $script:LisoInicioEscolha = $null
    $selecao = @(Get-LisoSelecao)
    Write-LisoTitulo "Aplicar otimizações · perfil $LisoPerfil"
    Write-Host "   Serão processados $($selecao.Count) ajustes. Antes de qualquer mudança, o Liso FPS:" -ForegroundColor $Cor.Texto
    Write-Host '     · cria um ponto de restauração do Windows;' -ForegroundColor $Cor.Suave
    Write-Host '     · salva o estado atual de cada ajuste para você poder desfazer.' -ForegroundColor $Cor.Suave
    Write-Host ''
    Write-Host '   Feche os jogos e programas abertos antes de continuar.' -ForegroundColor $Cor.Aviso
    if ($selecao | Where-Object { $_.Id -eq 'limpeza' }) {
        Write-Host '   A limpeza apaga arquivos temporários e esvazia a lixeira. Isso não pode ser desfeito.' -ForegroundColor $Cor.Aviso
    }
    if (-not (Confirm-Liso 'Deseja continuar?')) { return }

    Write-Host ''
    if (-not (New-LisoPontoRestauracao)) {
        if (-not (Confirm-Liso 'Continuar mesmo sem ponto de restauração?')) { return }
    }

    $sessao = Join-Path $LisoBackups ('{0:yyyyMMdd-HHmmss}' -f (Get-Date))
    New-Item -ItemType Directory -Path $sessao -Force | Out-Null
    $resultado = @()
    $contagem = @{ aplicado = 0; jaEstava = 0; pendente = 0; naoSeAplica = 0; erro = 0 }
    $reiniciar = $false
    Write-Host ''

    foreach ($item in $selecao) {
        $ajuste = $item.Ajuste
        $registro = [ordered]@{ id = $item.Id; nome = $item.Nome; status = ''; antes = $null; erro = $null }
        $aplicavel = $true
        if ($ajuste -and $ajuste.Implementado) { try { $aplicavel = & $ajuste.Aplicavel $ajuste } catch { $aplicavel = "$_" } }
        if (-not $ajuste -or -not $ajuste.Implementado) {
            $registro.status = 'pendente'; $contagem.pendente++
            Write-LisoStatus 'EM BREVE' "$($item.Nome)" $Cor.Suave
        } elseif ($aplicavel -ne $true) {
            $registro.status = 'nao-se-aplica'; $contagem.naoSeAplica++
            Write-LisoStatus 'PULADO' $item.Nome $Cor.Suave "$aplicavel" $Cor.Suave
        } else {
            try {
                $registro.antes = & $ajuste.Detectar $ajuste
                if (& $ajuste.Verificar $ajuste) {
                    $registro.status = 'ja-estava'; $contagem.jaEstava++
                    Write-LisoStatus 'JÁ ATIVO' $item.Nome 'Gray' '' 'Gray'
                } else {
                    $script:LisoSemMudanca = $false
                    $script:LisoManual = $null
                    & $ajuste.Aplicar $ajuste
                    if ($script:LisoManual) {
                        # O Windows não deixou terminar sozinho: mostra o que a pessoa pode fazer, sem contar como erro.
                        $registro.status = 'nao-se-aplica'; $contagem.naoSeAplica++
                        Write-LisoStatus 'PULADO' $item.Nome $Cor.Suave $script:LisoManual $Cor.Texto
                    } elseif ($script:LisoSemMudanca) {
                        # O ajuste perguntou e a pessoa não escolheu nada: não mudou nada, então não conta como aplicado.
                        $registro.status = 'nao-se-aplica'; $contagem.naoSeAplica++
                        Write-LisoStatus 'PULADO' $item.Nome $Cor.Suave 'nenhum programa escolhido' $Cor.Suave
                    } elseif (& $ajuste.Verificar $ajuste) {
                        $registro.status = 'aplicado'; $contagem.aplicado++
                        if ($ajuste.Reinicio) { $reiniciar = $true }
                        Write-LisoStatus 'APLICADO' $item.Nome $Cor.Ok '' $Cor.Texto
                    } else {
                        throw 'A verificação não confirmou a alteração.'
                    }
                }
            } catch {
                $registro.status = 'erro'; $registro.erro = "$_"; $contagem.erro++
                Write-LisoStatus 'ERRO' $item.Nome $Cor.Erro "$_"
                try { if ($null -ne $registro.antes) { & $ajuste.Reverter $ajuste $registro.antes } } catch { }
            }
        }
        $resultado += [pscustomobject]$registro
    }

    [ordered]@{
        versao = $LisoVersao; perfil = $LisoPerfil; data = (Get-Date).ToString('s')
        windows = (Get-LisoSistema).Windows; itens = $resultado
    } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $sessao 'sessao.json') -Encoding UTF8

    Write-Host ''
    Write-LisoLinha
    Write-LisoCampo 'Aplicados' "$($contagem.aplicado)" $Cor.Ok
    Write-LisoCampo 'Já ativos' "$($contagem.jaEstava)"
    Write-LisoCampo 'Pulados' "$($contagem.naoSeAplica)" $Cor.Suave
    Write-LisoCampo 'Em breve' "$($contagem.pendente)" $Cor.Suave
    Write-LisoCampo 'Com erro' "$($contagem.erro)" $(if ($contagem.erro) { $Cor.Erro } else { $Cor.Texto })
    Write-LisoCampo 'Backup' $sessao $Cor.Suave
    if ($reiniciar -and (Confirm-Liso 'Alguns ajustes pedem reinício. Reiniciar agora?')) { Restart-Computer -Force }
    Wait-Liso
}

# ---------------------------------------------------------------------------
# 2. Revisar ajustes
# ---------------------------------------------------------------------------

function Show-LisoRevisao {
    Write-LisoTitulo "Ajustes do perfil $LisoPerfil"
    $n = 0
    foreach ($item in Get-LisoSelecao) {
        $n++
        $estado = if ($item.Ajuste -and $item.Ajuste.Implementado) { 'pronto' } else { 'em breve' }
        Write-Host ('   {0,2}. ' -f $n) -ForegroundColor $Cor.Suave -NoNewline
        Write-Host ('{0,-48}' -f $item.Nome) -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $estado -ForegroundColor $(if ($estado -eq 'pronto') { $Cor.Ok } else { $Cor.Suave })
    }
    Write-Host ''
    Write-Host "   Detalhes de cada ajuste: $LisoSite/otimizar" -ForegroundColor $Cor.Suave
    Wait-Liso
}

# ---------------------------------------------------------------------------
# 3. Desfazer
# ---------------------------------------------------------------------------

function Invoke-LisoDesfazer {
    Write-LisoTitulo 'Desfazer alterações'
    # Mostra as 8 aplicações mais recentes e sempre a primeira, que guarda os valores originais do PC.
    $todas = @(Get-ChildItem -LiteralPath $LisoBackups -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'sessao.json') } | Sort-Object Name -Descending)
    $sessoes = if ($todas.Count -gt 9) { @($todas[0..7]) + @($todas[-1]) } else { $todas }
    $opcoes = @{}
    $n = 0
    foreach ($s in $sessoes) {
        $arquivo = Join-Path $s.FullName 'sessao.json'
        if (-not (Test-Path -LiteralPath $arquivo)) { continue }
        $dados = Get-Content -LiteralPath $arquivo -Raw -Encoding UTF8 | ConvertFrom-Json
        $alterados = @($dados.itens | Where-Object { $_.status -eq 'aplicado' }).Count
        $n++
        $opcoes["$n"] = $dados
        $quando = [datetime]::Parse($dados.data).ToString('dd/MM/yyyy HH:mm')
        Write-Host "   [$n] " -ForegroundColor $Cor.Marca -NoNewline
        $marca = if ($todas.Count -gt 9 -and $s -eq $todas[-1]) { '  ·  primeira (valores originais)' } else { '' }
        Write-Host ('{0}  ·  perfil {1}  ·  {2} ajustes alterados{3}' -f $quando, $dados.perfil, $alterados, $marca) -ForegroundColor $Cor.Texto
    }
    if (-not $n) { Write-Host '   Nenhuma aplicação do Liso FPS encontrada neste PC.' -ForegroundColor $Cor.Suave }
    Write-Host ''
    Write-Host '   [R] ' -ForegroundColor $Cor.Marca -NoNewline
    Write-Host 'Abrir a Restauração do Sistema do Windows (volta tudo ao ponto criado)' -ForegroundColor $Cor.Texto
    Write-Host '   [0] ' -ForegroundColor $Cor.Marca -NoNewline
    Write-Host 'Voltar' -ForegroundColor $Cor.Texto
    $escolha = Read-LisoTecla
    if ($escolha -match '^[rR]$') { Start-Process 'rstrui.exe'; return }
    if (-not $opcoes.ContainsKey($escolha)) { return }

    $dados = $opcoes[$escolha]
    if (-not (Confirm-Liso 'Desfazer os ajustes desta aplicação?')) { return }
    Write-Host ''
    $itens = @($dados.itens | Where-Object { $_.status -eq 'aplicado' })
    [array]::Reverse($itens)
    foreach ($item in $itens) {
        $ajuste = $LisoAjustes[$item.id]
        if ($ajuste.SemDesfazer) {
            Write-LisoStatus 'AVISO' $item.nome $Cor.Aviso 'arquivos apagados não voltam'
            continue
        }
        try {
            & $ajuste.Reverter $ajuste $item.antes
            Write-LisoStatus 'DESFEITO' $item.nome
        } catch {
            Write-LisoStatus 'ERRO' $item.nome $Cor.Erro "$_"
        }
    }
    if (-not $itens.Count) { Write-Host '   Nada para desfazer nesta aplicação.' -ForegroundColor $Cor.Suave }
    Wait-Liso
}

# ---------------------------------------------------------------------------
# 4. Diagnóstico
# ---------------------------------------------------------------------------

function Show-LisoDiagnostico {
    Write-LisoTitulo 'Diagnóstico do PC'
    $sistema = Get-LisoSistema
    Write-LisoCampo 'Windows' $sistema.Windows
    Write-LisoCampo 'Processador' $sistema.Processador
    foreach ($placa in $sistema.Placas) { Write-LisoCampo 'Vídeo' $placa }
    Write-LisoCampo 'Memória' $sistema.Memoria
    Write-LisoCampo 'Energia' $sistema.Energia
    Write-LisoCampo 'PowerShell' $PSVersionTable.PSVersion.ToString()
    if ($sistema.Build -and $sistema.Build -lt 17763) {
        Write-Host ''
        Write-Host '   Esta versão do Windows é antiga. O Liso FPS é testado no Windows 10 (1809 ou mais novo) e 11.' -ForegroundColor $Cor.Aviso
    }
    Write-Host ''
    Write-Host '   Verificações (o Liso não muda estes itens, só avisa)' -ForegroundColor $Cor.Texto
    Write-LisoLinha
    $checagens = @(Get-LisoChecagens)
    Write-LisoChecagens $checagens
    Write-Host ''
    if (Confirm-Liso 'Salvar este relatório na Área de Trabalho (para enviar ao suporte)?') {
        $relatorio = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Liso-FPS-diagnostico.txt'
        @(
            "Liso FPS $LisoVersao - diagnóstico de $(Get-Date -Format 'dd/MM/yyyy HH:mm')"
            "Perfil: $LisoPerfil"
            "Windows: $($sistema.Windows)"
            "Processador: $($sistema.Processador)"
            "Vídeo: $($sistema.Placas -join '; ')"
            "Memória: $($sistema.Memoria)"
            "Energia: $($sistema.Energia)"
            "PowerShell: $($PSVersionTable.PSVersion)"
            ''
            'Verificações:'
            ($checagens | ForEach-Object { "[$(if ($_.Ok) { 'OK' } else { '!!' })] $($_.Nome): $($_.Detalhe) $($_.Dica)" })
        ) | Set-Content -LiteralPath $relatorio -Encoding UTF8
        Write-LisoStatus 'SALVO' $relatorio
    }
    Wait-Liso
}

# ---------------------------------------------------------------------------
# 5. Comunidade e suporte
# ---------------------------------------------------------------------------

function Show-LisoComunidade {
    Write-LisoTitulo 'Comunidade e suporte'
    Write-Host '   [1] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Entrar no Discord do Liso FPS' -ForegroundColor $Cor.Texto
    Write-Host '   [2] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Abrir o site' -ForegroundColor $Cor.Texto
    Write-Host '   [3] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host "Contato por e-mail ($LisoEmail)" -ForegroundColor $Cor.Texto
    Write-Host '   [4] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Abrir a pasta de registros e backups' -ForegroundColor $Cor.Texto
    Write-Host '   [0] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Voltar' -ForegroundColor $Cor.Texto
    switch (Read-LisoTecla) {
        '1' { Start-Process $LisoDiscord }
        '2' { Start-Process $LisoSite }
        '3' { Start-Process "mailto:$LisoEmail" }
        '4' { Start-Process 'explorer.exe' $LisoPasta }
    }
}

# ---------------------------------------------------------------------------
# Menu principal
# ---------------------------------------------------------------------------

function Show-LisoMenu {
    Clear-Host
    Show-LisoLogo
    $sistema = Get-LisoSistema
    $selecao = @(Get-LisoSelecao)
    $prontos = @($selecao | Where-Object { $_.Ajuste -and $_.Ajuste.Implementado }).Count
    $ultima = Get-LisoUltimaSessao
    Write-LisoCampo 'Perfil' "$LisoPerfil  ·  $($selecao.Count) ajustes ($prontos prontos)"
    Write-LisoCampo 'Windows' $sistema.Windows
    Write-LisoCampo 'Hardware' (@($sistema.Processador) + $sistema.Placas + $sistema.Memoria -join '  ·  ')
    Write-LisoCampo 'Backup' $(if ($ultima) { "último em $([datetime]::ParseExact($ultima.Name, 'yyyyMMdd-HHmmss', $null).ToString('dd/MM/yyyy HH:mm'))" } else { 'nenhum ainda' }) $Cor.Suave
    Write-Host ''
    Write-LisoLinha
    $itens = @(
        @('1', 'Aplicar otimizações', 'cria ponto de restauração e aplica seu perfil'),
        @('2', 'Revisar ajustes', 'veja o que será alterado antes de aplicar'),
        @('3', 'Desfazer alterações', 'volta o PC ao estado salvo pelo Liso'),
        @('4', 'Diagnóstico do PC', 'hardware, Windows e relatório para o suporte'),
        @('5', 'Comunidade e suporte', 'Discord, site, contato e registros')
    )
    foreach ($i in $itens) {
        Write-Host "   [$($i[0])] " -ForegroundColor $Cor.Marca -NoNewline
        Write-Host ('{0,-24}' -f $i[1]) -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $i[2] -ForegroundColor $Cor.Suave
    }
    Write-Host ''
    Write-Host '   [0] ' -ForegroundColor $Cor.Marca -NoNewline
    Write-Host 'Sair' -ForegroundColor $Cor.Texto
    Write-LisoLinha
}

Write-LisoLog "Liso FPS $LisoVersao iniciado. Perfil: $LisoPerfil. Itens: $(($LisoItens | ForEach-Object { $_.Id }) -join ', ')"
while ($true) {
    Show-LisoMenu
    switch (Read-LisoTecla) {
        '1' { Invoke-LisoAplicar }
        '2' { Show-LisoRevisao }
        '3' { Invoke-LisoDesfazer }
        '4' { Show-LisoDiagnostico }
        '5' { Show-LisoComunidade }
        '0' { Write-LisoLog 'Encerrado pelo usuário.'; Clear-Host; return }
    }
}
