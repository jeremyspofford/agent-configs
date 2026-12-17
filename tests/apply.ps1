# Apply core packages plus a selective subset of catalog skills and sidecars on
# Windows using robocopy and chezmoi import.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$tempBase = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [System.IO.Path]::GetTempPath() }
$work = Join-Path $tempBase ("agent-configs-test-" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $work | Out-Null

function Fail([string]$Message) {
    Write-Error "FAIL: $Message"
    exit 1
}

function Ok([string]$Message) {
    Write-Host "ok: $Message"
}

function Seed-Existing([string]$HomeDir) {
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.gemini\config\sidecars\local-job') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.agents\skills\local-skill') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.agents\rules') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.claude') | Out-Null
    Set-Content -Path (Join-Path $HomeDir '.gemini\config\config.json') -Value '{"remoteControlHostname":"keep-host"}' -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.gemini\config\mcp_config.json') -Value '{"mcpServers":{"local":{"command":"keep"}}}' -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.gemini\settings.json') -Value '{"mcpServers":{"local":{"command":"keep"}}}' -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.gemini\config\sidecars\local-job\sidecar.json') -Value '{"local":true}' -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.agents\skills\local-skill\SKILL.md') -Value "# local skill`n" -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.agents\rules\local-rule.md') -Value "# local rule`n" -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.claude\settings.json') -Value '{"local":true}' -NoNewline
}

function Verify-Home([string]$HomeDir, [string]$Label) {
    $expected = @(
        '.agents\AGENTS.md',
        '.agents\skills\eli5\SKILL.md',
        '.agents\skills\my-writing-style\SKILL.md',
        '.agents\rules\git-safety.md',
        '.gemini\GEMINI.md',
        '.gemini\config\sidecars\monthly-subscription-check\sidecar.json',
        '.claude\CLAUDE.md'
    )
    foreach ($rel in $expected) {
        if (-not (Test-Path -LiteralPath (Join-Path $HomeDir $rel))) {
            Fail "$Label`: missing expected file $rel"
        }
    }
    if (Test-Path -LiteralPath (Join-Path $HomeDir '.agents\skills\tailor-resume')) {
        Fail "$Label`: unselected skill tailor-resume was installed"
    }
    if (Test-Path -LiteralPath (Join-Path $HomeDir '.agents\rules\plain-writing.md')) {
        Fail "$Label`: unselected rule plain-writing was installed"
    }

    if ((Get-Content -Raw (Join-Path $HomeDir '.gemini\config\config.json')) -ne '{"remoteControlHostname":"keep-host"}') {
        Fail "$Label`: unmanaged .gemini/config/config.json was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.gemini\config\mcp_config.json')) -ne '{"mcpServers":{"local":{"command":"keep"}}}') {
        Fail "$Label`: unmanaged .gemini/config/mcp_config.json was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.gemini\settings.json')) -ne '{"mcpServers":{"local":{"command":"keep"}}}') {
        Fail "$Label`: unmanaged .gemini/settings.json was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.gemini\config\sidecars\local-job\sidecar.json')) -ne '{"local":true}') {
        Fail "$Label`: unmanaged local sidecar was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.agents\skills\local-skill\SKILL.md')) -ne "# local skill`n") {
        Fail "$Label`: unmanaged local skill was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.agents\rules\local-rule.md')) -ne "# local rule`n") {
        Fail "$Label`: unmanaged local rule was changed"
    }
    if ((Get-Content -Raw (Join-Path $HomeDir '.claude\settings.json')) -ne '{"local":true}') {
        Fail "$Label`: unmanaged .claude/settings.json was changed"
    }
    Ok "$Label`: selected items applied, unselected omitted, and unmanaged files preserved"
}

