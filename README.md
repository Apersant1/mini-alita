# Mini Alita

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

## Optional Codex approval alerts

Mini Alita can wave and display an amber badge when a connected Codex chat
requests tool approval. Click the badge or the pet to open that chat in the
ChatGPT desktop app. The widget shows the latest pending chat and counts other
pending chats. Reduced motion keeps the badge and click action available.

1. With Python 3 installed, run the bundled helper from your cloned repository:

   ```sh
   ./bin/mini-alita-codex-hook --init
   ./bin/mini-alita-codex-hook --print-config
   ```

2. Add the printed hook groups to the existing `hooks` object in your user
   `hooks.json` (`$CODEX_HOME/hooks.json`, normally `~/.codex/hooks.json`).
   Append the Mini Alita handlers to any existing event arrays.
3. Review and trust the new handlers in **Settings → Hooks** in the ChatGPT
   desktop app or with `/hooks` in Codex CLI. Turn on **Codex approval alerts**
   in the Mini Alita widget settings.

Use the same account and `XDG_STATE_HOME` for Codex and Ryoku. This integration
covers local sessions that emit the documented `PermissionRequest` hook. It
does not detect chat questions, cloud tasks, or prompts outside that hook.
Use Codex itself to approve or deny requests.

## Data and capabilities

Without the optional integration, Mini Alita reads its bundled frames and
widget settings. With it enabled, the widget also reads a small local status
file. Only an explicit click opens a validated `codex://threads/…` link.
Ryoku stores placement and settings. The widget starts no background commands.

The separately configured hook stores the session and turn IDs, the working
directory's basename, the tool name, and timestamps under
`$XDG_STATE_HOME/ryoku/plugins/mini-alita/` (default
`~/.local/state/ryoku/plugins/mini-alita/`). It writes no chat text, commands,
tool arguments, or transcripts, makes no network requests, and returns no
approval decision. Notices expire after 12 hours. Resolving a matching tool
request, ending its turn, or submitting a new prompt clears the notice.

[Codex Hooks](https://learn.chatgpt.com/docs/hooks) ·
[ChatGPT deep links](https://learn.chatgpt.com/docs/app/commands#deep-links)

The source code is MIT-licensed. The animation frames depict the submitter's
custom Mini Alita companion and are bundled with the widget. See
[ASSETS.md](ASSETS.md) for attribution and scope.
