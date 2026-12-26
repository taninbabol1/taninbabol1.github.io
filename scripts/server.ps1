# Zero-install static HTTP server for p4jb (PS4 Exploit Host by TANIN)
# Runs on built-in Windows PowerShell 5.1+ / PowerShell 7+ without Admin, Node, or Python.

$ErrorActionPreference = 'Stop'

$rootDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\', '/')
$rootPrefix = $rootDir + [System.IO.Path]::DirectorySeparatorChar

$mimeTypes = @{
    '.html'     = 'text/html; charset=utf-8'
    '.htm'      = 'text/html; charset=utf-8'
    '.css'      = 'text/css; charset=utf-8'
    '.js'       = 'application/javascript; charset=utf-8'
    '.mjs'      = 'application/javascript; charset=utf-8'
    '.json'     = 'application/json; charset=utf-8'
    '.manifest' = 'text/cache-manifest; charset=utf-8'
    '.appcache' = 'text/cache-manifest; charset=utf-8'
    '.bin'      = 'application/octet-stream'
    '.elf'      = 'application/octet-stream'
    '.jpg'      = 'image/jpeg'
    '.jpeg'     = 'image/jpeg'
    '.png'      = 'image/png'
    '.gif'      = 'image/gif'
    '.svg'      = 'image/svg+xml'
    '.ico'      = 'image/x-icon'
    '.txt'      = 'text/plain; charset=utf-8'
    '.md'       = 'text/markdown; charset=utf-8'
    '.webm'     = 'video/webm'
    '.mp4'      = 'video/mp4'
    '.ttf'      = 'font/ttf'
    '.woff'     = 'font/woff'
    '.woff2'    = 'font/woff2'
}

$cacheableExts = @('.webm', '.mp4', '.jpg', '.jpeg', '.png', '.gif', '.svg', '.ico', '.bin', '.elf', '.ttf', '.woff', '.woff2')

function Get-LanIps {
    $preferred = @()
    $other = @()
    try {
        $nics = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()
        foreach ($nic in $nics) {
            if ($nic.OperationalStatus -ne [System.Net.NetworkInformation.OperationalStatus]::Up) { continue }
            if ($nic.NetworkInterfaceType -eq [System.Net.NetworkInformation.NetworkInterfaceType]::Loopback) { continue }
            if ($nic.Name -match '(?i)(vEthernet|Docker|VMware|VirtualBox|WSL|Tailscale|WireGuard|Loopback|Tunnel)') { continue }
            foreach ($uni in $nic.GetIPProperties().UnicastAddresses) {
                if ($uni.Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) { continue }
                $ip = $uni.Address.IPAddressToString
                if ($ip -like '127.*' -or $ip -like '169.254.*') { continue }
                if ($ip -like '192.168.*' -or $ip -like '10.*' -or $ip -like '172.20.10.*') {
                    $preferred += $ip
                } else {
                    $other += $ip
                }
            }
        }
    } catch {}
    if ($preferred.Count -gt 0) { return $preferred }
    return $other
}

function Send-Response {
    param(
        [System.Net.Sockets.NetworkStream]$Stream,
        [int]$StatusCode,
        [string]$StatusText,
        [string]$ContentType = 'text/plain; charset=utf-8',
        [string]$CacheControl = 'no-cache',
        [byte[]]$Body = @(),
        [string]$Location = '',
        [bool]$HeadOnly = $false
    )
    $headers = "HTTP/1.1 $StatusCode $StatusText`r`n"
    $headers += "Content-Type: $ContentType`r`n"
    $headers += "Content-Length: $($Body.Length)`r`n"
    $headers += "Cache-Control: $CacheControl`r`n"
    if ($Location -ne '') {
        $headers += "Location: $Location`r`n"
    }
    $headers += "Connection: close`r`n`r`n"
    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headers)
    $Stream.Write($headerBytes, 0, $headerBytes.Length)
    if (-not $HeadOnly -and $Body.Length -gt 0) {
        $Stream.Write($Body, 0, $Body.Length)
    }
}

$explicitPort = if ($env:PORT) { [int]$env:PORT } else { 0 }
$startPort = if ($explicitPort -gt 0) { $explicitPort } else { 8080 }
$maxPort = if ($explicitPort -gt 0) { $explicitPort } else { $startPort + 19 }

$listener = $null
$boundPort = $startPort
for ($p = $startPort; $p -le $maxPort; $p++) {
    try {
        $candidate = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $p)
        $candidate.Start()
        $listener = $candidate
        $boundPort = $p
        break
    } catch {
        if ($p -eq $maxPort) {
            Write-Error "Could not bind to port $startPort..$maxPort"
            exit 1
        }
    }
}

