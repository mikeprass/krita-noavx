# New upstream Krita release / Сопровождение новых версий Krita

[README](../README.md) · [GitHub Actions](BUILD-ACTIONS.md) · [Local build](BUILD-LOCAL.md)

## English

### Normal case

1. Confirm the official release at [krita.org](https://krita.org/) and the matching v6.x.y tag in [upstream](https://github.com/KDE/krita/tags). Do not build from a moving upstream development branch.
2. Open [the workflow](https://github.com/mikeprass/krita-noavx/actions/workflows/build.yml), enter the new version (without v), keep use_cache and publish_release enabled and run on main. No changes to the repository are necessary if the source layout and dependency tooling are compatible.
3. After build and publish succeed, verify all three assets at the new public release: binary ZIP, source ZIP and SHA256SUMS.txt. Existing version releases remain unchanged.
4. Download and test on a real non-AVX computer. Extract to a separate directory, launch Krita, open/create a document, exercise brushes/layers and test the Python Plugin Manager. Enable a compatible AI Diffusion plugin, connect its server and generate a sample image.
5. After successful runtime testing, update the tested version in README and the release notes with actual CPU, plugin version and results. Optionally update the default version in build.ps1 and build.yml together. Never label an untested configuration as verified.

For a cautious trial, turn publish_release off and test the artifact before performing a publishing build. The default workflow publishes after automated checks, not after human runtime testing.

### If the new release does not build

- Inspect the failed step and diagnostic artifacts. Compare the selected upstream tag with the last working tag.
- Check the two patch points in build.ps1: CMakeLists.txt architecture list and libs/multiarch/KoMultiArchBuildSupport.h runtime dispatch. Update the narrowly scoped matching/replacement logic only if upstream has actually changed. Preserve SSE2/SSSE3/SSE4.1; ensure AVX, AVX2 and FMA are excluded from Krita variants and dispatch. Do not bypass checks or blindly apply the old patch.
- Check compatibility of the KDE dependency branch, LLVM-MinGW, Python/SIP/PyQt, CMake, Ninja and Krita's packaging script; upstream changes may require updating their versions or paths. Keep provenance and cache version keys in sync with toolchain changes.
- Check compile_commands.json (Unexpected AVX compiler flags: []), Python plugin targets and packaged PyKrita bindings. Investigate illegal-instruction crashes separately, including third-party DLLs. Absence of a compiler flag alone is not proof of the absence of all AVX instructions.
- Commit fixes and rerun. If the release already exists, do not overwrite it; document the issue and arrange a separately identified corrected release rather than silently replacing a tested artifact.

Only versions matching 6.x.y are currently accepted. A new major release requires reviewing the build procedure and patch assumptions, not merely changing a version number. There is no automatic upstream release detection.

## Русский

### Штатное обновление

1. Убедитесь, что вышла официальная версия на [krita.org](https://krita.org/) и существует соответствующий тег v6.x.y в [upstream-репозитории](https://github.com/KDE/krita/tags). Не используйте изменяемую ветку разработки вместо релизного тега.
2. Откройте [workflow](https://github.com/mikeprass/krita-noavx/actions/workflows/build.yml), укажите новую версию без v, оставьте use_cache и publish_release включёнными и запустите в main. Если структура исходников и система зависимостей совместимы, менять файлы репозитория не потребуется.
3. После успешных build и publish убедитесь, что в новом публичном релизе есть все три файла: portable ZIP, архив исходников и SHA256SUMS.txt. Старые релизы остаются неизменными.
4. Проверьте работу на реальном процессоре без AVX: распакуйте в отдельную папку, запустите Krita, создайте/откройте документ, проверьте кисти, слои и менеджер Python-плагинов. Установите совместимую версию AI Diffusion, подключите сервер и сделайте пробную генерацию.
5. После проверки обновите сведения о протестированной версии в README и в описании релиза (фактический CPU, версия плагина, результат). При необходимости обновите версию по умолчанию одновременно в build.ps1 и build.yml. Не указывайте непроверенную конфигурацию как проверенную.

Для предварительного тестирования отключите publish_release и проверьте артефакт, затем выполните запуск с публикацией. По умолчанию релиз публикуется после автоматических проверок, не после ручного runtime-теста.

### Если новая версия не собирается

- Изучите проблемный шаг и диагностические артефакты. Сравните исходники выбранного тега с последней рабочей версией.
- Проверьте два места правки в build.ps1: список архитектур в CMakeLists.txt и диспетчеризацию в libs/multiarch/KoMultiArchBuildSupport.h. При реальных изменениях upstream скорректируйте точечные условия поиска/замены. Сохраните SSE2/SSSE3/SSE4.1; исключите AVX, AVX2 и FMA из вариантов Krita и их диспетчеризации. Не отключайте проверки и не применяйте старый патч вслепую.
- Проверьте совместимость ветки зависимостей KDE, LLVM-MinGW, Python/SIP/PyQt, CMake, Ninja и скрипта упаковки Krita. При изменении инструментов обновите ссылки на версии, provenance и ключи кэша.
- Проверьте compile_commands.json (Unexpected AVX compiler flags: []), наличие целей Python и упакованных bindings. При Illegal instruction отдельно исследуйте сторонние DLL; отсутствие флага компилятора само по себе не доказывает отсутствие всех AVX-инструкций.
- Закоммитьте исправления и повторите запуск. Если версия уже опубликована, не подменяйте архивы молча: опишите проблему и организуйте отдельно идентифицируемый исправленный релиз.

Пока допускаются версии формата 6.x.y. При переходе на следующую major-версию необходимо перепроверить сборочную схему и условия патча, а не только номер версии. Автоматического поиска новых релизов upstream пока нет.
