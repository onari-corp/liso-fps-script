<#
    Liso FPS · Diagnóstico do PC
    https://lisofps.com.br/assistente/

    Este arquivo SÓ LÊ informações do seu PC (Windows, processador, placa de vídeo,
    memória, monitor e plano de energia) e salva um relatório na Área de Trabalho
    para você enviar ao Assistente Liso. Ele não muda nenhuma configuração, não
    precisa de administrador e não envia nada pela internet.
    Código aberto: https://github.com/onari-corp/liso-fps-script
#>

$LisoVersao = '0.1.0'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
try { $Host.UI.RawUI.WindowTitle = 'Liso FPS · Diagnóstico do PC' } catch { }

$Cor = @{
    Marca  = 'Cyan'
    Texto  = 'White'
    Suave  = 'DarkGray'
    Ok     = 'Green'
    Aviso  = 'Yellow'
    Erro   = 'Red'
    Info   = 'Cyan'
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

function Write-LisoSecao([string]$Titulo) {
    Write-Host ''
    Write-Host "   $Titulo" -ForegroundColor $Cor.Marca
    Write-LisoLinha
}

function Write-LisoLinhaDiag([string]$Nome, [string]$Valor) {
    Write-Host ('   {0,-18}' -f $Nome) -ForegroundColor $Cor.Suave -NoNewline
    Write-Host $Valor -ForegroundColor $Cor.Texto
}

try { Clear-Host } catch { }
Show-LisoLogo
Write-Host '   Diagnóstico do PC' -ForegroundColor $Cor.Texto
Write-LisoLinha
Write-Host '   Só leitura: nada é alterado no seu Windows.' -ForegroundColor $Cor.Suave
Write-Host '   Lendo as informações do PC, aguarde alguns segundos...' -ForegroundColor $Cor.Suave

$sistema = Get-LisoSistema
$tipo = if (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue) { 'Notebook' } else { 'Computador de mesa' }
$disco = ''
try {
    $c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction Stop
    $disco = "$([math]::Round($c.FreeSpace / 1GB)) GB livres de $([math]::Round($c.Size / 1GB)) GB"
} catch { }
$checagens = @(Get-LisoChecagens)

Write-LisoSecao 'SEU PC'
Write-LisoLinhaDiag 'Tipo' $tipo
Write-LisoLinhaDiag 'Windows' $sistema.Windows
Write-LisoLinhaDiag 'Processador' $sistema.Processador
foreach ($placa in $sistema.Placas) { Write-LisoLinhaDiag 'Placa de vídeo' $placa }
Write-LisoLinhaDiag 'Memória RAM' $sistema.Memoria
if ($sistema.Energia) { Write-LisoLinhaDiag 'Plano de energia' $sistema.Energia }
if ($disco) { Write-LisoLinhaDiag 'Disco do sistema' $disco }

if ($checagens.Count) {
    Write-LisoSecao 'VERIFICAÇÕES'
    foreach ($ch in $checagens) {
        Write-Host '   ' -NoNewline
        if ($ch.Ok) { Write-Host ' OK ' -ForegroundColor $Cor.Ok -NoNewline } else { Write-Host ' !! ' -ForegroundColor $Cor.Aviso -NoNewline }
        Write-Host (' {0,-18}' -f $ch.Nome) -ForegroundColor $Cor.Texto -NoNewline
        Write-Host $ch.Detalhe -ForegroundColor $Cor.Suave
        if ($ch.Dica) { Write-Host "        $($ch.Dica)" -ForegroundColor $Cor.Aviso }
    }
}

$texto = @(
    "Liso FPS $LisoVersao - diagnóstico de $(Get-Date -Format 'dd/MM/yyyy HH:mm')"
    'Perfil: nenhum (só diagnóstico)'
    "Tipo: $tipo"
    "Windows: $($sistema.Windows)"
    "Processador: $($sistema.Processador)"
    "Vídeo: $($sistema.Placas -join '; ')"
    "Memória: $($sistema.Memoria)"
    "Energia: $($sistema.Energia)"
    "Disco do sistema: $disco"
    "PowerShell: $($PSVersionTable.PSVersion)"
    ''
    'Verificações:'
    ($checagens | ForEach-Object { "[$(if ($_.Ok) { 'OK' } else { '!!' })] $($_.Nome): $($_.Detalhe) $($_.Dica)" })
) -join [Environment]::NewLine

Write-LisoSecao 'RELATÓRIO'
try {
    $relatorio = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Liso-FPS-diagnostico.txt'
    Set-Content -LiteralPath $relatorio -Value $texto -Encoding UTF8 -ErrorAction Stop
    Write-Host '   OK ' -ForegroundColor $Cor.Ok -NoNewline
    Write-Host 'Salvo na Área de Trabalho: ' -ForegroundColor $Cor.Texto -NoNewline
    Write-Host 'Liso-FPS-diagnostico.txt' -ForegroundColor $Cor.Marca
} catch {
    Write-Host '   !! ' -ForegroundColor $Cor.Aviso -NoNewline
    Write-Host 'Não foi possível salvar o arquivo na Área de Trabalho.' -ForegroundColor $Cor.Texto
}
try {
    Set-Clipboard -Value $texto -ErrorAction Stop
    Write-Host '   OK ' -ForegroundColor $Cor.Ok -NoNewline
    Write-Host 'Também copiado. No site, é só colar (Ctrl + V).' -ForegroundColor $Cor.Texto
} catch { }
Write-Host ''
Write-Host '   Próximo passo: volte ao Assistente Liso e envie o arquivo.' -ForegroundColor $Cor.Marca
Write-Host ''
try { Read-Host '   Aperte Enter para fechar' | Out-Null } catch { }
