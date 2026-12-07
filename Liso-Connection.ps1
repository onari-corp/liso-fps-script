<#
    Liso Connection · conexão mais estável para jogar
    Parte do Liso FPS · https://lisofps.com/conexao

    Arquivo igual para todo mundo. O que ele faz, sempre perguntando antes:
      · testa vários DNS no seu PC e troca pelo mais rápido;
      · mede o ping, a oscilação e a perda de pacotes da sua internet;
      · limpa o cache de DNS;
      · tira o modo de economia da placa de rede;
      · (opcional) faz o Windows enviar os dados do jogo sem esperar (jogos antigos).

    Antes de mudar algo, o Liso guarda como estava em C:\ProgramData\LisoFPS\connection.
    A opção Desfazer volta tudo. Nada é baixado, instalado ou enviado para ninguém.
#>

$LisoOrigem = ''
$LisoVersao = '0.1.0'
$LisoSite = 'https://lisofps.com'
$LisoDiscord = 'https://discord.gg/vSeW6UWsyF'
$LisoEmail = 'onari.support@gmail.com'
$LisoPasta = Join-Path $env:ProgramData 'LisoFPS\connection'
$LisoEstadoArq = Join-Path $LisoPasta 'estado-original.json'
$LisoLogAtual = Join-Path $LisoPasta ("connection-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))

# ---------------------------------------------------------------------------
# Preparação: acentos, janela, 64 bits e administrador
# ---------------------------------------------------------------------------

try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
try { $Host.UI.RawUI.WindowTitle = "Liso Connection $LisoVersao" } catch { }

function Test-LisoAdmin {
    $identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
    return ([Security.Principal.WindowsPrincipal]$identidade).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Reabre em 64 bits e como administrador: pelo arquivo, usa o próprio caminho; pelo comando do site, baixa de novo.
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
        Write-Host '  Abra o Terminal como administrador e execute o Liso Connection novamente.' -ForegroundColor Yellow
        [void](Read-Host '  Pressione Enter para sair')
        exit 1
    }
    try {
        Start-Process -FilePath $powershell -ArgumentList $argumentos -Verb RunAs
    } catch {
        Write-Host ''
        Write-Host '  O Liso Connection precisa de permissão de administrador para ajustar a rede.' -ForegroundColor Yellow
        Write-Host '  A permissão foi recusada. Nada foi alterado.' -ForegroundColor Yellow
        [void](Read-Host '  Pressione Enter para sair')
    }
    exit
}

if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
    Restart-Liso 'Este PowerShell é de 32 bits.'
}
if (-not (Test-LisoAdmin)) {
    Restart-Liso 'O Liso Connection precisa ser executado como administrador.'
}
if ($PSCommandPath) { Unblock-File -LiteralPath $PSCommandPath -ErrorAction SilentlyContinue }
if (-not (Test-Path -LiteralPath $LisoPasta)) { New-Item -ItemType Directory -Path $LisoPasta -Force | Out-Null }

# ---------------------------------------------------------------------------
# Componentes visuais (mesmo padrão do Liso FPS)
# ---------------------------------------------------------------------------

$Cor = @{ Marca = 'Cyan'; Texto = 'White'; Suave = 'DarkGray'; Ok = 'Green'; Aviso = 'Yellow'; Erro = 'Red' }

function Write-LisoLog {
    param([string]$Mensagem)
    try { Add-Content -LiteralPath $LisoLogAtual -Value ('{0:yyyy-MM-dd HH:mm:ss} {1}' -f (Get-Date), $Mensagem) -Encoding UTF8 } catch { }
}

function Write-LisoStatus {
    param([string]$Etiqueta, [string]$Mensagem, [string]$CorEtiqueta = $Cor.Ok)
    Write-Host '   ' -NoNewline
    Write-Host ('{0,-9}' -f $Etiqueta) -ForegroundColor $CorEtiqueta -NoNewline
    Write-Host " $Mensagem" -ForegroundColor $Cor.Texto
    Write-LisoLog "$Etiqueta $Mensagem"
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
    Write-Host ''
    foreach ($linha in $liso) { Write-Host "   $linha" -ForegroundColor $Cor.Marca }
    Write-Host '   C O N N E C T I O N' -ForegroundColor $Cor.Texto
    Write-Host ''
    Write-Host "   Conexão mais estável para jogar  ·  versão $LisoVersao" -ForegroundColor $Cor.Suave
    Write-Host ''
}

function Write-LisoLinha { Write-Host ('   ' + ('─' * 58)) -ForegroundColor $Cor.Suave }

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
    return ((Read-LisoTecla "   $Pergunta [S/N]") -match '^[sSyY]')
}

function Wait-Liso {
    Write-Host ''
    Write-Host '   Pressione qualquer tecla para voltar ao menu...' -ForegroundColor $Cor.Suave -NoNewline
    try { [void][Console]::ReadKey($true) } catch { [void](Read-Host) }
}