try {
    foreach ($root in @('packages', 'catalog')) {
        $badFiles = Get-ChildItem -Path (Join-Path $repo $root) -Recurse -Force |
            Where-Object {
                $_.Name -like '.chezmoi*' -or $_.Name -like '*.tmpl' -or
                $_.Name -like 'dot_*' -or $_.Name -like '.stow*'
            }
        if ($badFiles) {
            Fail ("manager-specific files found in $root/: " + (($badFiles | ForEach-Object FullName) -join ', '))
        }
    }
    Ok "no manager-specific files in packages/ or catalog/"

    $selectedDirs = @(
        (Join-Path $repo 'packages\agents'),
        (Join-Path $repo 'packages\agents-gemini'),
        (Join-Path $repo 'packages\agents-claude'),
        (Join-Path $repo 'catalog\skills\eli5'),
        (Join-Path $repo 'catalog\skills\my-writing-style'),
        (Join-Path $repo 'catalog\rules\git-safety'),
        (Join-Path $repo 'catalog\sidecars\monthly-subscription-check')
    )

    # --- Mode 1: Plain copy (robocopy) ---
    $homeCopy = Join-Path $work 'home-robocopy'
    Seed-Existing $homeCopy
    foreach ($src in $selectedDirs) {
        & robocopy $src $homeCopy /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) {
            Fail "robocopy failed for $src with exit code $LASTEXITCODE"
        }
    }
    foreach ($src in $selectedDirs) {
        & robocopy $src $homeCopy /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
        if (($LASTEXITCODE -ge 4) -or (($LASTEXITCODE -band 1) -ne 0)) {
            Fail "robocopy second apply changed files for $src (exit code $LASTEXITCODE)"
        }
    }
    Ok "robocopy: applies selective catalog cleanly and is idempotent"
    Verify-Home $homeCopy 'robocopy'

    # --- Mode 2: chezmoi import ---
    if (Get-Command chezmoi -ErrorAction SilentlyContinue) {
        $homeChezmoi = Join-Path $work 'home-chezmoi'
        Seed-Existing $homeChezmoi
        $oldHome = $env:HOME
        $oldProfile = $env:USERPROFILE
        $oldXdgConfig = $env:XDG_CONFIG_HOME
        $oldXdgData = $env:XDG_DATA_HOME
        $oldXdgCache = $env:XDG_CACHE_HOME
        try {
            $env:HOME = $homeChezmoi
            $env:USERPROFILE = $homeChezmoi
            $env:XDG_CONFIG_HOME = Join-Path $homeChezmoi '.config'
            $env:XDG_DATA_HOME = Join-Path $homeChezmoi '.local\share'
            $env:XDG_CACHE_HOME = Join-Path $homeChezmoi '.cache'

            & chezmoi init
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi init failed ($LASTEXITCODE)" }

            $idx = 0
            foreach ($src in $selectedDirs) {
                $idx++
                $archive = Join-Path $work "item-$idx.tar"
                & tar -C $src -cf $archive .
                if ($LASTEXITCODE -ne 0) { Fail "tar failed for $src ($LASTEXITCODE)" }
                & chezmoi import --destination $homeChezmoi $archive
                if ($LASTEXITCODE -ne 0) { Fail "chezmoi import failed for $src ($LASTEXITCODE)" }
            }

            & chezmoi apply --force
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi apply failed ($LASTEXITCODE)" }

            & chezmoi verify
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi verify failed ($LASTEXITCODE)" }

            $changes = (& chezmoi apply --verbose | Out-String).Trim()
            if ($LASTEXITCODE -ne 0 -or $changes) {
                Fail "chezmoi second apply changed: $changes"
            }
        } finally {
            $env:HOME = $oldHome
            $env:USERPROFILE = $oldProfile
            $env:XDG_CONFIG_HOME = $oldXdgConfig
            $env:XDG_DATA_HOME = $oldXdgData
            $env:XDG_CACHE_HOME = $oldXdgCache
        }
        Verify-Home $homeChezmoi 'chezmoi'
        Ok "chezmoi import, apply, verify, and second apply clean on Windows"
    } elseif ($env:REQUIRE_CHEZMOI -eq '1') {
        Fail "chezmoi is required (REQUIRE_CHEZMOI=1) but not found on PATH"
    } else {
        Ok "chezmoi: skipped (not installed; set REQUIRE_CHEZMOI=1 to enforce)"
    }
} finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
