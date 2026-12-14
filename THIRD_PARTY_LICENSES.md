# Реестр сторонних ресурсов

| Компонент | Источник и авторы | Условия |
| --- | --- | --- |
| Godot 4.4.1 и шаблон Android | [Godot Engine](https://github.com/godotengine/godot/tree/4.4.1-stable), Juan Linietsky, Ariel Manzur и участники Godot | MIT. Текст лицензии и уведомление об авторских правах включены в [GODOT-LICENSE.txt](GODOT-LICENSE.txt). |
| Библиотеки и ресурсы, поставляемые в Godot | [Список исходных компонентов](https://github.com/godotengine/godot/blob/4.4.1-stable/COPYRIGHT.txt) | Источники, авторы, лицензии и условия по каждому компоненту сохранены в [GODOT-COPYRIGHT.txt](GODOT-COPYRIGHT.txt). Оба файла включаются в APK. |

Сценарий, код игровой сцены, геометрия и значок созданы для ZERO SIGNAL. Референсы из ТЗ не поставляются с игрой. SDK, JDK и инструменты CI используются для сборки.

## Шрифты интерфейса

- [Russo One](https://github.com/google/fonts/tree/main/ofl/russoone), Jovanny Lemonad, 2011–2012. SIL Open Font License 1.1, зарезервированное имя Russo. Поставляется без изменений с [лицензией](assets/fonts/russoone.txt).
- [Manrope](https://github.com/google/fonts/tree/main/ofl/manrope), The Manrope Project Authors. SIL Open Font License 1.1. Поставляется без изменений с [лицензией](assets/fonts/manrope.txt).

Шрифты встроены в приложение, отдельно не продаются. Уведомления и тексты лицензий включены в APK.

## Новые материалы v0.2.0

- Модели Кая, квартиры и коридора созданы специально для игры. Их геометрия воспроизводится из исходников в `tools/`. Внешние модели, анимации и текстуры персонажей не подключались.
- Иллюстрация меню `assets/art/horizon.png` и панорама `assets/art/vector.png` сгенерированы для проекта с помощью OpenAI ImageGen. Панорама использует первую иллюстрацию как визуальный ориентир. Применяются [условия использования сервиса](https://openai.com/policies/terms-of-use/). Эти изображения не заявлены как CC0 или как работа стороннего художника.
- Векторный логотип, шейдеры, курсоры взаимодействия и значки действий созданы для ZERO SIGNAL. Python, NumPy и скрипты подготовки геометрии не включаются в APK.
