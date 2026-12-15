# Build and release with GitHub Actions / Сборка и релиз через GitHub Actions

[README](../README.md) · [Local build](BUILD-LOCAL.md) · [New Krita release](UPDATE-KRITA.md)

## English

### One run: build and publish

1. Open [Actions → Krita 6 No AVX](https://github.com/mikeprass/krita-noavx/actions/workflows/build.yml).
2. Click **Run workflow**, choose the default branch (main), enter the upstream version without the v prefix (for example 6.0.5).
3. Keep **use_cache** and **publish_release** enabled. Click **Run workflow**.
4. When both the build and publish jobs succeed, open [Releases](https://github.com/mikeprass/krita-noavx/releases). No further action is required.

Alternatively, from an already authenticated GitHub CLI:

~~~powershell
gh workflow run build.yml --repo mikeprass/krita-noavx --ref main -f version=6.0.5 -f use_cache=true -f publish_release=true
gh run list --repo mikeprass/krita-noavx --workflow build.yml
~~~ 

The publishing job uses the built-in GITHUB_TOKEN, with contents:write and actions:read. No PAT, repository secret, manual draft approval, or manual asset upload is required. The release tag is vVERSION-noavx; the actual source/build revision is saved in the notes and source archive. Published assets are never overwritten. If you run a fork, use its own repository and default branch.

### What the workflow checks

- Creates a clean Windows x64 environment, uses the selected upstream vVERSION tag, KDE dependency recipes, LLVM-MinGW, Python 3.13, CMake and Ninja.
- Patches the xsimd architecture selection and dispatch; fails if the expected code is missing.
- Checks compile_commands.json for AVX/FMA flags and -march=native: Unexpected AVX compiler flags: [] is the expected output.
- Checks PyKrita targets, installed plugin and Python bindings, and the final portable archive.
- Collects corresponding sources, exact recipe revisions, checksums and diagnostics.
- A separate publishing job validates and uploads all release assets; an internal draft is automatically published when ready.

### Artifacts, cache, failures

Use publish_release=false for a build without release. Its ZIP and source are available from the run's Artifacts section; these are temporary. Public release assets remain available independently of artifact expiration.

Ccache persists between runs, with a 2 GB cache limit; the first run is cold. No fixed speedup is promised. Disable use_cache to diagnose suspected cache-related problems.

If the build fails, inspect the failing step and build-diagnostics artifact. If only publishing fails, use Re-run failed jobs in Actions; the build artifacts are reused while available. A partial draft from that same build can resume. A release from a different build is not overwritten. Compilation and packaging checks are not runtime tests on non-AVX hardware; see [the maintenance checklist](UPDATE-KRITA.md).

## Русский

### Один запуск: сборка и публикация

1. Откройте [Actions → Krita 6 No AVX](https://github.com/mikeprass/krita-noavx/actions/workflows/build.yml).
2. Нажмите **Run workflow**, выберите основную ветку main, укажите номер версии без v (например, 6.0.5).
3. Оставьте включёнными **use_cache** и **publish_release**. Нажмите **Run workflow**.
4. После успешного выполнения build и publish скачайте результат из [Releases](https://github.com/mikeprass/krita-noavx/releases). Дополнительных действий не требуется.

То же самое через уже авторизованный GitHub CLI:

~~~powershell
gh workflow run build.yml --repo mikeprass/krita-noavx --ref main -f version=6.0.5 -f use_cache=true -f publish_release=true
gh run list --repo mikeprass/krita-noavx --workflow build.yml
~~~

Публикация использует встроенный GITHUB_TOKEN с правами contents:write и actions:read. Создавать PAT, добавлять секреты, вручную загружать файлы или подтверждать черновик не нужно. Тег релиза — vVERSION-noavx, фактическая ревизия сборки указана в описании и архиве исходников. Уже опубликованные файлы не заменяются. В форке используйте его имя и основную ветку.

### Что проверяется автоматически

- Чистая среда Windows x64, выбранный тег upstream vVERSION, зависимости KDE, LLVM-MinGW, Python 3.13, CMake и Ninja.
- Правка списка архитектур xsimd и диспетчеризации; при изменении ожидаемых фрагментов исходников сборка остановится.
- Проверка compile_commands.json на флаги AVX/FMA и -march=native. Сообщение Unexpected AVX compiler flags: [] означает, что запрещённые флаги не обнаружены.
- Проверка целей PyKrita, установленного Python-плагина и bindings, а также их присутствия в portable ZIP.
- Сохранение изменённых исходников, точных ревизий рецептов зависимостей, контрольных сумм и диагностики.
- Отдельная задача publish проверяет архивы и загружает их в релиз; технический черновик публикуется автоматически.

### Артефакты, кэш, ошибки

Для пробной сборки снимите publish_release. ZIP и исходники можно взять в Artifacts соответствующего запуска; эти файлы имеют ограниченный срок хранения. Файлы опубликованного релиза от него не зависят.

Ccache сохраняется между запусками (лимит 2 ГБ). Первый запуск заполняет кэш; конкретное ускорение не гарантируется. При подозрении на проблемы с кэшем отключите use_cache.

При ошибке сборки изучите журнал проблемного шага и артефакт build-diagnostics. Если не прошла исключительно публикация, используйте Re-run failed jobs: пока доступны артефакты, повторная компиляция не нужна. Черновик того же запуска можно допубликовать; чужие или уже опубликованные файлы не заменяются. Проверка сборки не заменяет запуск на реальном процессоре без AVX: см. [порядок сопровождения](UPDATE-KRITA.md).
