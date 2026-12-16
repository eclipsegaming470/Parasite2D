# Recrea los symlinks relativos .claude/skills/<skill> -> ../../.agents/skills/<skill>
# Requiere Modo desarrollador de Windows o una consola con privilegios de administrador.
# Recomendado: git config core.symlinks true
# Se usa mklink porque el destino relativo se resuelve desde la ubicacion del enlace.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$linksDir = Join-Path $root '.claude\skills'
New-Item -ItemType Directory -Force -Path $linksDir | Out-Null
$linksRoot = [IO.Path]::GetFullPath($linksDir) + [IO.Path]::DirectorySeparatorChar
Get-ChildItem -Directory (Join-Path $root '.agents\skills') | ForEach-Object {
    $link = Join-Path $linksDir $_.Name
    $target = "../../.agents/skills/$($_.Name)"
    $windowsTarget = $target.Replace('/', '\')
    if (-not ([IO.Path]::GetFullPath($link).StartsWith($linksRoot, [StringComparison]::OrdinalIgnoreCase))) {
        throw "Link fuera del workspace: $link"
    }
    $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
    if ($existing -and ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        if ($existing.LinkType -eq 'SymbolicLink' -and (($existing.Target -replace '\\', '/') -eq $target)) {
            Write-Host "already linked $($_.Name)"
            return
        }
        throw "Enlace existente distinto al esperado: $link"
    }
    if ($existing -and ($existing.PSIsContainer -or ([IO.File]::ReadAllText($link).Trim() -ne $target))) {
        throw "No se reemplaza contenido ajeno: $link"
    }

    # Comprobar permisos antes de eliminar un placeholder de Git.
    $probe = "$link.probe-$([Guid]::NewGuid().ToString('N'))"
    cmd /c mklink /D "$probe" "$windowsTarget" | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "mklink failed for $($_.Name); placeholder conservado. Activa Modo desarrollador o ejecuta como administrador."
    }
    # Delete sin recursion elimina solo el enlace de prueba, nunca el destino.
    [IO.Directory]::Delete($probe)
    if ($existing) { Remove-Item -LiteralPath $link }
    cmd /c mklink /D "$link" "$windowsTarget" | Out-Null
    if ($LASTEXITCODE -ne 0) {
        if ($existing) { [IO.File]::WriteAllText($link, $target) }
        throw "mklink failed for $($_.Name); placeholder restaurado."
    }
    Write-Host "linked $($_.Name)"
}
if (Test-Path (Join-Path $root ".git")) { git -C "$root" config core.symlinks true }
