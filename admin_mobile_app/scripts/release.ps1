param(
    [switch]$CreateGitTag
)

$ErrorActionPreference = "Stop"
$adminRoot = Split-Path -Parent $PSScriptRoot
$repoRoot = Split-Path -Parent $adminRoot
$pubspec = Get-Content (Join-Path $adminRoot "pubspec.yaml") -Raw

if ($pubspec -notmatch 'version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)') {
    throw "Impossible de lire la version dans pubspec.yaml"
}

$version = $Matches[1]
$buildNumber = $Matches[2]
$tag = "taxi-admin-v$version"
$artifactName = "$tag.apk"

Write-Host "=== Admin Release $tag (build +$buildNumber) ===" -ForegroundColor Cyan
Set-Location $adminRoot

$flutter = if (Test-Path "C:\src\flutter\bin\flutter.bat") { "C:\src\flutter\bin\flutter.bat" } else { "flutter" }

& $flutter pub get
& $flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }

& $flutter test
if ($LASTEXITCODE -ne 0) { throw "flutter test failed" }

& $flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }

$srcApk = Join-Path $adminRoot "build\app\outputs\flutter-apk\app-release.apk"
$dstBuildApk = Join-Path $adminRoot "build\app\outputs\flutter-apk\$artifactName"
$releasesDir = Join-Path $adminRoot "releases"
New-Item -ItemType Directory -Force -Path $releasesDir | Out-Null
$dstReleaseApk = Join-Path $releasesDir $artifactName

Copy-Item $srcApk $dstBuildApk -Force
Copy-Item $srcApk $dstReleaseApk -Force

$hash = (Get-FileHash $dstReleaseApk -Algorithm SHA256).Hash
$sizeMb = [math]::Round((Get-Item $dstReleaseApk).Length / 1MB, 2)

Write-Host ""
Write-Host "Artifact ready : $dstReleaseApk ($sizeMb MB)" -ForegroundColor Green
Write-Host "SHA-256        : $hash" -ForegroundColor Green
Write-Host "Release note   : admin_mobile_app/docs/releases/$tag.md" -ForegroundColor Yellow

if ($CreateGitTag) {
    Set-Location $repoRoot
    git tag -a $tag -m "Release $tag (build +$buildNumber) — Android APK ($sizeMb MB)"
    Write-Host "Git tag created: $tag (run 'git push origin $tag' to publish)" -ForegroundColor Green
}
