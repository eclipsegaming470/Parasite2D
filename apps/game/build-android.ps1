# Godot 4.8, JDK 17, Android SDK 36 (ver docs/stack.md). Sin secretos de publicación.
# Rutas: parámetros o variables GODOT_PATH, JAVA17_HOME, ANDROID_HOME; por defecto D:\tools.
param(
    [ValidateSet('All','APK','AAB')][string]$Format = 'All',
    [string]$Godot = $(if ($env:GODOT_PATH) { $env:GODOT_PATH } else { 'D:\tools\godot\4.8\Godot_v4.8-stable_win64.exe' }),
    [string]$Jdk = $(if ($env:JAVA17_HOME) { $env:JAVA17_HOME } else { 'D:\tools\jdk-17' }),
    [string]$Sdk = $(if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { 'D:\tools\android-sdk' })
)
$ErrorActionPreference='Stop'
$env:JAVA_HOME=$Jdk
$env:ANDROID_HOME=$Sdk
$env:Path="$Jdk\bin;$Sdk\platform-tools;$env:Path"
$version='4.8.stable'
# Godot portable (archivo _sc_) guarda las plantillas junto al ejecutable.
$data=Join-Path (Split-Path $Godot) 'editor_data'
if (!(Test-Path (Join-Path (Split-Path $Godot) '_sc_'))) { $data="$env:APPDATA\Godot" }
$template=Join-Path $data "export_templates\$version\android_source.zip"
foreach ($file in @($Godot,"$Jdk\bin\java.exe","$Sdk\platforms\android-36\android.jar","$Sdk\build-tools\36.1.0\apksigner.bat",$template)){
    if (!(Test-Path -LiteralPath $file)){ throw "Missing $file" }
}
Push-Location $PSScriptRoot
try {
    $utf8=[Text.UTF8Encoding]::new($false)
    if (!(Test-Path android/build)){
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($template,"$PSScriptRoot\android\build")
        [IO.File]::WriteAllText("$PSScriptRoot\android\.build_version",$version,$utf8)
        New-Item -ItemType File -Force android/build/.gdignore | Out-Null
    }
    if ((Get-Content android/.build_version -Raw).Trim() -ne $version){throw 'Borra android/build: la plantilla es de otra versión de Godot'}
    New-Item -ItemType Directory -Force releases | Out-Null
    New-Item -ItemType File -Force releases/.gdignore | Out-Null
    function Invoke-AndroidExport([string]$kind,[string]$preset,[string]$output) {
        $build=Start-Process -FilePath $Godot -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru -ArgumentList @('--headless',$kind,('"{0}"' -f $preset),$output)
        $build.WaitForExit()
        if ($build.ExitCode -ne 0 -or !(Test-Path $output)){ throw "Error building $preset" }
        Get-Item $output
    }
    if ($Format -ne 'AAB'){
        Invoke-AndroidExport '--export-debug' 'Android APK' 'releases/PARASITE-test.apk'
        & "$Sdk\build-tools\36.1.0\apksigner.bat" verify releases/PARASITE-test.apk
        if ($LASTEXITCODE){throw 'Invalid test signature'}
    }
    if ($Format -ne 'APK'){
        Invoke-AndroidExport '--export-release' 'Android AAB' 'releases/PARASITE-unsigned.aab'
    }
} finally { Pop-Location }