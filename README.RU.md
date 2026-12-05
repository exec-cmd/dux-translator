<div align="center">
  <img src="assets/logo.svg" alt="Логотип Dux Translate" width="128" />
  <h1>Dux Translate</h1>
  <p>Небольшой переводчик для верхней панели и лаунчера <a href="https://github.com/duxlabs-dev/dux-shell">Dux Shell</a>.</p>

  <p>
    <a href="https://github.com/exec-cmd/dux-translator/actions/workflows/ci.yml"><img src="https://github.com/exec-cmd/dux-translator/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
    <img src="https://img.shields.io/badge/Dux%20Shell-2.x-9ccbfb?labelColor=101418" alt="Dux Shell 2.x" />
    <img src="https://img.shields.io/badge/pure-QML-9ccbfb?labelColor=101418" alt="Pure QML" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-b9c8da?labelColor=101418" alt="License: MIT" /></a>
  </p>

  <p>
    <a href="README.md">English</a> · <strong>Русский</strong>
    &nbsp;|&nbsp;
    <a href="#установка">Установка</a> · <a href="#использование">Использование</a> · <a href="#провайдеры-и-ключи">Провайдеры</a>
  </p>
</div>

## О программе

Google Cloud Translation, DeepL или любая модель OpenRouter на чистом QML — без Python и лишних пакетов.

- **Окно в панели** — клик по иконке, ввод текста и Enter. Правый клик переводит буфер обмена.
- **Лаунчер** — введите `tr привет` в лаунчере шелла и нажмите Enter: перевод скопируется в буфер.
- **Перевод изображений** — вставка скриншота по `Ctrl+V` через vision-модели OpenRouter.
- **Пары языков** — поиск по списку, автоопределение, кнопка обмена и 4 последние пары чипами.
- **Ключи только в заголовках** — API-ключи не попадают в URL, командную строку или логи.

Требуется Dux Shell 2.x (проверено на 2.1.2 с niri), API-ключ одного из провайдеров и `wl-clipboard` для вставки картинок.

## Скриншоты

<p align="center">
  <img src="docs/popout.png" alt="Окно Dux Translate в верхней панели" width="460" />
</p>

## Установка

### Linux

```sh
curl -fsSL https://raw.githubusercontent.com/exec-cmd/dux-translator/main/install.sh | sh
```

Интерактивный установщик копирует `src/` в `~/.config/dms/plugins/duxTranslate`, мигрирует старый `dmsTranslate` при наличии и предлагает перезагрузить плагин.

Затем включите **Dux Translate** в *Settings → Plugins*, введите API-ключ и добавьте виджет в *Settings → Dank Bar*.

### Другие способы

**Из исходников** (поддерживает `--link` для симлинка и `--force` для замены постороннего каталога):

```sh
git clone https://github.com/exec-cmd/dux-translator.git
cd dux-translator
./install.sh          # или ./install.sh --link
dms ipc call plugins reload duxTranslate
```

**Удаление:** `./uninstall.sh` (удаляет только каталог плагина; настройки остаются в `plugin_settings.json`).

## Использование

- **Окно:** `Enter` переводит, `Shift+Enter` добавляет перенос строки. В списках языков работает поиск; кнопка обмена меняет языки и переносит прошлый перевод в поле ввода.
- **Правый клик:** переводит текст из буфера обмена и открывает окно.
- **Лаунчер:** введите `tr <текст>` и нажмите `Enter` — переведёт на целевой язык окна, скопирует результат и покажет уведомление.
- **Изображения:** скопируйте картинку и нажмите `Ctrl+V` (или кнопку **Image**). Работает с OpenRouter и vision-моделью (по умолчанию `z-ai/glm-5.3-flash`).

### Провайдеры и ключи

| Провайдер | Ключ | Примечания |
| --- | --- | --- |
| Google Cloud Translation | [Cloud Console](https://console.cloud.google.com/apis/credentials) | Использует Basic v2 API с API-ключами. |
| DeepL | [Аккаунт DeepL API](https://www.deepl.com/your-account/keys) | Бесплатные ключи с суффиксом `:fx` автоматически идут на `api-free.deepl.com`. |
| OpenRouter | [openrouter.ai/keys](https://openrouter.ai/keys) | Модель по умолчанию `z-ai/glm-5.3-flash`. ID модели, reasoning effort и системный промпт (`{source}`, `{target}`) настраиваются. |

> [!NOTE]
> Ключи хранятся открытым текстом в `~/.config/dms/plugin_settings.json`. Используйте ключи, ограниченные API перевода, с лимитом расходов.

### Горячая клавиша

Добавьте бинд в `~/.config/niri/config.kdl` (виджет должен быть на панели):

```kdl
binds {
    Mod+Alt+T { spawn "dms" "ipc" "call" "widget" "toggle" "duxTranslate"; }
}
```

### Переход с DMS Translate 1.x

`install.sh` удаляет старый каталог `dmsTranslate`, а плагин переносит прошлые настройки при первом запуске. Включите **Dux Translate** в *Settings → Plugins*, заново добавьте виджет на панель и замените `dmsTranslate` на `duxTranslate` в бинде.
