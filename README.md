# SOURCEBOX — аддон для Garry's Mod

**Версия:** `1.5.0`  
**Режим:** Sandbox  
**Тип:** игровая сущность + панель управления

Самостоятельная фанатская реализация SourceBox-куба для Garry's Mod, вдохновлённая серией **INTERLOPER**. Это не официальный аддон INTERLOPER и не проект Anomidae. Оригинальные модели, текстуры, звуки и исходный код INTERLOPER не используются.

> В обсуждении оригинального аддона INTERLOPER разработчик уточнял, что `srcbox` — это сам куб, а не отдельная компьютерная программа. Поэтому в этой версии главным объектом является игровая сущность SourceBox, а меню используется только для управления ею.

## Что входит в версию 1.0.0

- **Сущность SourceBox:** создаётся через `Q → Entities → SourceBox`.
- **Плавающий куб:** физика без гравитации; объект можно поднимать и перемещать Physics Gun и Gravity Gun.
- **Геометрия:** голубая wireframe-рамка, вращающееся кольцо и три орбитальных маркера.
- **Свечение:** динамический голубой свет с клиентской настройкой яркости.
- **PULL:** фиксирует текущую фазу анимации маркеров. Повторное включение продолжает анимацию с того же положения.
- **Взаимодействие:** наведи прицел на куб и нажми `E`, чтобы переключить PULL.
- **Void Overlay:** дополнительная HUD-визуализация с вращающимся wireframe-кубом, статусом и координатами.
- **Панель управления:** страницы Overview, Control, Visuals и Event Log.
- **Интеграция с Sandbox:** Spawn Menu, Undo, Cleanup, лимит сущностей и проверка владельца при удалении.
- **Серверные ограничения:** разрешение на создание, удаление и режим только для администраторов.
- **Сохранение настроек:** клиентские параметры сохраняются стандартной системой archived convars Garry's Mod.

## Установка

1. Распакуй архив.
2. Скопируй папку `sourcebox_gmod` в каталог аддонов Garry's Mod:

   `.../Steam/steamapps/common/GarrysMod/garrysmod/addons/sourcebox_gmod/`

3. Проверь, что существует файл:

   `garrysmod/addons/sourcebox_gmod/lua/autorun/sourcebox_loader.lua`

4. Запусти Garry's Mod в режиме Sandbox.
5. Открой меню `Q → Entities → SourceBox` и создай SourceBox.

Панель управления открывается через консоль разработчика командой:

```text
sourcebox
```

## Реакция на попадание

При попадании пули в SourceBox стрелявший игрок переносится в случайную проверенную точку около одной из точек появления карты. Аддон проверяет землю и габариты игрока, чтобы снизить риск появления внутри препятствия. Если безопасная точка не найдена, телепортация отменяется. Хоррор-ошибка остаётся внутриигровой визуальной имитацией и не завершает процесс игры. При этом дополнительно на 3,5 секунды включается безопасная имитация «0 FPS»: экран затемняется, показывается статус сбоя сигнала и временно блокируется движение. Реальная частота кадров не снижается, игра не зависает и ресурсы компьютера не перегружаются.

## Управление

| Действие | Управление |
|---|---|
| Создать куб | `Q → Entities → SourceBox` или `sourcebox_spawn` |
| Переключить PULL | Навести прицел на куб и нажать `E` или выполнить `sourcebox_pull` |
| Открыть панель | `sourcebox` |
| Включить/выключить Void Overlay | `sourcebox_void` |
| Удалить ближайший свой куб | `sourcebox_remove` (проверяется владелец или права администратора) |
| Поднять и переместить куб | Physics Gun или Gravity Gun |
| Отменить создание | Стандартная команда Undo |
| Удалить через Cleanup | Стандартный Sandbox Cleanup |

## Серверные convars

Настройки можно менять в серверной консоли:

| Параметр | По умолчанию | Назначение |
|---|---:|---|
| `sb_enabled` | `1` | Главный переключатель аддона. |
| `sb_allow_spawn` | `1` | Разрешает создание SourceBox. |
| `sb_allow_remove` | `1` | Разрешает удаление через меню. |
| `sb_admin_only` | `0` | Ограничивает создание и действия меню администраторами. |
| `sb_use_distance` | `500` | Дистанция взаимодействия в Source units (100–1200). |
| `sb_action_cooldown` | `0.45` | Задержка между действиями меню (0.1–3 секунды). |
| `sbox_maxsents` | Стандартное значение GMod | Общий Sandbox-лимит scripted entities. |

## Клиентские convars

Эти параметры сохраняются стандартной конфигурацией Garry's Mod:

| Параметр | По умолчанию | Назначение |
|---|---:|---|
| `sb_cl_glow` | `1` | Динамический голубой свет. |
| `sb_cl_glow_strength` | `1.2` | Яркость свечения (внутреннее ограничение 0.1–3). |
| `sb_cl_void_overlay` | `0` | Void HUD-визуализация. |
| `sb_cl_orbit_markers` | `1` | Орбитальное кольцо и маркеры. |
| `sb_cl_ui_sounds` | `1` | Звуки интерфейса. |

## Структура проекта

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

## Совместимость и ограничения

- Аддон предназначен для актуальной Lua-среды Garry's Mod и режима Sandbox.
- Основная модель куба: `models/hunter/blocks/cube025x025x025.mdl`. Если она отсутствует, используется стандартная модель деревянного ящика; в этом случае внешний вид будет менее точным.
- Дополнительные модели и звуки не требуются. Кольцо, маркеры и Void Overlay рисуются Lua-кодом во время игры.
- PULL в этой фанатской реализации фиксирует фазу визуальной анимации. Он не телепортирует игроков и объекты, не обрабатывает demo-файлы и не выполняет удалённые команды.
- Архив содержит полный исходный код. Проверена структура проекта и целостность архива; полноценный запуск в самой игре требует установленного Garry's Mod и здесь не выполнялся.