# ---------------------------------------------------------------------------
# Estado original: guardado só na primeira vez que cada coisa é mudada,
# para o Desfazer sempre voltar ao que era antes do Liso.
# ---------------------------------------------------------------------------

function Get-LisoEstado {
    $vazio = [pscustomobject]@{ dns = [pscustomobject]@{}; placa = [pscustomobject]@{}; nagle = [pscustomobject]@{} }
    if (-not (Test-Path -LiteralPath $LisoEstadoArq)) { return $vazio }
    try {
        $estado = Get-Content -LiteralPath $LisoEstadoArq -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($parte in @('dns', 'placa', 'nagle')) {
            if (-not $estado.PSObject.Properties[$parte]) { $estado | Add-Member -NotePropertyName $parte -NotePropertyValue ([pscustomobject]@{}) }
        }
        return $estado
    } catch { return $vazio }
}

function Save-LisoEstado {
    param($Estado)
    $Estado | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $LisoEstadoArq -Encoding UTF8
}

function Add-LisoEstado {
    param($Estado, [string]$Parte, [string]$Chave, $Valor)
    if (-not $Estado.$Parte.PSObject.Properties[$Chave]) {
        $Estado.$Parte | Add-Member -NotePropertyName $Chave -NotePropertyValue $Valor
    }
}

function Test-LisoTemEstado {
    $e = Get-LisoEstado
    return [bool](@($e.dns.PSObject.Properties).Count + @($e.placa.PSObject.Properties).Count + @($e.nagle.PSObject.Properties).Count)
}

# ---------------------------------------------------------------------------
# Placas de rede
# ---------------------------------------------------------------------------

# Placas físicas (cabo e Wi-Fi). Ficam de fora VPN, máquinas virtuais e Bluetooth.
function Get-LisoPlacas {
    @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object {
        $_.PhysicalMediaType -match '802\.3|802\.11' -or $_.InterfaceDescription -match 'Ethernet|Wi-?Fi|Wireless|LAN|WLAN'
    } | Where-Object { $_.InterfaceDescription -notmatch 'Bluetooth|Virtual|Hyper-V|VPN|TAP-' })
}

