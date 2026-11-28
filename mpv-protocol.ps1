param([string]$url)

$configPath = Join-Path $PSScriptRoot "config.toml"
if (-not (Test-Path $configPath)) { exit 1 }

$mpvPath = $null
$extraArgs = ""
$whitelist = @()
$inWhitelist = $false

foreach ($rawLine in Get-Content $configPath) {
    # Strip inline comments outside quotes and trim whitespace
    $line = ($rawLine -replace '(?m)#.*$', '').Trim()
    if (-not $line) { continue }

    if ($line -match '^mpv\s*=\s*["''](.+?)["'']') {
        $mpvPath = $matches[1] -replace '\\\\', '\'
    }
    elseif ($line -match '^args\s*=\s*["''](.+?)["'']') {
        $extraArgs = $matches[1]
    }
    elseif ($line -match '^whitelist\s*=\s*\[(.*)$') {
        $rest = $matches[1]
        if ($rest -match '^(.*?)\]') {
            # Single-line array: whitelist = ["a", "b"]
            foreach ($m in [regex]::Matches($matches[1], '["''](.+?)["'']')) {
                $whitelist += $m.Groups[1].Value
            }
        } else {
            # Start of multi-line array
            $inWhitelist = $true
            foreach ($m in [regex]::Matches($rest, '["''](.+?)["'']')) {
                $whitelist += $m.Groups[1].Value
            }
        }
    }
    elseif ($inWhitelist) {
        if ($line -match '^(.*?)\]') {
            foreach ($m in [regex]::Matches($matches[1], '["''](.+?)["'']')) {
                $whitelist += $m.Groups[1].Value
            }
            $inWhitelist = $false
        } else {
            foreach ($m in [regex]::Matches($line, '["''](.+?)["'']')) {
                $whitelist += $m.Groups[1].Value
            }
        }
    }
}

if (-not $mpvPath -or -not (Test-Path $mpvPath)) { exit 1 }

# Strip "simple-mpv-protocol://" and fix browser colon stripping (http// -> http://)
$cleanUrl = ($url -replace '^simple-mpv-protocol://', '') -replace '^(https?)//', '$1://'

# Enforce whitelist if at least one entry is configured
if ($whitelist.Count -gt 0) {
    $isAllowed = $false
    foreach ($allowedPrefix in $whitelist) {
        if ($cleanUrl.StartsWith($allowedPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            $isAllowed = $true
            break
        }
    }
    if (-not $isAllowed) { exit 1 }
}

if ($extraArgs) {
    Start-Process -FilePath $mpvPath -ArgumentList "$extraArgs `"$cleanUrl`"" } else { Start-Process -FilePath $mpvPath -ArgumentList "`"$cleanUrl`""
}