## Авторство

- Вдохновение: концепция SourceBox из INTERLOPER.
- Реализация: оригинальный фанатский Lua-код в этом проекте.
- Это независимая фанатская работа, не официальный релиз INTERLOPER и не продукт Valve.

См. `CHANGELOG.md` для истории релиза.


## Resonance Pulse (1.1.0)
Open the SourceBox menu and choose **RESONANCE PULSE**, or run `sourcebox_pulse`. The pulse creates an expanding cyan wave and applies a gentle, distance-scaled impulse to nearby movable physics props. It never affects players, NPCs or SourceBox entities. The server enforces a five-second cooldown.


## Gaze Horror (1.2.0)

- Looking at a SourceBox produces brief cyan signal glitches.
- Holding the crosshair on the central part of its visible face for about 0.85 seconds triggers a 4.5-second fake fatal-error sequence and a built-in horror sound.
- The scare has an 18-second cooldown.
- This is strictly a visual/audio illusion: it does **not** crash, freeze, close, or damage the game or user files.
- The gaze horror is mandatory and has no client setting, console toggle, or volume control.
- Shooting the SourceBox triggers a separate 5.25-second fake fatal-error sequence with a loud horror sting. The server detects confirmed bullet hits and rate-limits the effect per shooter.
- Both sequences are audiovisual illusions only. They never crash, freeze, disconnect, or damage the game/client or user files.


## Gaze Horror & Weapon Interference (1.3.0)

- The gaze horror is always active. Its enable/disable and volume convars were removed; it cannot be changed through the addon's menu or documented console settings.
- Looking into the center of the SourceBox triggers the fixed horror sequence and sound.
- A confirmed bullet hit on the SourceBox triggers a separate, temporary fake crash screen and horror sound for the shooter. The server rate-limits repeated impacts.
- No real process crash is performed: the game remains responsive and automatically returns to normal. This avoids data loss and disruption to other players.


## 1.3.1 — Detection Fix
- Reworked gaze detection to use a view-cone check against the SourceBox center plus a visibility trace.
- Replaced the weapon-fire callback wrapper with server-side EntityTakeDamage and DMG_BULLET filtering for broader SWEP compatibility.
- Horror remains mandatory and cosmetic; no real crash, freeze, disconnect, or file damage is performed.


### Version 1.3.2
During the horror sequence, the addon now displays a Windows-style simulated notification with a red error icon and the text “Не удалось удалить процесс garrysmod.exe”. This is an in-game visual effect only; it does not interact with Windows or terminate the game.


## Proximity interference (1.3.6)

As a player approaches SourceBox, visual interference gradually intensifies. The HUD displays a simulated FPS counter that decreases toward 0 at close range and recovers smoothly when the player moves away. This is visual only; actual rendering performance is not throttled.


## 1.3.7 — Proximity FPS cap & Fake Crash settings

- Added client settings for the Fake Crash visual sequence and proximity-based `fps_max` adjustment.
- When enabled, `fps_max` is smoothly reduced as the player approaches SourceBox, with a conservative 30 FPS lower limit and a maximum 60 FPS cap.
- The previous `fps_max` value is restored after leaving the interference radius, disabling the option, or removing SourceBox. If the player manually changes `fps_max` during the effect, the new value becomes the restoration target.
- Fake Crash can be disabled in the Visuals menu. It remains a screen/audio simulation only: it never terminates, freezes, or intentionally crashes Garry's Mod.

## Player Possession Illusion (1.3.8)
When the player shoots SourceBox in single-player, it can briefly interfere with their character: small view turns, short sidesteps, and a couple of hops. The effect uses the player's in-game nickname in its signal messages and ends automatically. It is non-lethal and single-player-only; it does not run `kill`, cause damage, fire weapons, or control other players on multiplayer servers.

Server setting: `sb_possession_illusion 1` enables the effect; `sb_possession_illusion 0` disables it.


## 1.3.9 — Anomalous Adaptation

SourceBox now progresses through four per-player anomaly phases: **Dormant**, **Observation**, **Interference** and **Critical**. It gradually reacts when a player approaches or keeps the entity in view; shooting it advances the signal faster. Short personalized HUD messages, subtle audio cues and scanline effects communicate the current phase. This system is cosmetic and does not cause damage, forced death, real crashes or persistent input changes.


## Appearance and Proximity Lighting (1.5.0)

- Choose **Standard** or **Like water (very liquid)** in the Visual Settings menu.
- Liquid mode adds an animated translucent, wobbling shell. It is client-side only; collision and physics remain unchanged.
- SourceBox lighting and model brightness increase smoothly as the local player approaches (up to approximately 1,000 Source units).

Client convar: `sb_cl_model_style` (`0` = Standard, `1` = Liquid).

## Advanced Glitch Visuals (1.4.0)

- Added layered cyan/magenta channel offsets, horizontal data-corruption slices, jittered signal telemetry and brief dark scan bands.
- Glitch intensity scales with proximity, gaze interference and the weapon-hit scare.
- Client setting: `sb_cl_glitch_intensity` (0.25–1.5; default 1). Set to `0.25` for a subtle effect or `1.5` for a stronger effect.
- The effect is drawn as a temporary in-game HUD overlay only. It does not change monitor settings, modify files, intentionally reduce performance, or crash/freeze the game.
