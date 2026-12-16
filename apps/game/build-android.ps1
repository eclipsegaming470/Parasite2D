# Godot 4.5.1, JDK 17, Android SDK 36. No release secrets are needed here.
param(
    [ValidateSet('All','APK','AAB')][string]$Format = 'All',
    [string]$Godot = "$env:LOCALAPPDATA\Programs\Godot\Godot_v4.5.1-stable_win64.exe",
    [string]$Jdk = 'C:\Program Files\Java\jdk-17',
    [string]$Sdk = "$env:LOCALAPPDATA\Android\Sdk"
)
$ErrorActionPreference='Stop'
$env:JAVA_HOME=$Jdk
$env:ANDROID_HOME=$Sdk
$env:Path="$Jdk\bin;$Sdk\platform-tools;$env:Path"
$version='4.5.1.stable'
$template="$env:APPDATA\Godot\export_templates\$version\android_source.zip"
foreach ($file in @($Godot,"$Jdk\bin\java.exe","$Sdk\platforms\android-36\android.jar","$Sdk\build-tools\36.0.0\apksigner.bat",$template)){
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
    if ((Get-Content android/.build_version -Raw).Trim() -ne $version){throw 'Check Godot template version'}
    $config="$PSScriptRoot\android\build\config.gradle"
    $text=[IO.File]::ReadAllText($config)
    $text=$text.Replace("androidGradlePlugin: '8.6.1'","androidGradlePlugin: '8.10.1'").Replace("buildTools         : '35.0.0'","buildTools         : '36.0.0'").Replace('compileSdk         : 35','compileSdk         : 36').Replace('targetSdk          : 35','targetSdk          : 36')
    if ($text -notmatch 'compileSdk\s*:\s*36'){throw 'Check Android template compileSdk'}
    [IO.File]::WriteAllText($config,$text,$utf8)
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
        & "$Sdk\build-tools\36.0.0\apksigner.bat" verify releases/PARASITE-test.apk
        if ($LASTEXITCODE){throw 'Invalid test signature'}
    }
    if ($Format -ne 'APK'){
        Invoke-AndroidExport '--export-release' 'Android AAB' 'releases/PARASITE-unsigned.aab'
    }
} finally { Pop-Location }