$ips = Get-LanIps
Write-Host ''
Write-Host '=================================================='
Write-Host '  PS4 Exploit Host (TANIN) - Local Server Ready'
Write-Host '  Engine: Built-in Windows PowerShell (No Install)'
Write-Host '=================================================='
Write-Host "  Local:    http://localhost:$boundPort/"
if ($ips.Count -gt 0) {
    foreach ($ip in $ips) {
        Write-Host "  PS4 URL:  http://${ip}:${boundPort}/"
        Write-Host "  g2all:    http://${ip}:${boundPort}/g2all/"
    }
} else {
    Write-Host "  Listening on http://0.0.0.0:$boundPort/ (check your Wi-Fi IP)"
}
Write-Host '=================================================='
Write-Host '  Press Ctrl+C to stop.'
Write-Host ''

try {
    while ($true) {
        if (-not $listener.Pending()) {
            Start-Sleep -Milliseconds 15
            continue
        }
        $client = $listener.AcceptTcpClient()
        try {
            $client.ReceiveTimeout = 5000
            $client.SendTimeout = 10000
            $stream = $client.GetStream()
            $reader = [System.IO.StreamReader]::new($stream, [System.Text.Encoding]::ASCII, $false, 4096, $true)
            $requestLine = $reader.ReadLine()
            if ([string]::IsNullOrWhiteSpace($requestLine)) { continue }

            while ($true) {
                $hdr = $reader.ReadLine()
                if ([string]::IsNullOrEmpty($hdr)) { break }
            }

            $parts = $requestLine.Split(' ')
            if ($parts.Length -lt 2) {
                Send-Response -Stream $stream -StatusCode 400 -StatusText 'Bad Request' -Body ([System.Text.Encoding]::UTF8.GetBytes('Bad Request'))
                continue
            }

            $method = $parts[0].ToUpperInvariant()
            if ($method -ne 'GET' -and $method -ne 'HEAD') {
                Send-Response -Stream $stream -StatusCode 405 -StatusText 'Method Not Allowed' -Body ([System.Text.Encoding]::UTF8.GetBytes('Method Not Allowed'))
                continue
            }
            $headOnly = ($method -eq 'HEAD')

            $rawPath = ($parts[1].Split('?')[0]).Split('#')[0]
            try {
                $decodedPath = [System.Uri]::UnescapeDataString($rawPath)
            } catch {
                Send-Response -Stream $stream -StatusCode 403 -StatusText 'Forbidden' -Body ([System.Text.Encoding]::UTF8.GetBytes('Forbidden')) -HeadOnly $headOnly
                continue
            }
            if ($decodedPath.Contains([char]0)) {
                Send-Response -Stream $stream -StatusCode 403 -StatusText 'Forbidden' -Body ([System.Text.Encoding]::UTF8.GetBytes('Forbidden')) -HeadOnly $headOnly
                continue
            }

            $relPath = $decodedPath.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
            $fullPath = [System.IO.Path]::GetFullPath((Join-Path $rootDir $relPath))
            if ($fullPath -ne $rootDir -and -not $fullPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                Send-Response -Stream $stream -StatusCode 403 -StatusText 'Forbidden' -Body ([System.Text.Encoding]::UTF8.GetBytes('Forbidden')) -HeadOnly $headOnly
                continue
            }

            if (Test-Path -LiteralPath $fullPath -PathType Container) {
                if (-not $decodedPath.EndsWith('/')) {
                    Send-Response -Stream $stream -StatusCode 301 -StatusText 'Moved Permanently' -Location ($decodedPath + '/') -HeadOnly $headOnly
                    continue
                }
                $fullPath = Join-Path $fullPath 'index.html'
            }

            if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
                Send-Response -Stream $stream -StatusCode 404 -StatusText 'Not Found' -Body ([System.Text.Encoding]::UTF8.GetBytes('Not Found')) -HeadOnly $headOnly
                continue
            }

            $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
            $contentType = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { 'application/octet-stream' }
            $cacheControl = if ($cacheableExts -contains $ext) { 'public, max-age=3600' } else { 'no-cache' }
            $bytes = [System.IO.File]::ReadAllBytes($fullPath)
            Send-Response -Stream $stream -StatusCode 200 -StatusText 'OK' -ContentType $contentType -CacheControl $cacheControl -Body $bytes -HeadOnly $headOnly
        } catch {
            # Ignore abrupt client disconnects (common in PS4 WebKit)
        } finally {
            $client.Close()
        }
    }
} finally {
    if ($listener) { $listener.Stop() }
    Write-Host "`nServer stopped."
}
