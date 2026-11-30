param(
    [string]$Device = 'emulator-5554',
    [string]$Avd = 'Flutter_API_36',
    [int]$TimeoutSeconds = 180
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$sdk = $env:ANDROID_SDK_ROOT
$properties = Join-Path $projectRoot 'android/local.properties'
if (Test-Path -LiteralPath $properties) {
    $sdkLine = Get-Content -LiteralPath $properties | Where-Object { $_ -match '^sdk\.dir=' } | Select-Object -First 1
    if ($sdkLine) { $sdk = ($sdkLine -replace '^sdk\.dir=', '').Replace('\\', '\').Replace('\:', ':') }
}
if (-not $sdk) { $sdk = $env:ANDROID_HOME }
if (-not $sdk) { throw 'Android SDK not configured in android/local.properties or ANDROID_SDK_ROOT.' }
$adb = Join-Path $sdk 'platform-tools/adb.exe'
$emulator = Join-Path $sdk 'emulator/emulator.exe'
if (-not (Test-Path -LiteralPath $adb)) { throw "ADB missing: $adb" }
& $adb start-server
if ($LASTEXITCODE -ne 0) { throw 'Could not start ADB.' }
$devices = & $adb devices
if ($Device -match '^emulator-(\d+)$') {
    $port = [int]$Matches[1]
    if (-not ($devices | Where-Object { $_ -match ('^' + [regex]::Escape($Device) + '\s') })) {
        if (-not (Test-Path -LiteralPath $emulator)) { throw "Android Emulator missing: $emulator" }
        $avds = & $emulator -list-avds
        if ($avds -notcontains $Avd) { throw "AVD '$Avd' is unavailable. Available: $($avds -join ', ')" }
        Write-Host "Starting $Avd on $Device..."
        # Detached from the terminal; closing a Flutter run does not close Android.
        # Cold boot avoids restoring a broken Quick Boot snapshot. User data is retained.
        Start-Process -FilePath $emulator -ArgumentList @('-avd', $Avd, '-port', $port, '-no-snapshot-load') -WindowStyle Normal | Out-Null
    }
}
Write-Host "Waiting for Android and Package Manager on $Device..."
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
do {
    $devices = & $adb devices
    if ($devices | Where-Object { $_ -match ('^' + [regex]::Escape($Device) + '\s+device\s*$') }) {
        $boot = & $adb -s $Device shell getprop sys.boot_completed 2>$null
        if ($LASTEXITCODE -eq 0 -and "$boot".Trim() -eq '1') {
            $package = & $adb -s $Device shell pm path android 2>$null
            if ($LASTEXITCODE -eq 0 -and "$package" -match 'package:') {
                Write-Host "Android ready: $Device"
                return
            }
        }
    }
    Start-Sleep -Seconds 2
} while ((Get-Date) -lt $deadline)
throw "Android did not become ready within $TimeoutSeconds seconds. No device data was erased. Check flutter devices and the emulator window."
