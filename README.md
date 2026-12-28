# Mini Alita

| Choose a companion | Entry point | Guide |
| --- | --- | --- |
| Always on top with Quickshell | [overlay/shell.qml](overlay/shell.qml) | [Movement, music and settings](overlay/README.md) |
| On the Ryoku wallpaper | [manifest.json](manifest.json) | [Installation](#install) |

The Ryoku package stays at the repository root for installation by URL.
Its view lives in [content/](content/), its Codex service in [service/](service/)
and the optional hook in [bin/](bin/). The standalone overlay loads the
installed service. Enable one companion at a time to avoid duplicate pets.

[Tests](tests/) · [Previews](assets/) · [Artwork credits](ASSETS.md)

## QS Bar visibility control

Install the [optional bar plugin](plugins/alita-control/) from the repository root
with the standalone overlay running.

```sh
ryoku plugin add "$PWD/plugins/alita-control" --bar --yes
```

Click the portrait to show Mini Alita during agent activity, during activity
and media playback, always, or never. The default agent mode keeps replies
visible for 30 seconds. The button stays available when the overlay is hidden.

![Mini Alita bar controls](plugins/alita-control/assets/preview-widget.png)

## Ryoku desktop widget

![Mini Alita desktop widget](assets/preview-widget.png)

An animated companion for the Ryoku wallpaper. Mini Alita idles on the desktop
and waves with a brief red pixel effect when clicked. She stays behind
application windows. Ryoku handles placement, scale, and the widget's
right-click settings.

## Gallery

| Idle | Click to wave |
| --- | --- |
| ![Mini Alita standing in her idle pose](assets/preview-idle.png) | ![Mini Alita waving with one hand raised](assets/preview-wave.png) |

<details>
<summary>Play the animation</summary>

![Mini Alita idling, then waving](assets/preview-animation.gif)

</details>

## Install

```sh
ryoku plugin add https://github.com/Apersant1/mini-alita --yes
```

Enable the plugin in **Ryoku Settings → Add-ons → Plugins** and select
**Desktop widget**. Choose **Reduce motion** in the widget settings for a
stationary pose.

## Optional Codex activity

When enabled, Mini Alita shows events from connected Codex sessions.

| Badge | Meaning |
| --- | --- |
| `•` | A new user prompt was submitted and Codex is working. |
| `!` | Codex requested a supported tool approval. Click to open the chat. |
| `✓` | Codex stopped after producing a reply. Click to open the chat. |

Requests for approval take priority. Ready means that a reply is available;
the widget does not determine whether the task succeeded. **Reduce motion**
keeps the badges and chat links available.

1. With Python 3 installed, run the bundled helper from your cloned repository:

   ```sh
   ./bin/mini-alita-codex-hook --init
   ./bin/mini-alita-codex-hook --print-config
   ```

2. Add the printed hook groups to the existing `hooks` object in your user
   `hooks.json` (`$CODEX_HOME/hooks.json`, normally `~/.codex/hooks.json`).
   Append the Mini Alita handlers to any existing event arrays.
3. Review and trust the handlers in **Settings → Hooks** in the ChatGPT desktop
   app or with `/hooks` in Codex CLI. Turn on **Codex approval alerts** in the
   widget settings. Existing Mini Alita hook definitions support this update.

Use the same account and `XDG_STATE_HOME` for Codex and Ryoku. The widget
covers sessions and events delivered through Codex Hooks. In some ChatGPT
desktop sessions, the folder-access confirmation uses an app-server request
that does not reach these hooks. Chat questions and cloud tasks are outside
this integration. Use Codex itself to answer or approve a request.

## Data and capabilities

Without the optional integration, Mini Alita reads its bundled frames and
widget settings. With it enabled, the widget also reads a small local status
file. Only an explicit click opens a validated `codex://threads/…` link.
Ryoku stores placement and settings. The widget starts no background commands.

The separately configured hook stores session and turn IDs, the working
directory's basename, approval tool names, activity states, and timestamps
under `$XDG_STATE_HOME/ryoku/plugins/mini-alita/` (default
`~/.local/state/ryoku/plugins/mini-alita/`). It writes no chat text, commands,
tool arguments, or transcripts, makes no network requests, and returns no
approval decision. Reply notices expire after 30 minutes. Running and approval
indicators expire after 12 hours if no closing event arrives.

[Codex Hooks](https://learn.chatgpt.com/docs/hooks) ·
[ChatGPT deep links](https://learn.chatgpt.com/docs/app/commands#deep-links)

The source code is MIT-licensed. The animation frames depict the submitter's
custom Mini Alita companion and are bundled with the widget. See
[ASSETS.md](ASSETS.md) for attribution and scope.
