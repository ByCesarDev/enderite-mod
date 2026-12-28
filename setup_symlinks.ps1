$localMojang = "C:\Users\Usuario\AppData\Roaming\levilauncher.exe\versions\Mi instancia 1.26.71.01\Minecraft Bedrock\Users\Shared\games\com.mojang"

$comMojangPaths = @()
if (Test-Path $localMojang) { $comMojangPaths += $localMojang }

if ($comMojangPaths.Count -eq 0) {
    Write-Error "No com.mojang folder found in Roaming or LocalAppData!"
    exit 1
}

$repo = $PSScriptRoot

function Ensure-Link {
    param(
        [string]$Label,
        [string]$TargetPath,
        [string]$SourcePath
    )

    $parentDir = Split-Path -Path $TargetPath -Parent
    if (-not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    if (Test-Path $TargetPath) {
        $item = Get-Item $TargetPath -Force
        $isLink = [bool]$item.LinkType
        $currentTarget = if ($item.Target) { ($item.Target | Select-Object -First 1) } else { "" }

        if ($isLink -and ($currentTarget -ieq $SourcePath)) {
            Write-Host "  $Label link already points to repo: $TargetPath -> $SourcePath" -ForegroundColor Yellow
            return
        }

        Write-Host "  Replacing existing $Label folder/link at: $TargetPath" -ForegroundColor DarkYellow
        if ($isLink) {
            cmd /c rmdir "$TargetPath" | Out-Null
        } else {
            Remove-Item -Path $TargetPath -Recurse -Force
        }
    }

    try {
        New-Item -ItemType SymbolicLink -Path $TargetPath -Value $SourcePath -ErrorAction Stop | Out-Null
        Write-Host "  Created $Label SymbolicLink: $TargetPath -> $SourcePath" -ForegroundColor Green
    } catch {
        New-Item -ItemType Junction -Path $TargetPath -Value $SourcePath | Out-Null
        Write-Host "  Created $Label Junction: $TargetPath -> $SourcePath" -ForegroundColor Green
    }
}

foreach ($comMojang in $comMojangPaths) {
    Write-Host "Creating links in: $comMojang" -ForegroundColor Cyan

    Ensure-Link -Label "Behavior Pack" `
        -TargetPath (Join-Path $comMojang "development_behavior_packs\Enderite Mod BP") `
        -SourcePath (Join-Path $repo "Enderite Mod BP")

    Ensure-Link -Label "Resource Pack" `
        -TargetPath (Join-Path $comMojang "development_resource_packs\Enderite Mod RP") `
        -SourcePath (Join-Path $repo "Enderite Mod RP")
}
