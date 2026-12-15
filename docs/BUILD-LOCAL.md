# Local build and release / Локальная сборка и релиз

[README](../README.md) · [GitHub Actions](BUILD-ACTIONS.md) · [New Krita release](UPDATE-KRITA.md)

## English

### Prerequisites

Windows x64; PowerShell 7.3+ (pwsh); Python 3.13 x64 including development headers/libraries; Git and 7-Zip CLI (7z) on PATH; Internet access; tens of GB of free space. LLVM-MinGW, CMake, Ninja, Python packages, KDE dependencies and ccache are downloaded by the script. No Visual Studio installation is intended.

The working directory C:\k must not exist. The script refuses to remove existing data. For subsequent builds, move the previous workspace after saving its outputs; keep C:\krita-ccache for reuse.

### Build

~~~powershell
git clone https://github.com/mikeprass/krita-noavx.git
cd krita-noavx
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4
~~~

Choose the version and number of parallel jobs according to your CPU/RAM. Use -NoCache to disable ccache. The script stops on unsupported source layout, missing AVX checks, incorrect Python targets or packaging errors.

### Build and publish automatically

Install [GitHub CLI](https://cli.github.com/) and, if not authenticated, run gh auth login once. You need write access to the target GitHub repository. Then:

~~~powershell
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -Publish
~~~

For a fork, add -Repository owner/name. No token needs to be embedded in a script or entered at every run. Existing published releases are not overwritten.

### Outputs

- C:\k\krita-VERSION-noavx.zip — portable binary (extract and run bin\krita.exe).
- C:\k\krita-VERSION-noavx-source.zip — patched sources and provenance.
- C:\k\SHA256SUMS.txt — checksums for both archives.
- C:\k\source, noavx.patch, dependency-setup.log, b — source and build diagnostics.
- C:\krita-ccache — persistent C/C++ compilation cache.

The Actions workflow calls the same build script. Dependencies track KDE's transition.now/qt6 branch; archived selected recipe revisions aid traceability, not a guarantee of bit-for-bit reproduction. Runtime compatibility must be tested independently.

## Русский

### Требования

Windows x64, PowerShell 7.3+ (pwsh), Python 3.13 x64 с заголовками и библиотеками разработчика, Git и CLI 7-Zip (7z) в PATH, доступ в Интернет и десятки ГБ свободного места. LLVM-MinGW, CMake, Ninja, Python-пакеты, зависимости KDE и ccache скрипт получает автоматически. Установка Visual Studio не предполагается.

Каталог C:\k не должен существовать: скрипт не удаляет чужие данные. Перед повторной сборкой переместите прежний рабочий каталог, сохранив нужные результаты. C:\krita-ccache оставьте для повторного использования.

### Сборка

~~~powershell
git clone https://github.com/mikeprass/krita-noavx.git
cd krita-noavx
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4
~~~

Укажите нужную версию и число параллельных задач исходя из CPU/RAM. Флаг -NoCache отключает ccache. При несовпадении патча, запрещённых флагах AVX/FMA, отсутствии Python-целей или ошибке упаковки скрипт остановится.

### Сборка и автоматическая публикация релиза

Установите [GitHub CLI](https://cli.github.com/) и, если ранее не авторизовывались, один раз выполните gh auth login. У аккаунта должны быть права записи в целевой репозиторий.

~~~powershell
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -Publish
~~~

Для форка добавьте -Repository owner/name. Встраивать токен в скрипт или получать новый токен при каждом запуске не требуется. Опубликованный релиз не перезаписывается.

### Результат

- C:\k\krita-VERSION-noavx.zip — portable-сборка (распаковать и запустить bin\krita.exe).
- C:\k\krita-VERSION-noavx-source.zip — изменённые исходники и сведения о сборке.
- C:\k\SHA256SUMS.txt — контрольные суммы двух архивов.
- C:\k\source, noavx.patch, dependency-setup.log, b — исходники и диагностика.
- C:\krita-ccache — сохраняемый кэш C/C++.

GitHub Actions использует этот же скрипт. Рецепты зависимостей берутся из ветки transition.now/qt6 KDE; архив точных ревизий помогает восстановить происхождение сборки, но не гарантирует побайтовую воспроизводимость. Совместимость проверяется отдельно на процессоре без AVX.
