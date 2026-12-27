# huss-huss.nvim

![Huss Huss Huss](assets/images/huss-huss-huss.png)

Neovim plugin that plays `huss-huss-huss` sound and displays an animated image when you press `Enter` in Insert mode.

## Requirements

- Neovim version 0.13+ (so that it supports vim.ui.img)
- A terminal that supports the Kitty graphics protocol to display the image
- An MP3 player: the plugin checks for `mpv`, `ffplay`, `cvlc`, then `vlc`. If you use a different player, configure it [here](#configuration).

## Installation

Install with your plugin manager and call the setup function:

```lua
-- for vim.pack
vim.pack.add({
  "https://github.com/kebiBGit/huss-huss.nvim",
})

require("huss_huss").setup()
```

The plugin is active after `setup()`. Use `:HussHussDisable` to disable it and `:HussHussEnable` to enable it back.

## Configuration

All options are optional. The plugin uses its bundled sound and image in `assets/`, detects an audio player, and defaults to an image size of 5 columns by 2 rows.

```lua
require("huss_huss").setup({
  sound_command = { "mpv", "--no-video" },
  sound_dir = "/path/to/sound.mp3",
  image_dir = "/path/to/image.png",
  image_height = 2,
  image_width = 5,
})
```

- `sound_command`: a list containing the audio player executable and its arguments.
- `sound_dir` and `image_dir`: readable paths to your sound and image files.
- `image_width` and `image_height`: positive integers specifying the image size in terminal columns and rows.

This plugin is inspired by the [Huss Huss VS Code extension](https://marketplace.visualstudio.com/items?itemName=CodeNHeels.huss-huss).