# A placa que está levando você à internet agora (a de menor custo de rota).
function Get-LisoPlacaPrincipal {
    $config = @(Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' })
    $config = $config | Sort-Object { $_.IPv4DefaultGateway[0].RouteMetric + $_.NetIPv4Interface.InterfaceMetric } | Select-Object -First 1
    if (-not $config) { return $null }
    [pscustomobject]@{
        Placa = $config.NetAdapter
        Indice = $config.InterfaceIndex
        Roteador = [string]$config.IPv4DefaultGateway[0].NextHop
        Wifi = ($config.NetAdapter.PhysicalMediaType -match '802\.11' -or $config.NetAdapter.InterfaceDescription -match 'Wi-?Fi|Wireless|WLAN')
    }
}

function Get-LisoWifiInfo {
    $saida = (netsh wlan show interfaces 2>$null) | Out-String
    $canal = if ($saida -match '(?m)^\s*(Channel|Canal)\s*:\s*(\d+)') { [int]$Matches[2] } else { $null }
    $sinal = if ($saida -match '(?m)^\s*(Signal|Sinal)\s*:\s*(\d+)\s*%') { [int]$Matches[2] } else { $null }
    $banda = $null
    if ($saida -match '(?m)^\s*(Band|Banda)\s*:\s*([\d.,]+)\s*GHz') { $banda = $Matches[2].Replace('.', ',') + ' GHz' }
    elseif ($canal) { $banda = if ($canal -gt 14) { '5 GHz' } else { '2,4 GHz' } }
    [pscustomobject]@{ Canal = $canal; Sinal = $sinal; Banda = $banda }
}

function Format-LisoConexao {
    param($Principal)
    if (-not $Principal) { return 'sem internet agora' }
    if ($Principal.Wifi) {
        $w = Get-LisoWifiInfo
        $partes = @('Wi-Fi')
        if ($w.Banda) { $partes += $w.Banda }
        if ($w.Sinal) { $partes += "sinal $($w.Sinal)%" }
        return ($partes -join '  ·  ')
    }
    return "Cabo  ·  $($Principal.Placa.LinkSpeed)"
}

# ---------------------------------------------------------------------------
# DNS
# ---------------------------------------------------------------------------

# Só DNS públicos grandes, gratuitos e sem bloqueio surpresa. O AdGuard é a versão sem filtro.
$LisoDns = @(
    [pscustomobject]@{ Nome = 'Cloudflare'; V4 = @('1.1.1.1', '1.0.0.1'); V6 = @('2606:4700:4700::1111', '2606:4700:4700::1001') }
    [pscustomobject]@{ Nome = 'Google'; V4 = @('8.8.8.8', '8.8.4.4'); V6 = @('2001:4860:4860::8888', '2001:4860:4860::8844') }
    [pscustomobject]@{ Nome = 'Quad9'; V4 = @('9.9.9.9', '149.112.112.112'); V6 = @('2620:fe::fe', '2620:fe::9') }
    [pscustomobject]@{ Nome = 'OpenDNS'; V4 = @('208.67.222.222', '208.67.220.220'); V6 = @('2620:119:35::35', '2620:119:53::53') }
    [pscustomobject]@{ Nome = 'AdGuard'; V4 = @('94.140.14.140', '94.140.14.141'); V6 = @('2a10:50c0::1:ff', '2a10:50c0::2:ff') }
)
# Endereços que um jogador abre todo dia: launchers, lojas e chat.
$LisoDominiosTeste = @('google.com', 'youtube.com', 'steampowered.com', 'riotgames.com', 'epicgames.com', 'discord.com')

function Get-LisoNomeDns {
    param([string]$Ip)
    foreach ($p in $LisoDns) { if (($p.V4 + $p.V6) -contains $Ip) { return $p.Nome } }
    if ($Ip -match '^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|fe80:|fd)') { return 'do roteador' }
    return 'da operadora'
}

function Get-LisoDnsAtual {
    param([int]$Indice)
    @((Get-DnsClientServerAddress -InterfaceIndex $Indice -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses)
}

function Measure-LisoDns {
    param([string]$Servidor)
    $tempos = New-Object System.Collections.ArrayList
    $falhas = 0
    for ($rodada = 0; $rodada -lt 3; $rodada++) {
        foreach ($dominio in $LisoDominiosTeste) {
            $relogio = [Diagnostics.Stopwatch]::StartNew()
            try {
                $null = Resolve-DnsName -Name $dominio -Server $Servidor -Type A -DnsOnly -NoHostsFile -QuickTimeout -ErrorAction Stop
                $relogio.Stop()
                [void]$tempos.Add($relogio.Elapsed.TotalMilliseconds)
            } catch {
                $falhas++
            }
            # Servidor que não responde nada: desiste logo em vez de esperar todas as consultas.
            if ($falhas -ge 4 -and -not $tempos.Count) { break }
        }
        if ($falhas -ge 4 -and -not $tempos.Count) { break }
    }
    $mediana = $null
    if ($tempos.Count) {
        $ordenados = @($tempos | Sort-Object)
        $mediana = [math]::Round($ordenados[[math]::Floor($ordenados.Count / 2)])
    }
    [pscustomobject]@{ Ms = $mediana; Falhas = $falhas; Total = 3 * $LisoDominiosTeste.Count }
}

function Write-LisoBarra {
    param([string]$Nome, $Ms, [int]$Maximo, [bool]$Melhor, [string]$Nota = '')
    Write-Host ('   {0,-32}' -f $Nome) -ForegroundColor $(if ($Melhor) { $Cor.Marca } else { $Cor.Texto }) -NoNewline
    if ($null -eq $Ms) { Write-Host 'não respondeu' -ForegroundColor $Cor.Erro; return }
    $largura = [math]::Max(1, [math]::Round(24 * $Ms / [math]::Max(1, $Maximo)))
    Write-Host ('█' * $largura) -ForegroundColor $(if ($Melhor) { $Cor.Marca } else { $Cor.Suave }) -NoNewline
    Write-Host (' {0} ms' -f $Ms) -ForegroundColor $Cor.Texto -NoNewline
    Write-Host $(if ($Nota) { "  $Nota" } else { '' }) -ForegroundColor $Cor.Suave
}

function Set-LisoDnsTodas {
    param([string[]]$Enderecos)
    $estado = Get-LisoEstado
    $ok = 0
    foreach ($placa in Get-LisoPlacas) {
        $guid = $placa.InterfaceGuid
        try {
            $v4 = (Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid" -Name NameServer -ErrorAction SilentlyContinue).NameServer
            $v6 = (Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\$guid" -Name NameServer -ErrorAction SilentlyContinue).NameServer
            Add-LisoEstado $estado 'dns' $guid ([pscustomobject]@{ nome = $placa.Name; v4 = [string]$v4; v6 = [string]$v6 })
            Set-DnsClientServerAddress -InterfaceIndex $placa.ifIndex -ServerAddresses $Enderecos -ErrorAction Stop
            $ok++
            Write-LisoStatus 'OK' "DNS trocado em $($placa.Name)"
        } catch {
            Write-LisoStatus 'ERRO' "$($placa.Name): $($_.Exception.Message)" $Cor.Erro
        }
    }
    Save-LisoEstado $estado
    Clear-DnsClientCache -ErrorAction SilentlyContinue
    return $ok
}

function Invoke-LisoDns {
    Write-LisoTitulo 'Escolher o DNS mais rápido'
    $principal = Get-LisoPlacaPrincipal
    if (-not $principal) {
        Write-Host '   Não encontramos uma conexão com a internet agora. Conecte o cabo ou o Wi-Fi e tente de novo.' -ForegroundColor $Cor.Aviso
        Wait-Liso; return
    }
    Write-Host '   O DNS é o "catálogo" que transforma nomes (como riotgames.com) em endereços.' -ForegroundColor $Cor.Suave
    Write-Host '   Um DNS mais rápido faz sites, launchers e a busca de partida responderem antes.' -ForegroundColor $Cor.Suave
    Write-Host '   Ele não muda o ping dentro da partida: isso depende da rota até o servidor do jogo.' -ForegroundColor $Cor.Suave
    Write-Host ''
    Write-Host '   Testando no seu PC (leva uns 20 segundos)...' -ForegroundColor $Cor.Texto
    Write-Host ''

    $candidatos = New-Object System.Collections.ArrayList
    $atuais = @(Get-LisoDnsAtual $principal.Indice)
    $atualIp = $atuais | Select-Object -First 1
    if ($atualIp -and -not ($LisoDns | Where-Object { ($_.V4 + $_.V6) -contains $atualIp })) {
        [void]$candidatos.Add([pscustomobject]@{ Nome = "Seu DNS atual ($(Get-LisoNomeDns $atualIp))"; Provedor = $null; Ip = $atualIp })
    }
    foreach ($p in $LisoDns) {
        $nome = $p.Nome
        if ($atuais -contains $p.V4[0]) { $nome = "$nome (o seu atual)" }
        [void]$candidatos.Add([pscustomobject]@{ Nome = $nome; Provedor = $p; Ip = $p.V4[0] })
    }

    $resultados = @()
    foreach ($c in $candidatos) {
        Write-Host ("   Testando {0}..." -f $c.Nome) -ForegroundColor $Cor.Suave
        $m = Measure-LisoDns $c.Ip
        # Mais de 1 em cada 3 consultas sem resposta: não serve para jogar.
        $ms = if ($m.Falhas -gt ($m.Total / 3)) { $null } else { $m.Ms }
        $resultados += [pscustomobject]@{ Nome = $c.Nome; Provedor = $c.Provedor; Ip = $c.Ip; Ms = $ms }
    }
    $validos = @($resultados | Where-Object { $null -ne $_.Ms } | Sort-Object Ms)
    Write-LisoTitulo 'Escolher o DNS mais rápido · resultado'
    if (-not $validos.Count) {
        Write-Host '   Nenhum DNS respondeu. Sua internet pode estar fora do ar ou bloqueando testes de DNS.' -ForegroundColor $Cor.Aviso
        Wait-Liso; return
    }
    $maximo = ($validos | Measure-Object Ms -Maximum).Maximum
    $ordem = @($validos) + @($resultados | Where-Object { $null -eq $_.Ms })
    $opcoes = @{}
    $n = 0
    foreach ($r in $ordem) {
        if ($r.Provedor -and $null -ne $r.Ms) { $n++; $opcoes["$n"] = $r; Write-Host "   [$n]" -ForegroundColor $Cor.Marca -NoNewline }
        else { Write-Host '      ' -NoNewline }
        Write-LisoBarra $r.Nome $r.Ms $maximo ($r -eq $validos[0])
    }
    Write-Host ''
    Write-Host '   Tempo de resposta típico (mediana de 18 consultas). Menor é melhor.' -ForegroundColor $Cor.Suave

    $melhor = $validos[0]
    $atual = $resultados | Where-Object { $_.Ip -eq $atualIp } | Select-Object -First 1
    if ($atual -and $null -ne $atual.Ms -and ($atual.Ms - $melhor.Ms) -le [math]::Max(3, $melhor.Ms * 0.1)) {
        Write-Host ''
        Write-Host '   Seu DNS atual já está entre os mais rápidos. Não precisa trocar.' -ForegroundColor $Cor.Ok
    }
    if (-not $n) { Wait-Liso; return }
    Write-Host ''
    Write-Host '   Digite o número do DNS que você quer usar, ou 0 para não mudar nada.' -ForegroundColor $Cor.Texto
    Write-Host '   A troca vale para o cabo e o Wi-Fi. O Desfazer volta o DNS que você tinha.' -ForegroundColor $Cor.Suave
    $escolha = Read-LisoTecla
    if (-not $opcoes.ContainsKey($escolha)) { return }
    $p = $opcoes[$escolha].Provedor
    Write-Host ''
    $feitas = Set-LisoDnsTodas ($p.V4 + $p.V6)
    if ($feitas) {
        Write-Host ''
        Write-Host "   Pronto. Agora o seu PC usa o DNS $($p.Nome)." -ForegroundColor $Cor.Ok
        Write-Host '   Se algum site parar de abrir, escolha Desfazer no menu.' -ForegroundColor $Cor.Suave
    }
    Wait-Liso
}

function Invoke-LisoLimparCache {
    Write-LisoTitulo 'Limpar o cache de DNS'
    Write-Host '   O Windows guarda os endereços que já visitou. Se um deles mudou, o site ou o servidor' -ForegroundColor $Cor.Suave
    Write-Host '   do jogo pode não abrir. Limpar faz o Windows buscar tudo de novo. Não apaga nada seu.' -ForegroundColor $Cor.Suave
    Write-Host ''
    try {
        Clear-DnsClientCache -ErrorAction Stop
        Write-LisoStatus 'OK' 'Cache de DNS limpo.'
    } catch {
        Write-LisoStatus 'ERRO' $_.Exception.Message $Cor.Erro
    }
    Wait-Liso
}

# ---------------------------------------------------------------------------
# Placa de rede sem modo de economia
# ---------------------------------------------------------------------------

# Nomes que os fabricantes usam para a economia de energia da placa com cabo (Intel, Realtek, Killer...).
$LisoChavesEconomia = @('*EEE', 'EEELinkAdvertisement', 'AdvancedEEE', 'EnableGreenEthernet', 'GreenEthernet', 'PowerSavingMode', 'ULPMode')

function Invoke-LisoPlaca {
    Write-LisoTitulo 'Placa de rede sempre em desempenho máximo'
    Write-Host '   O Windows e a própria placa podem reduzir a energia da rede para economizar.' -ForegroundColor $Cor.Suave
    Write-Host '   Isso às vezes causa picos de lag ou quedas rápidas, principalmente em notebook.' -ForegroundColor $Cor.Suave
    Write-Host ''
    Write-Host '   A internet pode cair por 2 a 5 segundos enquanto a placa reinicia. Feche os jogos antes.' -ForegroundColor $Cor.Aviso
    if (-not (Confirm-Liso 'Continuar?')) { return }
    Write-Host ''
    $estado = Get-LisoEstado
    foreach ($placa in Get-LisoPlacas) {
        $antes = [pscustomobject]@{ nome = $placa.Name; desligar = $null; avancadas = @() }
        $mudou = $false
        try {
            $energia = Get-NetAdapterPowerManagement -Name $placa.Name -ErrorAction Stop
            $antes.desligar = [string]$energia.AllowComputerToTurnOffDevice
            if ($antes.desligar -eq 'Enabled') {
                Set-NetAdapterPowerManagement -Name $placa.Name -AllowComputerToTurnOffDevice Disabled -NoRestart -ErrorAction Stop
                $mudou = $true
            }
        } catch { }
        foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $placa.Name -AllProperties -ErrorAction SilentlyContinue | Where-Object { $LisoChavesEconomia -contains $_.RegistryKeyword })) {
            $atual = [string]@($p.RegistryValue)[0]
            if ($atual -eq '0') { continue }
            # Só mexe se a placa aceita 0 (desligado) para essa opção.
            if ($p.ValidRegistryValues -and (@($p.ValidRegistryValues) -notcontains '0')) { continue }
            try {
                Set-NetAdapterAdvancedProperty -Name $placa.Name -RegistryKeyword $p.RegistryKeyword -RegistryValue '0' -NoRestart -ErrorAction Stop
                $antes.avancadas += [pscustomobject]@{ chave = $p.RegistryKeyword; valor = $atual }
                $mudou = $true
            } catch { }
        }
        if ($mudou) {
            Add-LisoEstado $estado 'placa' $placa.InterfaceGuid $antes
            Save-LisoEstado $estado
            Restart-NetAdapter -Name $placa.Name -ErrorAction SilentlyContinue
            Write-LisoStatus 'OK' "$($placa.Name): economia de energia desligada"
        } else {
            Write-LisoStatus 'OK' "$($placa.Name) (já estava assim ou não tem essa opção)"
        }
    }
    Wait-Liso
}

# ---------------------------------------------------------------------------
# Enviar dados sem esperar (Nagle). Só ajuda jogos que usam TCP, como alguns MMOs antigos.
# ---------------------------------------------------------------------------

function Invoke-LisoNagle {
    Write-LisoTitulo 'Enviar dados do jogo sem esperar (jogos antigos)'
    Write-Host '   O Windows junta pacotes pequenos antes de enviar, para economizar internet.' -ForegroundColor $Cor.Suave
    Write-Host '   Desligar isso pode reduzir o atraso em jogos antigos que usam TCP (alguns MMOs).' -ForegroundColor $Cor.Suave
    Write-Host '   Jogos atuais como Valorant, CS2, Fortnite e LoL usam outro tipo de conexão (UDP)' -ForegroundColor $Cor.Suave
    Write-Host '   e não mudam nada com este ajuste. Vale reiniciar o PC depois.' -ForegroundColor $Cor.Suave
    Write-Host ''
    if (-not (Confirm-Liso 'Aplicar?')) { return }
    Write-Host ''
    $estado = Get-LisoEstado
    foreach ($placa in Get-LisoPlacas) {
        $caminho = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($placa.InterfaceGuid)"
        if (-not (Test-Path -LiteralPath $caminho)) { continue }
        $antes = foreach ($nome in @('TcpAckFrequency', 'TCPNoDelay')) {
            $v = (Get-ItemProperty -LiteralPath $caminho -Name $nome -ErrorAction SilentlyContinue).$nome
            [pscustomobject]@{ nome = $nome; existia = ($null -ne $v); valor = $v }
        }
        try {
            Add-LisoEstado $estado 'nagle' $placa.InterfaceGuid ([pscustomobject]@{ nome = $placa.Name; valores = @($antes) })
            New-ItemProperty -LiteralPath $caminho -Name TcpAckFrequency -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
            New-ItemProperty -LiteralPath $caminho -Name TCPNoDelay -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
            Write-LisoStatus 'OK' $placa.Name
        } catch {
            Write-LisoStatus 'ERRO' "$($placa.Name): $($_.Exception.Message)" $Cor.Erro
        }
    }
    Save-LisoEstado $estado
    Wait-Liso
}

# ---------------------------------------------------------------------------
# Testar a conexão: ping, oscilação e perda até o roteador e até a internet
# ---------------------------------------------------------------------------

function Measure-LisoPing {
    param([string]$Destino, [int]$Vezes = 20)
    $ping = New-Object System.Net.NetworkInformation.Ping
    $tempos = New-Object System.Collections.ArrayList
    $perdidos = 0
    for ($i = 0; $i -lt $Vezes; $i++) {
        try {
            $r = $ping.Send($Destino, 1000)
            if ($r.Status -eq 'Success') { [void]$tempos.Add([int]$r.RoundtripTime) } else { $perdidos++ }
        } catch { $perdidos++ }
        Start-Sleep -Milliseconds 150
    }
    $media = $null; $oscilacao = $null
    if ($tempos.Count) {
        $media = [math]::Round(($tempos | Measure-Object -Average).Average)
        $somaDif = 0
        for ($i = 1; $i -lt $tempos.Count; $i++) { $somaDif += [math]::Abs($tempos[$i] - $tempos[$i - 1]) }
        $oscilacao = if ($tempos.Count -gt 1) { [math]::Round($somaDif / ($tempos.Count - 1)) } else { 0 }
    }
    [pscustomobject]@{ Media = $media; Oscilacao = $oscilacao; Perda = [math]::Round(100 * $perdidos / $Vezes) }
}

function Show-LisoTeste {
    Write-LisoTitulo 'Testar minha conexão'
    $principal = Get-LisoPlacaPrincipal
    if (-not $principal) {
        Write-Host '   Não encontramos uma conexão com a internet agora.' -ForegroundColor $Cor.Aviso
        Wait-Liso; return
    }
    Write-Host '   Medindo por uns 10 segundos. Evite downloads e vídeos enquanto isso.' -ForegroundColor $Cor.Suave
    $casa = Measure-LisoPing $principal.Roteador
    $internet = Measure-LisoPing '1.1.1.1'
    $wifi = if ($principal.Wifi) { Get-LisoWifiInfo } else { $null }
    $dns = @(Get-LisoDnsAtual $principal.Indice) | Select-Object -First 1

    Write-LisoTitulo 'Testar minha conexão · resultado'
    Write-LisoCampo 'Conexão' (Format-LisoConexao $principal)
    Write-LisoCampo 'DNS' $(if ($dns) { "$(Get-LisoNomeDns $dns) ($dns)" } else { 'automático' })
    Write-Host ''
    Write-Host ('   {0,-24}{1,10}{2,12}{3,10}' -f '', 'ping', 'oscilação', 'perda') -ForegroundColor $Cor.Suave
    foreach ($linha in @(@('Até o seu roteador', $casa), @('Até a internet', $internet))) {
        $m = $linha[1]
        Write-Host ('   {0,-24}' -f $linha[0]) -ForegroundColor $Cor.Texto -NoNewline
        if ($null -eq $m.Media) { Write-Host 'sem resposta' -ForegroundColor $Cor.Erro; continue }
        Write-Host ('{0,10}{1,12}' -f "$($m.Media) ms", "$($m.Oscilacao) ms") -ForegroundColor $Cor.Texto -NoNewline
        Write-Host ('{0,10}' -f "$($m.Perda)%") -ForegroundColor $(if ($m.Perda) { $Cor.Aviso } else { $Cor.Texto })
    }
    Write-Host ''
    Write-Host '   O que isso quer dizer' -ForegroundColor $Cor.Texto
    Write-LisoLinha
    $dicas = @()
    if ($null -ne $casa.Media -and ($casa.Media -gt $(if ($principal.Wifi) { 15 } else { 3 }) -or $casa.Oscilacao -gt 5 -or $casa.Perda)) {
        $dicas += 'A rede dentro da sua casa está instável. O problema está entre o PC e o roteador, não na operadora.'
    }
    if ($principal.Wifi) {
        $dicas += 'Você está no Wi-Fi. Para jogar, o cabo é sempre mais estável.'
        if ($wifi.Banda -eq '2,4 GHz') { $dicas += 'Seu Wi-Fi está em 2,4 GHz. Se o roteador tiver a rede 5 GHz (às vezes com "5G" no nome), use ela.' }
        if ($wifi.Sinal -and $wifi.Sinal -lt 60) { $dicas += "O sinal está fraco ($($wifi.Sinal)%). Chegue o PC mais perto do roteador ou use um repetidor." }
    }
    if ($internet.Oscilacao -gt 10) { $dicas += 'O ping está oscilando bastante. Veja se alguém está baixando ou assistindo vídeo na mesma rede.' }
    if ($internet.Perda -ge 2) { $dicas += 'Há perda de pacotes. Se continuar com o cabo, reinicie o roteador e, se não resolver, fale com a operadora.' }
    if (-not $dicas.Count) { $dicas += 'Tudo certo. Sua conexão está estável.' }
    foreach ($d in $dicas) { Write-Host "   · $d" -ForegroundColor $Cor.Texto }
    Write-Host ''
    Write-Host '   O ping dentro do jogo também depende da distância até o servidor dele.' -ForegroundColor $Cor.Suave
    Write-Host '   Escolha sempre o servidor mais perto de você (por exemplo, São Paulo).' -ForegroundColor $Cor.Suave
    Write-LisoLog "Teste: roteador $($casa.Media)/$($casa.Oscilacao)/$($casa.Perda) internet $($internet.Media)/$($internet.Oscilacao)/$($internet.Perda)"
    Wait-Liso
}

# ---------------------------------------------------------------------------
# Desfazer
# ---------------------------------------------------------------------------

function Invoke-LisoDesfazer {
    Write-LisoTitulo 'Desfazer alterações'
    if (-not (Test-LisoTemEstado)) {
        Write-Host '   O Liso Connection ainda não mudou nada neste PC.' -ForegroundColor $Cor.Suave
        Wait-Liso; return
    }
    $estado = Get-LisoEstado
    Write-Host '   Vai voltar como era antes do Liso:' -ForegroundColor $Cor.Texto
    if (@($estado.dns.PSObject.Properties).Count) { Write-Host '     · o DNS que você usava' -ForegroundColor $Cor.Suave }
    if (@($estado.placa.PSObject.Properties).Count) { Write-Host '     · a economia de energia da placa de rede (a internet cai por alguns segundos)' -ForegroundColor $Cor.Suave }
    if (@($estado.nagle.PSObject.Properties).Count) { Write-Host '     · o envio de dados em jogos antigos' -ForegroundColor $Cor.Suave }
    if (-not (Confirm-Liso 'Desfazer agora?')) { return }
    Write-Host ''
    $placas = @{}
    foreach ($p in Get-LisoPlacas) { $placas[$p.InterfaceGuid] = $p }

    foreach ($item in $estado.dns.PSObject.Properties) {
        $placa = $placas[$item.Name]
        if (-not $placa) { Write-LisoStatus 'PULADO' "$($item.Value.nome): placa não encontrada" $Cor.Suave; continue }
        try {
            Set-DnsClientServerAddress -InterfaceIndex $placa.ifIndex -ResetServerAddresses -ErrorAction Stop
            $fixos = @(([string]$item.Value.v4 + ',' + [string]$item.Value.v6) -split '[,\s]+' | Where-Object { $_ })
            if ($fixos.Count) { Set-DnsClientServerAddress -InterfaceIndex $placa.ifIndex -ServerAddresses $fixos -ErrorAction Stop }
            Write-LisoStatus 'DESFEITO' "DNS de $($placa.Name)"
        } catch { Write-LisoStatus 'ERRO' "$($placa.Name): $($_.Exception.Message)" $Cor.Erro }
    }
    foreach ($item in $estado.nagle.PSObject.Properties) {
        $caminho = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($item.Name)"
        foreach ($v in @($item.Value.valores)) {
            if ($v.existia) { New-ItemProperty -LiteralPath $caminho -Name $v.nome -Value $v.valor -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null }
            else { Remove-ItemProperty -LiteralPath $caminho -Name $v.nome -ErrorAction SilentlyContinue }
        }
        Write-LisoStatus 'DESFEITO' "Envio de dados em $($item.Value.nome)"
    }
    foreach ($item in $estado.placa.PSObject.Properties) {
        $placa = $placas[$item.Name]
        if (-not $placa) { Write-LisoStatus 'PULADO' "$($item.Value.nome): placa não encontrada" $Cor.Suave; continue }
        try {
            if ($item.Value.desligar -eq 'Enabled') { Set-NetAdapterPowerManagement -Name $placa.Name -AllowComputerToTurnOffDevice Enabled -NoRestart -ErrorAction SilentlyContinue }
            foreach ($a in @($item.Value.avancadas)) {
                Set-NetAdapterAdvancedProperty -Name $placa.Name -RegistryKeyword $a.chave -RegistryValue $a.valor -NoRestart -ErrorAction SilentlyContinue
            }
            Restart-NetAdapter -Name $placa.Name -ErrorAction SilentlyContinue
            Write-LisoStatus 'DESFEITO' "Economia de energia de $($placa.Name)"
        } catch { Write-LisoStatus 'ERRO' "$($placa.Name): $($_.Exception.Message)" $Cor.Erro }
    }
    Clear-DnsClientCache -ErrorAction SilentlyContinue
    Move-Item -LiteralPath $LisoEstadoArq -Destination (Join-Path $LisoPasta ('desfeito-{0:yyyyMMdd-HHmmss}.json' -f (Get-Date))) -Force -ErrorAction SilentlyContinue
    Wait-Liso
}

# ---------------------------------------------------------------------------
# Comunidade e suporte
# ---------------------------------------------------------------------------

function Show-LisoComunidade {
    Write-LisoTitulo 'Comunidade e suporte'
    Write-Host '   [1] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Entrar no Discord do Liso FPS' -ForegroundColor $Cor.Texto
    Write-Host '   [2] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Abrir o site' -ForegroundColor $Cor.Texto
    Write-Host '   [3] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host "Contato por e-mail ($LisoEmail)" -ForegroundColor $Cor.Texto
    Write-Host '   [4] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Abrir a pasta de registros' -ForegroundColor $Cor.Texto
    Write-Host '   [0] ' -ForegroundColor $Cor.Marca -NoNewline; Write-Host 'Voltar' -ForegroundColor $Cor.Texto
    switch (Read-LisoTecla) {
        '1' { Start-Process $LisoDiscord }
        '2' { Start-Process "$LisoSite/conexao" }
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
    $principal = Get-LisoPlacaPrincipal
    $dns = if ($principal) { @(Get-LisoDnsAtual $principal.Indice) | Select-Object -First 1 }
    Write-LisoCampo 'Conexão' (Format-LisoConexao $principal)
    Write-LisoCampo 'DNS' $(if ($dns) { "$(Get-LisoNomeDns $dns) ($dns)" } else { '-' })
    Write-LisoCampo 'Alterações' $(if (Test-LisoTemEstado) { 'feitas pelo Liso (dá para desfazer)' } else { 'nenhuma ainda' }) $Cor.Suave
    Write-Host ''
    Write-LisoLinha
    $itens = @(
        @('1', 'Escolher o DNS mais rápido', 'testa vários no seu PC e troca pelo melhor'),
        @('2', 'Testar minha conexão', 'ping, oscilação e perda de pacotes'),
        @('3', 'Limpar o cache de DNS', 'quando um site ou servidor não abre'),
        @('4', 'Placa de rede no máximo', 'tira o modo de economia da placa'),
        @('5', 'Dados sem espera (jogos antigos)', 'só para jogos que usam TCP'),
        @('6', 'Desfazer alterações', 'volta tudo como era antes'),
        @('7', 'Comunidade e suporte', 'Discord, site e contato')
    )
    foreach ($i in $itens) {
        Write-Host "   [$($i[0])] " -ForegroundColor $Cor.Marca -NoNewline
        Write-Host ('{0,-34}' -f $i[1]) -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $i[2] -ForegroundColor $Cor.Suave
    }
    Write-Host ''
    Write-Host '   [0] ' -ForegroundColor $Cor.Marca -NoNewline
    Write-Host 'Sair' -ForegroundColor $Cor.Texto
    Write-LisoLinha
}

Write-LisoLog "Liso Connection $LisoVersao iniciado."
while ($true) {
    Show-LisoMenu
    switch (Read-LisoTecla) {
        '1' { Invoke-LisoDns }
        '2' { Show-LisoTeste }
        '3' { Invoke-LisoLimparCache }
        '4' { Invoke-LisoPlaca }
        '5' { Invoke-LisoNagle }
        '6' { Invoke-LisoDesfazer }
        '7' { Show-LisoComunidade }
        '0' { Write-LisoLog 'Encerrado pelo usuário.'; Clear-Host; return }
    }
}
