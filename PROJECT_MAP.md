# Карта ZERO SIGNAL

Текущая ветка игры — `feature/afterglow-0.4.1`. Пролог находится в cinematics/prologue.gd, таймер в systems/qte_manager.gd, результат в flags.radio. Вывески и эффекты задаются в episodes/ep01/neon.gd, уровни детализации в room.gd. Уличные афиши используют assets/neon/broadcast.png и shaders/broadcast.gdshader. Следующая сцена начинается у шлюза 07. Состояние этапа и результаты проверок находятся в начале [журнала](DEVELOPMENT_STATUS.md). Сценарий и критерии — [ТЗ](MASTER_SPEC.md), разделы 7 и 22–27.

| Задача | Точки входа |
| --- | --- |
| Запуск и состояния | project.godot → main.tscn → main.gd. Переходы между меню, исследованием, диалогами, паузой и итогами |
| Сцены | systems/scene_manager.gd → episodes/ep01/room.gd, apartment.gd и corridor.gd. Коллизии, ближайшая точка взаимодействия и видимость стен |
| Нижний город | episodes/ep01/street.gd и street.tscn, переход в main.gd. Генераторы квартала, вывесок и звука в tools/block07.py, neon.py и rain.py |
| История | dialogues/ep01.json → systems/dialogue_manager.gd и choice_manager.gd. Пара текстов RU, EN. Условия и последствия зависят от состояния |
| Прогресс | systems/game_state.gd, save_manager.gd. Контрольная точка story.json и резервная копия. Настройки в settings_manager.gd |
| Управление | characters/player_controller.gd, main.gd, ui/stick.gd. Раздельные индексы касаний для ходьбы и обзора |
| Персонаж и камера | characters/pose.gd управляет 20 костями, меткой и мимикой. cinematics/portrait.gd управляет планом и линзой только в диалоге |
| Экран | ui/game_view.gd, action.gd, reticle.gd. Тексты интерфейса в localization/ui.json |
| Библиотека | assets/models, assets/art, assets/fonts и shaders. Скрипты генерации в tools, [описание](tools/README.md) |
| Android | export_presets.cfg, ci/version.sh, ci/build.sh, ci/verify.sh, .github/workflows/android.yml |

## Короткие проверки

`bash ci/check.sh auto` сравнивает рабочие файлы с HEAD, включая новые файлы. `auto HEAD~1` включает последний коммит. Документация пропускается. Для моделей запускается прохождение, для UI добавляется тест вёрстки. Для общих модулей или смешанных правок выполняется весь набор. Режимы state, layout, ui, smoke и all можно задать явно. Только полный ci/build.sh выполняет экспорт.

## Доставка с телефона

Клиенту нужен один APK, доступный по прямой ссылке. Ветки downloads содержат файлы раздачи, ссылку закрепляй по SHA. Для обычной проверки Actions использует временную подпись. Постоянный ключ доступен отдельно в облачной среде сборки. Его наличие в новой среде нужно проверить. Наличие резервной копии за пределами этой среды не подтверждено.
