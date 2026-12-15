# SPDX-License-Identifier: GPL-3.0-or-later
# Run with PowerShell 7 on Windows x64. Uses a fresh C:\k; does not delete existing data.
[CmdletBinding()]
param(
    [ValidatePattern('^6\.[0-9]{1,3}\.[0-9]{1,3}$')][string]$Version = '6.0.5',
    [ValidateRange(1,64)][int]$Jobs = 4,
    [switch]$NoCache,
    [switch]$Publish,
    [ValidatePattern('^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$')][string]$Repository = 'mikeprass/krita-noavx'
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if (!$IsWindows -or $PSVersionTable.PSVersion.Major -lt 7) { throw 'PowerShell 7 on Windows is required' }
foreach ($tool in 'git','python','7z','cmd.exe') { Get-Command $tool -ErrorAction Stop | Out-Null }
if ($Publish) {
    Get-Command gh -ErrorAction Stop | Out-Null
    gh auth status
    gh repo view $Repository --json defaultBranchRef | Out-Null
}
$projectRevision = 'standalone script'
if (Test-Path "$PSScriptRoot\.git") { $projectRevision = git -C $PSScriptRoot rev-parse HEAD }
if ($env:GITHUB_SHA) { $projectRevision = $env:GITHUB_SHA }
python -c "import sys,struct; assert sys.version_info[:2]==(3,13) and struct.calcsize('P')==8, 'Python 3.13 x64 required'"
if (Test-Path C:\k) { throw 'C:\k already exists. Move it aside before running; it will not be deleted.' }
$env:KRITA_VERSION = $Version
$env:KRITA_JOBS = "$Jobs"
$env:KRITA_CACHE_ARGS = ''
$env:KRITA_CACHE_DIR = ''
function Invoke-Batch([string]$Name,[string]$Body) {
    $file = "C:\k\$Name.cmd"
    Set-Content -LiteralPath $file -Value ("@echo off"+[Environment]::NewLine+$Body) -Encoding ascii
    & cmd.exe /d /c $file
    if ($LASTEXITCODE -ne 0) { throw "$Name failed: $LASTEXITCODE" }
}
Push-Location
try {
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
New-Item -ItemType Directory C:\k | Out-Null
Set-Location C:\k
git clone --depth 1 --branch "v$Version" https://github.com/KDE/krita.git
git clone --depth 1 --branch transition.now/qt6 https://invent.kde.org/packaging/krita-deps-management.git
git clone --depth 1 https://invent.kde.org/packaging/krita-ci-utilities.git krita-deps-management/ci-utilities
Invoke-WebRequest https://github.com/mstorsjo/llvm-mingw/releases/download/20251118/llvm-mingw-20251118-ucrt-x86_64.zip -OutFile llvm.zip
7z x llvm.zip -y
Rename-Item llvm-mingw-20251118-ucrt-x86_64 llvm
python -m venv PythonEnv
.\PythonEnv\Scripts\python.exe -m pip install -r krita-deps-management/requirements.txt -r krita-deps-management/ci-utilities/requirements-windows.txt
.\PythonEnv\Scripts\python.exe -m pip install 'cmake==3.31.10' ninja

if (!$NoCache) {
    $ccacheRelease = '4.14.4'
    $zip = "C:\k\ccache-tool.zip"
    Invoke-WebRequest "https://github.com/ccache/ccache/releases/download/v$ccacheRelease/ccache-$ccacheRelease-windows-x86_64.zip" -OutFile $zip
    if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne 'e3084bd3660319dd27d561edb95e33a926b11ca1617985ea50ed8a2ec24fe80e') { throw 'ccache SHA256 mismatch' }
    Expand-Archive -LiteralPath $zip -DestinationPath C:\k\ccache-tool
    $exe = Get-ChildItem C:\k\ccache-tool -Recurse -File -Filter ccache.exe | Select-Object -First 1
    if (!$exe) { throw 'ccache executable not found' }
    $env:CCACHE_DIR = 'C:\krita-ccache'
    $env:KRITA_CACHE_DIR = $env:CCACHE_DIR
    $env:PATH = "$($exe.DirectoryName);$env:PATH"
    $env:CCACHE_MAXSIZE = '2G'
    $env:CCACHE_COMPILERCHECK = 'content'
    $env:KRITA_CACHE_ARGS = "-DCMAKE_C_COMPILER_LAUNCHER=$($exe.FullName.Replace('\','/')) -DCMAKE_CXX_COMPILER_LAUNCHER=$($exe.FullName.Replace('\','/'))"
    & $exe.FullName --version
    & $exe.FullName --zero-stats
}
Set-Location C:\k\krita
$p = 'CMakeLists.txt'
$s = Get-Content $p -Raw
$old = 'ONLY SSE2 SSSE3 SSE4_1 AVX AVX2+FMA'
if (!$s.Contains($old)) { throw 'Expected CMake architecture list not found' }
$s.Replace($old,'ONLY SSE2 SSSE3 SSE4_1') | Set-Content $p -Encoding utf8 -NoNewline
$p = 'libs/multiarch/KoMultiArchBuildSupport.h'
$s = Get-Content $p -Raw
$pattern = '(?s)if \(!disableAVXOptimizations &&\s*xsimd::available_architectures\(\)\.fma3_avx2\).*?\} else if \(xsimd::available_architectures\(\)\.sse4_1\)'
if ([regex]::Matches($s,$pattern).Count -ne 1) { throw 'Expected dispatch block not found' }
[regex]::Replace($s,$pattern,'if (xsimd::available_architectures().sse4_1)') | Set-Content $p -Encoding utf8 -NoNewline
git diff --check
git diff --output=C:/k/noavx.patch
Get-Content C:\k\noavx.patch
$PSNativeCommandUseErrorActionPreference = $true
Set-Location C:\k
.\PythonEnv\Scripts\python.exe krita-deps-management/tools/setup-env.py --full-krita-env --branch transition.now/qt6 -v PythonEnv -p C:\k\llvm\bin -p C:\k\llvm\x86_64-w64-mingw32\bin -p C:\k\PythonEnv\Scripts | Tee-Object -FilePath C:\k\dependency-setup.log
if (!(Test-Path env.bat)) { throw 'Missing generated environment' }

# Preserve upstream source, modifications and dependency recipes for this build.
$sourceDir = "C:\k\source"
New-Item -ItemType Directory -Path $sourceDir | Out-Null
$kritaCommit = git -C C:\k\krita rev-parse HEAD
$depsCommit = git -C C:\k\krita-deps-management rev-parse HEAD
$ciCommit = git -C C:\k\krita-deps-management\ci-utilities rev-parse HEAD
@("Krita: $kritaCommit","Dependency recipes: $depsCommit","CI utilities: $ciCommit","LLVM-MinGW: 20251118 UCRT x64","Python: $(python --version)","Build script revision: $projectRevision","Build script SHA256: $((Get-FileHash -Algorithm SHA256 $PSCommandPath).Hash)") | Set-Content "$sourceDir\provenance.txt" -Encoding utf8
Copy-Item C:\k\noavx.patch $sourceDir
Copy-Item $PSCommandPath "$sourceDir\build.ps1"
foreach ($f in '.kde-ci.yml','branch-corrected-deps.yml') {
    if (Test-Path "C:\k\$f") { Copy-Item "C:\k\$f" $sourceDir }
}
git -C C:\k\krita add -u
$tree = git -C C:\k\krita write-tree
git -C C:\k\krita archive --format=zip --prefix=krita/ "--output=$sourceDir\krita-source.zip" $tree
git -C C:\k\krita-deps-management archive --format=zip --prefix=krita-deps-management/ "--output=$sourceDir\dependency-recipes.zip" HEAD
git -C C:\k\krita-deps-management\ci-utilities archive --format=zip --prefix=ci-utilities/ "--output=$sourceDir\ci-utilities.zip" HEAD

# Capture the dependency recipe revisions actually selected by the KDE setup tool.
$packages = @(Get-Content C:\k\dependency-setup.log | ForEach-Object {
    if ($_ -match '##\s+(ext_[\w-]+)\s+-\s+([^ ]+)\s+\(([0-9a-f]{40})\)') {
        [pscustomobject]@{ Package = $Matches[1]; Ref = $Matches[2]; Revision = $Matches[3] }
    }
})
if (!$packages.Count) { throw 'No dependency package revisions found in setup log' }
@("package"+[char]9+"ref"+[char]9+"revision"; $packages | ForEach-Object {
    "$($_.Package)$([char]9)$($_.Ref)$([char]9)$($_.Revision)"
}) | Set-Content "$sourceDir\dependency-revisions.tsv" -Encoding utf8
foreach ($revision in ($packages.Revision | Sort-Object -Unique)) {
    git -C C:\k\krita-deps-management fetch --no-tags --depth 1 origin $revision
    git -C C:\k\krita-deps-management archive --format=zip --prefix=krita-deps-management/ "--output=$sourceDir\dependency-recipes-$revision.zip" $revision
}

Invoke-Batch 'configure-build' @'
cd /d C:\k
call env.bat
if errorlevel 1 exit /b 1
if defined KRITA_CACHE_DIR set CCACHE_DIR=%KRITA_CACHE_DIR%
set PATH=C:\k\llvm\bin;C:\k\PythonEnv\Scripts;%PATH%
set PYTHONPATH=C:\k\_install\lib\site-packages;C:\k\PythonEnv\Lib\site-packages;%PYTHONPATH%
C:\k\PythonEnv\Scripts\python.exe C:\k\krita\cmake\modules\FindSIP.py
if errorlevel 1 exit /b 1
cmake -S C:\k\krita -B C:\k\b -G Ninja -DCMAKE_INSTALL_PREFIX=C:/k/_install -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=C:/k/_install -DPython_EXECUTABLE=C:/k/PythonEnv/Scripts/python.exe -DCMAKE_C_COMPILER=C:/k/llvm/bin/clang.exe -DCMAKE_CXX_COMPILER=C:/k/llvm/bin/clang++.exe -DBUILD_WITH_QT6=ON -DALLOW_UNSTABLE=QT6 -DBUILD_TESTING=OFF -DINSTALL_BENCHMARKS=OFF -DKRITA_ENABLE_PCH=OFF -DHIDE_SAFE_ASSERTS=ON -DCMAKE_EXPORT_COMPILE_COMMANDS=ON %KRITA_CACHE_ARGS%
if errorlevel 1 exit /b 1
C:\k\PythonEnv\Scripts\python.exe -c "import json,re; c=json.load(open(r'C:\k\b\compile_commands.json',encoding='utf-8')); bad=[x['file'] for x in c if re.search(r'(?<!\S)-(?:mavx\S*|mfma\S*|march=native)(?=\s|$)',x.get('command',''))]; print('Unexpected AVX compiler flags:',bad); assert not bad"
if errorlevel 1 exit /b 1
ninja -C C:\k\b -t targets all | findstr /i /c:"kritapykrita" >nul
if errorlevel 1 (echo ERROR: Python plugin target missing & exit /b 1)
ninja -C C:\k\b -t targets all | findstr /i /c:"python_module_PyKrita" >nul
if errorlevel 1 (echo ERROR: Python bindings target missing & exit /b 1)
cmake --build C:\k\b --parallel %KRITA_JOBS% --target install
if errorlevel 1 exit /b 1
'@
$root = 'C:\k\_install'
$plugin = Get-ChildItem $root -Recurse -File -Filter '*kritapykrita.dll'
$bindings = Get-ChildItem "$root\lib\krita-python-libs\PyKrita" -File -Filter '*.pyd'
if (!$plugin -or !$bindings) { throw 'Python plugin or bindings were not installed' }
$plugin.FullName
$bindings.FullName

if (!$NoCache) { & $exe.FullName --show-stats }
Invoke-Batch 'package' @'
cd /d C:\k
call env.bat
if errorlevel 1 exit /b 1
set MINGW_BIN_DIR=C:\k\llvm\bin
set CC=C:\k\llvm\bin\clang.exe
set KRITACI_SKIP_SPLIT_DEBUG=True
set KRITACI_SKIP_DEBUG_PACKAGE=True
C:\k\PythonEnv\Scripts\python.exe krita\packaging\windows\package-complete.py --no-interactive --package-name krita-%KRITA_VERSION%-noavx --src-dir C:\k\krita --deps-install-dir C:\k\_install --krita-install-dir C:\k\_install
if errorlevel 1 exit /b 1
'@

$archive = "C:\k\krita-$Version-noavx.zip"
if (!(Test-Path $archive)) { throw 'Portable ZIP missing' }
# Check the actual packaged files, not just the install tree.
$entries = & 7z l -ba $archive
if (!($entries -match 'kritapykrita\.dll$') -or !($entries -match 'PyKrita[/\\]krita\.pyd$')) {
    throw 'Packaged Python plugin or bindings missing'
}
$hash = (Get-FileHash -Algorithm SHA256 $archive).Hash.ToLowerInvariant()
"$hash  krita-$Version-noavx.zip" | Set-Content "$archive.sha256" -Encoding ascii
Write-Host "Portable archive: $archive"
# Always prepare the corresponding source and the complete release checksum list.
$sourceArchive = "C:\k\krita-$Version-noavx-source.zip"
Push-Location $sourceDir
try { 7z a -tzip $sourceArchive '.\*' } finally { Pop-Location }
$checksums = 'C:\k\SHA256SUMS.txt'
@($archive,$sourceArchive) | ForEach-Object {
    "$((Get-FileHash -Algorithm SHA256 $_).Hash.ToLowerInvariant())  $(Split-Path $_ -Leaf)"
} | Set-Content $checksums -Encoding ascii
if ($Publish) {
    $tag = "v$Version-noavx"
    $defaultBranch = gh repo view $Repository --json defaultBranchRef --jq '.defaultBranchRef.name'
    $notes = 'C:\k\RELEASE-NOTES.md'
    @"
Unofficial Windows x64 portable build of Krita $Version without AVX/AVX2/FMA dispatch variants in Krita itself.
Local compilation and packaging succeeded; runtime testing on a non-AVX CPU is not established by the build script.

Extract the ZIP and run bin/krita.exe. AI Diffusion and its server/models are not included.
Build script revision: $projectRevision
The source archive contains the patched Krita source, build script, patch and dependency recipe provenance.
Upstream: https://github.com/KDE/krita
Dependency recipes: https://invent.kde.org/packaging/krita-deps-management

Неофициальная portable-сборка Krita $Version для Windows x64. AI Diffusion устанавливается отдельно. Контрольные суммы: SHA256SUMS.txt.
"@ | Set-Content $notes -Encoding utf8
    $oldNative = $PSNativeCommandUseErrorActionPreference
    try {
        $PSNativeCommandUseErrorActionPreference = $false
        $existingJson = gh release view $tag --repo $Repository --json isDraft,body,assets,url 2>$null
        $exists = $LASTEXITCODE -eq 0
    } finally { $PSNativeCommandUseErrorActionPreference = $oldNative }
    $expected = @((Split-Path $archive -Leaf),(Split-Path $sourceArchive -Leaf),'SHA256SUMS.txt')
    if ($exists) {
        $existing = $existingJson | ConvertFrom-Json
        if (!$existing.isDraft) {
            foreach ($file in $expected) { if ($file -notin $existing.assets.name) { throw "Existing release missing $file" } }
            Write-Host "Already published: $($existing.url)"
            return
        }
        if ($existing.body.Trim() -ne (Get-Content $notes -Raw).Trim()) { throw 'Existing draft belongs to a different build' }
        gh release upload $tag $archive $sourceArchive $checksums --repo $Repository --clobber
    } else {
        gh release create $tag $archive $sourceArchive $checksums --repo $Repository --target $defaultBranch --draft --title "Krita $Version No-AVX (Windows x64)" --notes-file $notes
    }
    $uploaded = gh release view $tag --repo $Repository --json assets | ConvertFrom-Json
    foreach ($file in $expected) { if ($file -notin $uploaded.assets.name) { throw "Release asset missing: $file" } }
    gh release edit $tag --repo $Repository --draft=false
    $published = gh release view $tag --repo $Repository --json isDraft,url | ConvertFrom-Json
    if ($published.isDraft) { throw 'Release was not published' }
    Write-Host "Published: $($published.url)"
}
} finally {
    Pop-Location
}
