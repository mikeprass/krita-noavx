# Krita 6 No-AVX

Unofficial Windows x64 portable builds of [Krita](https://krita.org/) for older CPUs without AVX.  
Неофициальные portable-сборки Krita для Windows x64 и процессоров без AVX.

**[English](#english) · [Русский](#русский) · [Releases](https://github.com/mikeprass/krita-noavx/releases) · [Actions](https://github.com/mikeprass/krita-noavx/actions)**

## English

### What this project fixes

Krita 6 can fail on CPUs without AVX. This project rebuilds the upstream Qt 6 version with targeted modifications to Krita's xsimd multiarchitecture build and dispatch code: AVX and AVX2/FMA variants are removed, while SSE2, SSSE3 and SSE4.1 variants remain. It also restores SIP discovery and checks that PyKrita and its Python bindings are compiled and packaged.

This is **not** a blanket guarantee that every third-party DLL contains no AVX instructions. The workflow checks the Krita compiler commands for explicit AVX/FMA flags and `-march=native`; imported dependencies may have their own CPU requirements or runtime dispatch.

### Tested configuration

| Component | Result |
| --- | --- |
| Krita 6.0.5 (Qt 6, x64) | Started successfully on the maintainer's non-AVX computer |
| Python 3.13.17 / PyQt6 6.11.0 / SIP 6.15.3 | Build succeeded; Python plugin available |
| AI Diffusion 2.0.1 | Sample image generation succeeded |

Verified build: [Actions run #2](https://github.com/mikeprass/krita-noavx/actions/runs/49391675581), [original build revision](https://github.com/mikeprass/krita-noavx/commit/3ae11e1ef62c765cd2a5458ba6a7389c3ebc7af9). Other CPUs and versions require testing. The AI Diffusion plugin, server, GPU runtime and models are not bundled.

### Download and run

1. Open [Releases](https://github.com/mikeprass/krita-noavx/releases) and download the portable `krita-<version>-noavx.zip`.
2. Compare its SHA-256 against `SHA256SUMS.txt` if supplied: `Get-FileHash .\krita-6.0.5-noavx.zip -Algorithm SHA256`.
3. Extract to a separate folder; run `bin\krita.exe` inside the extracted Krita folder. Do not overwrite an existing Krita installation. Portable refers to the binary distribution, not necessarily isolated user settings.
4. If needed, install [Krita AI Diffusion](https://github.com/Acly/krita-ai-diffusion) separately and enable it from Settings → Configure Krita → Python Plugin Manager. Restart Krita and configure the server.

### Build on GitHub

Open Actions → **Krita 6 No AVX** → Run workflow. Enter a Krita version such as `6.0.5` and choose whether to enable compiler caching. Leave `publish_release` enabled to publish on success. You can also run the same workflow from an authenticated GitHub CLI:

```powershell
gh workflow run build.yml --repo mikeprass/krita-noavx --ref main -f version=6.0.5 -f use_cache=true -f publish_release=true
``` The workflow supports 6.x.y tags with the expected upstream code layout; if the source changes, the patch fails rather than silently skipping the fix. Only 6.0.5 has been runtime-tested.

The Windows runner fetches upstream sources, KDE binary dependencies, LLVM-MinGW and Python build tools. It compiles with Ninja, checks Python bindings and packages the ZIP. Artifacts include a checksum, source/provenance bundle and diagnostics. Compilation uses ccache 4.14.4 (2 GB maximum), persisted via Actions cache; first build is a cold cache. Cache hits and actual speedup depend on toolchain, sources and headers. Disable caching to troubleshoot.

After a successful build on the default branch, the same workflow automatically verifies the ZIP, attaches the patched source and checksums, and publishes the release. No token setup, separate workflow, draft approval or manual upload is needed. The `publish_release` switch defaults to enabled; turn it off for build-only testing. An existing public release is never overwritten by a repeated build. The release tag marks the publishing repository revision; the actual binary build revision and KDE package revisions are preserved in its notes and source bundle.

### Build locally

Prerequisites: Windows x64, PowerShell 7, Python 3.13 x64 with development headers/libs (standard python.org installer), Git and 7-Zip CLI on PATH, a network connection and sufficient free disk space (allow tens of GB). No Visual Studio installation is required by the intended LLVM-MinGW pipeline.

```powershell
git clone https://github.com/mikeprass/krita-noavx.git
cd krita-noavx
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4
# Optional: disable compiler caching
# pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -NoCache
```

For **local build and automatic release**, install [GitHub CLI](https://cli.github.com/), authenticate once with `gh auth login` if not already authenticated, then run:

```powershell
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -Publish
```

This uses the authenticated GitHub account, checks the packaged binary, creates a source ZIP and SHA-256, and publishes automatically. The optional `-Repository owner/name` selects a different repository. A published release is never overwritten. Without `-Publish` it only builds locally. No personal access token is required in the repository or script.

The script requires a **fresh C:\k** directory and refuses to delete an existing one. Move it aside before repeating a build; the separate `C:\krita-ccache` remains available for reuse. Output: `C:\k\krita-6.0.5-noavx.zip`, SHA-256 file, `C:\k\source` and diagnostic files. The same script runs in GitHub Actions. Dependency recipes currently track KDE's `transition.now/qt6` branch; builds are not guaranteed bit-for-bit reproducible. The refactored Windows build and cache are being validated; actual compatibility is tested separately on a non-AVX CPU.

## Русский

### Проблема и решение

Krita 6 может не запускаться на процессорах без AVX. Проект пересобирает исходники Qt 6 с точечными изменениями в механизме xsimd: исключает AVX и AVX2/FMA из списка компилируемых реализаций и из ветвей диспетчеризации, сохраняя SSE2, SSSE3 и SSE4.1. Исправлен поиск SIP; сборка проверяет наличие PyKrita и Python bindings до и после упаковки.

Это **не гарантия полного отсутствия AVX-инструкций во всех сторонних DLL**. Проверяются явные флаги AVX/FMA и `-march=native` в командах компиляции Krita. У бинарных зависимостей могут быть собственные требования или безопасный runtime dispatch.

### Проверенная конфигурация

| Компонент | Результат |
| --- | --- |
| Krita 6.0.5 Qt 6 (Windows x64) | Работает на компьютере автора без AVX |
| Python 3.13.17 / PyQt6 6.11.0 / SIP 6.15.3 | Сборка успешна, Python-плагины доступны |
| AI Diffusion 2.0.1 | Пробная генерация успешно выполнена |

[Проверенный запуск Actions № 2](https://github.com/mikeprass/krita-noavx/actions/runs/49391675581), [ревизия исходного workflow](https://github.com/mikeprass/krita-noavx/commit/3ae11e1ef62c765cd2a5458ba6a7389c3ebc7af9). Другие процессоры и версии требуют проверки. Плагин AI Diffusion, сервер, GPU-runtime и модели в архив не входят.

### Скачать и запустить

1. Откройте [Releases](https://github.com/mikeprass/krita-noavx/releases) и скачайте `krita-<версия>-noavx.zip`.
2. При наличии файла `SHA256SUMS.txt` сверьте SHA-256: `Get-FileHash .\krita-6.0.5-noavx.zip -Algorithm SHA256`.
3. Распакуйте в отдельный каталог и запустите `bin\krita.exe` внутри распакованной папки Krita. Не заменяйте существующую установку. Portable означает отсутствие установщика, но не обязательно изоляцию пользовательских настроек.
4. При необходимости установите [AI Diffusion](https://github.com/Acly/krita-ai-diffusion), включите его в менеджере Python-плагинов, перезапустите Krita и настройте сервер.

### Сборка через GitHub Actions

Actions → **Krita 6 No AVX** → Run workflow. Укажите версию (например, `6.0.5`) и необходимость кэша, оставьте `publish_release` включённым для автоматической публикации.

Тот же запуск через авторизованный GitHub CLI:

```powershell
gh workflow run build.yml --repo mikeprass/krita-noavx --ref main -f version=6.0.5 -f use_cache=true -f publish_release=true
```

Поддерживаются теги 6.x.y с ожидаемой структурой исходников: при несовпадении патча сборка остановится. На реальном компьютере пока проверена только 6.0.5.

Компиляция выполняется Ninja и LLVM-MinGW; ccache 4.14.4 (до 2 ГБ) сохраняется между запусками через Actions cache. Первый запуск заполняет кэш, ускорение следующих зависит от совпадения исходников, заголовков и компилятора. При проблемах кэш можно отключить. Артефакты содержат ZIP, контрольную сумму, исходники и диагностику.

После успешной сборки в основной ветке тот же workflow автоматически проверяет ZIP, прикладывает изменённые исходники и SHA-256 и публикует GitHub Release. Дополнительных токенов, отдельного workflow, одобрения черновика или ручной загрузки не требуется. Параметр `publish_release` включён по умолчанию; его можно отключить для проверки сборки. Повторная сборка не заменяет уже опубликованный релиз. Тег обозначает ревизию публикации в данном репозитории; фактическая ревизия сборки и версии пакетов KDE сохраняются в описании и архиве исходников.

### Локальная сборка

Требуется Windows x64, PowerShell 7, Python 3.13 x64 со стандартными заголовками и библиотеками (python.org), Git, CLI 7-Zip в PATH, Интернет и свободное место на диске (десятки ГБ). Для LLVM-MinGW установка Visual Studio не предполагается.

```powershell
git clone https://github.com/mikeprass/krita-noavx.git
cd krita-noavx
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4
# Без кэша:
# pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -NoCache
```

Для **локальной сборки и автоматического выпуска релиза** установите [GitHub CLI](https://cli.github.com/) и, если раньше не входили в GitHub через CLI, один раз выполните `gh auth login`. Затем:

```powershell
pwsh -File .\build.ps1 -Version 6.0.5 -Jobs 4 -Publish
```

Скрипт сам проверит portable ZIP, сформирует архив исходников и SHA-256, загрузит их и опубликует релиз. Параметр `-Repository owner/name` позволяет выбрать другой репозиторий, к которому есть доступ. Опубликованный релиз не перезаписывается. Без `-Publish` выполняется только локальная сборка. Добавлять токен в репозиторий или скрипт не нужно.

Скрипт требует отсутствия каталога `C:\k` и никогда не удаляет существующий каталог автоматически. Перед повторным запуском переместите его; отдельный `C:\krita-ccache` сохраняется. Результат: `C:\k\krita-6.0.5-noavx.zip`, SHA-256, `C:\k\source` и диагностические файлы. GitHub Actions использует этот же скрипт. Зависимости берутся из изменяемой ветки KDE `transition.now/qt6`, побайтовая воспроизводимость не гарантируется. Обновлённая сборка и кэш проходят проверку; совместимость проверяется отдельно на реальном процессоре без AVX.

## Upstream and source / Исходники и лицензии

- [Krita source](https://github.com/KDE/krita) / [KDE GitLab](https://invent.kde.org/graphics/krita) — upstream source and licenses.
- [KDE dependency recipes](https://invent.kde.org/packaging/krita-deps-management), [CI utilities](https://invent.kde.org/packaging/krita-ci-utilities), [LLVM-MinGW](https://github.com/mstorsjo/llvm-mingw), [ccache](https://github.com/ccache/ccache).
- Release source bundles preserve the patched Krita source, patch and available build provenance. The standalone build script uses GPL-3.0-or-later (see [LICENSE](LICENSE)); upstream and third-party components retain their respective licenses. The historical build's dependency package revisions were recovered from the build log and are listed in [the provenance manifest](provenance/6.0.5-dependency-revisions.tsv). Source bundles also contain the corresponding KDE recipe snapshots; third-party components retain their own licenses and source references.
- This project is independent of KDE and the Krita Foundation. Krita is their project; please report build-specific issues here, not to upstream.
