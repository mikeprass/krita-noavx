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
2. Compare its SHA-256 against `SHA256SUMS.txt` in the release: `Get-FileHash .\krita-6.0.5-noavx.zip -Algorithm SHA256`.
3. Extract to a separate folder; run `bin\krita.exe` inside the extracted Krita folder. Do not overwrite an existing Krita installation. Portable refers to the binary distribution, not necessarily isolated user settings.
4. If needed, install [Krita AI Diffusion](https://github.com/Acly/krita-ai-diffusion) separately and enable it from Settings → Configure Krita → Python Plugin Manager. Restart Krita and configure the server.

### Documentation

- [Build and publish using GitHub Actions](docs/BUILD-ACTIONS.md)
- [Local build and release](docs/BUILD-LOCAL.md)
- [Maintaining new Krita versions](docs/UPDATE-KRITA.md)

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
2. По файлу `SHA256SUMS.txt` сверьте SHA-256: `Get-FileHash .\krita-6.0.5-noavx.zip -Algorithm SHA256`.
3. Распакуйте в отдельный каталог и запустите `bin\krita.exe` внутри распакованной папки Krita. Не заменяйте существующую установку. Portable означает отсутствие установщика, но не обязательно изоляцию пользовательских настроек.
4. При необходимости установите [AI Diffusion](https://github.com/Acly/krita-ai-diffusion), включите его в менеджере Python-плагинов, перезапустите Krita и настройте сервер.

### Документация

- [Сборка и выпуск релиза через GitHub Actions](docs/BUILD-ACTIONS.md)
- [Локальная сборка и релиз](docs/BUILD-LOCAL.md)
- [Порядок сопровождения новых версий Krita](docs/UPDATE-KRITA.md)

## Upstream and source / Исходники и лицензии

- [Krita source](https://github.com/KDE/krita) / [KDE GitLab](https://invent.kde.org/graphics/krita) — upstream source and licenses.
- [KDE dependency recipes](https://invent.kde.org/packaging/krita-deps-management), [CI utilities](https://invent.kde.org/packaging/krita-ci-utilities), [LLVM-MinGW](https://github.com/mstorsjo/llvm-mingw), [ccache](https://github.com/ccache/ccache).
- Release source bundles preserve the patched Krita source, patch and available build provenance. The standalone build script uses GPL-3.0-or-later (see [LICENSE](LICENSE)); upstream and third-party components retain their respective licenses. The historical build's dependency package revisions were recovered from the build log and are listed in [the provenance manifest](provenance/6.0.5-dependency-revisions.tsv). Source bundles also contain the corresponding KDE recipe snapshots; third-party components retain their own licenses and source references.
- This project is independent of KDE and the Krita Foundation. Krita is their project; please report build-specific issues here, not to upstream.
