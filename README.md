# SOURCEBOX — аддон для Garry's Mod

**Версия:** `1.5.0`  
**Режим:** Sandbox  
**Тип:** игровая сущность + панель управления

Независимая фанатская реализация SourceBox-куба, вдохновлённая серией **INTERLOPER**. Это не официальный аддон INTERLOPER и не проект Anomidae. Оригинальные модели, текстуры, звуки и исходный код INTERLOPER не используются.

## Возможности

- Плавающая физическая сущность SourceBox с отключённой гравитацией.
- Голубая wireframe-рамка, орбитальные маркеры и динамическое свечение.
- PULL: фиксация фазы анимации маркеров; взаимодействие клавишей E.
- Панель управления: Overview, Control, Visuals и Event Log.
- Resonance Pulse: визуальная волна и мягкий импульс для подвижных физических объектов. Игроки, NPC и другие SourceBox исключены.
- Gaze Horror: визуальные помехи и звуковой сигнал при наблюдении за кубом.
- Реакция на попадание: визуальная тревога, короткая безопасная имитация «0 FPS» и попытка переместить стрелявшего к проверенной точке карты.
- Player Possession Illusion: короткие неопасные движения персонажа только в одиночной игре.
- Anomalous Adaptation: стадии Dormant, Observation, Interference и Critical.
- Advanced Glitch Visuals: RGB-смещение, цифровые полосы, повреждение сигнала и телеметрия.
- Поддержка Physics Gun, Gravity Gun, Undo и Sandbox Cleanup.

## Установка

1. Скачай репозиторий или ZIP-архив GitHub.
2. Помести папку проекта в `garrysmod/addons/sourcebox_gmod/`.
3. Убедись, что файл `lua/autorun/sourcebox_loader.lua` находится по правильному пути.
4. Запусти Garry's Mod в режиме Sandbox.
5. Создай SourceBox через `Q → Entities → SourceBox`.

Панель открывается командой:

```text
sourcebox
```

## Команды

| Команда | Назначение |
|---|---|
| `sourcebox` | Открыть панель управления |
| `sourcebox_spawn` | Создать SourceBox |
| `sourcebox_pull` | Переключить PULL на ближайшем кубе |
| `sourcebox_remove` | Удалить свой ближайший куб |
| `sourcebox_pulse` | Выпустить Resonance Pulse |
| `sourcebox_void` | Переключить Void Overlay |

Наведи прицел на куб и нажми `E`, чтобы переключить PULL.

## Серверные настройки

| ConVar | По умолчанию | Описание |
|---|---:|---|
| `sb_enabled` | 1 | Главный переключатель аддона |
| `sb_allow_spawn` | 1 | Разрешить создание |
| `sb_allow_remove` | 1 | Разрешить удаление через меню |
| `sb_admin_only` | 0 | Ограничить действия администраторами |
| `sb_use_distance` | 500 | Дистанция взаимодействия |
| `sb_action_cooldown` | 0.45 | Задержка между действиями |
| `sb_possession_illusion` | 1 | Включить безопасную иллюзию управления в одиночной игре |

## Клиентские настройки

| ConVar | По умолчанию | Описание |
|---|---:|---|
| `sb_cl_glow` | 1 | Динамическое свечение |
| `sb_cl_glow_strength` | 1.2 | Яркость свечения |
| `sb_cl_void_overlay` | 0 | Void HUD |
| `sb_cl_orbit_markers` | 1 | Орбитальные маркеры |
| `sb_cl_fake_crash` | 1 | Визуальные fake-crash эффекты |
| `sb_cl_proximity_fps` | 0 | Необязательная плавная настройка `fps_max` рядом с SourceBox |
| `sb_cl_glitch_intensity` | 1 | Интенсивность глитча (0.25–1.5) |
| `sb_cl_ui_sounds` | 1 | Звуки меню |

Пример:

```text
sb_cl_glitch_intensity 1.5
```

## Структура

```text
sourcebox_gmod/
├── addon.json
├── README.md
├── CHANGELOG.md
├── LICENSE.txt
├── materials/entities/sent_sourcebox.png
└── lua/
    ├── autorun/sourcebox_loader.lua
    ├── entities/sent_sourcebox/
    │   ├── shared.lua
    │   ├── init.lua
    │   └── cl_init.lua
    └── sourcebox/
        ├── sh_config.lua
        ├── sv_core.lua
        ├── cl_visuals.lua
        └── cl_menu.lua
```

## Безопасность и ограничения

- Fake Crash и «0 FPS» — только внутриигровые визуальные имитации. Аддон не завершает и не зависает процесс Garry's Mod.
- Player Possession Illusion работает только в одиночной игре; она не убивает персонажа, не наносит урон, не использует `kill` и не стреляет из оружия.
- Resonance Pulse не воздействует на игроков или NPC.
- Proximity FPS cap — необязательная клиентская настройка; предыдущий лимит восстанавливается после выхода из зоны эффекта.
- Проверка исходников и структуры репозитория не заменяет тестирование в установленной Garry's Mod.

## Авторство

Фанатская независимая работа. Вдохновение: концепция SourceBox из INTERLOPER. Не является официальным релизом INTERLOPER или продуктом Valve.
