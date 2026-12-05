<div align="center">
  <img src="assets/logo.svg" alt="Dux Translate logo" width="128" />
  <h1>Dux Translate</h1>
  <p>A small translator for the top bar and the launcher of <a href="https://github.com/duxlabs-dev/dux-shell">Dux Shell</a>.</p>

  <p>
    <a href="https://github.com/exec-cmd/dux-translator/actions/workflows/ci.yml"><img src="https://github.com/exec-cmd/dux-translator/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
    <img src="https://img.shields.io/badge/Dux%20Shell-2.x-9ccbfb?labelColor=101418" alt="Dux Shell 2.x" />
    <img src="https://img.shields.io/badge/pure-QML-9ccbfb?labelColor=101418" alt="Pure QML" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-b9c8da?labelColor=101418" alt="License: MIT" /></a>
  </p>

  <p>
    <strong>English</strong> · <a href="README.RU.md">Русский</a>
    &nbsp;|&nbsp;
    <a href="#install">Install</a> · <a href="#usage">Usage</a> · <a href="#providers-and-keys">Providers</a>
  </p>
</div>

## About

Google Cloud Translation, DeepL, or any OpenRouter model in pure QML — no Python and no extra packages.

- **Bar popout** — click the icon, type or paste text, press Enter. Right-click translates clipboard text.
- **Launcher** — type `tr hello` in the shell launcher and press Enter to translate and copy.
- **Image translation** — paste a screenshot with `Ctrl+V` using OpenRouter vision models.
- **Language pairs** — searchable lists, Auto source, swap button, and last 4 pairs as chips.
- **Header-only keys** — API keys go only into request headers, never URLs or logs.

Requires Dux Shell 2.x (tested on 2.1.2 with niri), an API key for one provider, and `wl-clipboard` for image pasting.

## Screenshots

<p align="center">
  <img src="docs/popout.png" alt="Dux Translate popout in the top bar" width="460" />
</p>

## Install

### Linux

```sh
curl -fsSL https://raw.githubusercontent.com/exec-cmd/dux-translator/main/install.sh | sh
```

The interactive installer copies `src/` into `~/.config/dms/plugins/duxTranslate`, migrates legacy `dmsTranslate` if present, and offers to reload the plugin.

Then enable **Dux Translate** in *Settings → Plugins*, enter your API key, and add the widget in *Settings → Dank Bar*.

### Other methods

**From source** (supports `--link` for symlinking and `--force` to replace an unrelated directory):

```sh
git clone https://github.com/exec-cmd/dux-translator.git
cd dux-translator
./install.sh          # or ./install.sh --link
dms ipc call plugins reload duxTranslate
```

**Uninstall:** `./uninstall.sh` (removes the plugin directory; settings remain in `plugin_settings.json`).

## Usage

- **Popout:** `Enter` translates, `Shift+Enter` adds a new line. Type in language lists to search; click swap to reverse languages and reuse the last translation.
- **Right-click:** translates clipboard text and opens the popout.
- **Launcher:** type `tr <text>` and press `Enter` — translates into the popout's target language, copies the result, and shows a notification.
- **Images:** copy an image and press `Ctrl+V` (or click **Image**). Requires OpenRouter and a vision-capable model (default `z-ai/glm-5.3-flash`).

### Providers and keys

| Provider | Key | Notes |
| --- | --- | --- |
| Google Cloud Translation | [Cloud Console](https://console.cloud.google.com/apis/credentials) | Uses Basic v2 API with API keys. |
| DeepL | [DeepL API account](https://www.deepl.com/your-account/keys) | Free keys ending in `:fx` use `api-free.deepl.com` automatically. |
| OpenRouter | [openrouter.ai/keys](https://openrouter.ai/keys) | Default model `z-ai/glm-5.3-flash`. Model ID, reasoning effort, and system prompt (`{source}`, `{target}`) are editable. |

> [!NOTE]
> Keys are stored in plain text in `~/.config/dms/plugin_settings.json`. Use API keys scoped to translation with a spending cap.

### Keyboard shortcut

Add a bind to `~/.config/niri/config.kdl` (the widget must be on the bar):

```kdl
binds {
    Mod+Alt+T { spawn "dms" "ipc" "call" "widget" "toggle" "duxTranslate"; }
}
```

### Upgrading from DMS Translate 1.x

`install.sh` removes the legacy `dmsTranslate` directory, and the plugin copies your previous settings on first load. Re-enable **Dux Translate** in *Settings → Plugins*, re-add the bar widget, and update `dmsTranslate` to `duxTranslate` in your keybind.
