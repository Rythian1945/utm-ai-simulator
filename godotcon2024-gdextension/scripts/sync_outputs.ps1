param(
    [string]$RemoteHost = "ddizman01@login.uhem.itu.edu.tr",
    [string]$RemotePath = "/truba/home/ddizman01/utm-ai-simulator/runs",
    [string]$LocalPath = "$PSScriptRoot/../runs",
    [int]$IntervalSeconds = 15,
    [switch]$Once,
    [switch]$UseScp
)

# Resolve + create local target
$LocalPath = [System.IO.Path]::GetFullPath($LocalPath)
if (-not (Test-Path -LiteralPath $LocalPath)) {
    New-Item -ItemType Directory -Path $LocalPath | Out-Null
}

if (-not (Get-Command ssh -ErrorAction SilentlyContinue)) {
    throw "OpenSSH client not found. Enable the Windows optional feature or install Git for Windows."
}

function Invoke-RsyncSync {
    param(
        [string]$RemoteHost,
        [string]$RemotePath,
        [string]$LocalPath
    )

    $rsync = Get-Command rsync -ErrorAction SilentlyContinue
    if (-not $rsync) {
        return $false
    }

    $remoteSpec = "$RemoteHost:$RemotePath/"
    $args = @(
        '-az',
        '--info=stats1,progress2',
        '--partial',
        '--delete',
        $remoteSpec,
        $LocalPath
    )

    Write-Host "[sync] rsync $remoteSpec -> $LocalPath" -ForegroundColor Cyan
    $process = Start-Process -FilePath $rsync.Source -ArgumentList $args -NoNewWindow -PassThru -Wait
    if ($process.ExitCode -ne 0) {
        throw "rsync exited with code $($process.ExitCode)"
    }

    return $true
}

function Invoke-ScpSync {
    param(
        [string]$RemoteHost,
        [string]$RemotePath,
        [string]$LocalPath
    )

    $scp = Get-Command scp -ErrorAction SilentlyContinue
    if (-not $scp) {
        throw "scp not found. Install OpenSSH (Windows Optional Feature) or Git for Windows."
    }

    $remoteSpec = "$RemoteHost:$RemotePath"
    $args = @('-r', $remoteSpec, $LocalPath)
    Write-Host "[sync] scp $remoteSpec -> $LocalPath" -ForegroundColor Yellow
    $process = Start-Process -FilePath $scp.Source -ArgumentList $args -NoNewWindow -PassThru -Wait
    if ($process.ExitCode -ne 0) {
        throw "scp exited with code $($process.ExitCode)"
    }
}

function Invoke-SyncOnce {
    if (-not $UseScp) {
        $didRsync = Invoke-RsyncSync -RemoteHost $RemoteHost -RemotePath $RemotePath -LocalPath $LocalPath
        if ($didRsync) { return }
        Write-Warning "rsync not available; falling back to scp (will re-copy entire tree each time)."
    }

    Invoke-ScpSync -RemoteHost $RemoteHost -RemotePath $RemotePath -LocalPath $LocalPath
}

while ($true) {
    try {
        Invoke-SyncOnce
    }
    catch {
        Write-Warning $_
    }

    if ($Once) { break }
    Start-Sleep -Seconds $IntervalSeconds
}
