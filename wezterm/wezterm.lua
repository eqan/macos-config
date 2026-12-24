local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

config.font = wezterm.font('Menlo')
config.font_size = 14.0
config.line_height = 1.0
config.cell_width = 1.0
config.default_cursor_style = 'SteadyBlock'
config.scrollback_lines = 2000
config.enable_scroll_bar = false
config.audible_bell = 'Disabled'
config.window_padding = { left = 10, right = 10, top = 10, bottom = 10 }
config.window_decorations = 'RESIZE'
config.window_background_opacity = 0.92
config.macos_window_background_blur = 0
config.window_close_confirmation = 'NeverPrompt'
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.send_composed_key_when_left_alt_is_pressed = false
config.send_composed_key_when_right_alt_is_pressed = false

config.color_schemes = {
  ['LARBS Gruvbox Dark'] = {
    foreground = '#ebdbb2',
    background = '#1d2021',
    cursor_bg = '#fbf1c7',
    cursor_fg = '#282828',
    cursor_border = '#fbf1c7',
    selection_bg = '#665c54',
    selection_fg = '#ebdbb2',
    ansi = {
      '#1d2021', '#cc241d', '#98971a', '#d79921',
      '#458588', '#b16286', '#689d6a', '#a89984',
    },
    brights = {
      '#928374', '#fb4934', '#b8bb26', '#fabd2f',
      '#83a598', '#d3869b', '#8ec07c', '#ebdbb2',
    },
  },
}
config.color_scheme = 'LARBS Gruvbox Dark'

config.keys = {
  -- st's Alt+Shift font controls, kept off AeroSpace's Alt+H/J/K/L keys.
  { key = 'UpArrow', mods = 'ALT|SHIFT', action = act.IncreaseFontSize },
  { key = 'DownArrow', mods = 'ALT|SHIFT', action = act.DecreaseFontSize },
  { key = 'Home', mods = 'ALT|SHIFT', action = act.ResetFontSize },

  -- Scrollback bindings that do not collide with the window manager.
  { key = 'PageUp', mods = 'ALT', action = act.ScrollByPage(-1) },
  { key = 'PageDown', mods = 'ALT', action = act.ScrollByPage(1) },
  { key = 'UpArrow', mods = 'CTRL|SHIFT', action = act.ScrollByLine(-1) },
  { key = 'DownArrow', mods = 'CTRL|SHIFT', action = act.ScrollByLine(1) },
  { key = 'UpArrow', mods = 'ALT', action = act.ScrollByLine(-1) },
  { key = 'DownArrow', mods = 'ALT', action = act.ScrollByLine(1) },
  -- Linux st uses Alt+K/J and Alt+U/D; Command is the non-conflicting Mac equivalent.
  -- Three lines per press makes repeated Cmd+J/K scrolling keep up on macOS.
  { key = 'k', mods = 'CMD', action = act.ScrollByLine(-3) },
  { key = 'j', mods = 'CMD', action = act.ScrollByLine(3) },
  { key = 'u', mods = 'CMD', action = act.ScrollByPage(-1) },
  { key = 'd', mods = 'CMD', action = act.ScrollByPage(1) },
  { key = 'UpArrow', mods = 'CMD', action = act.ScrollByLine(-1) },
  { key = 'DownArrow', mods = 'CMD', action = act.ScrollByLine(1) },

  -- Open additional native WezTerm windows from the keyboard.
  { key = 'n', mods = 'CTRL|SHIFT', action = act.SpawnWindow },

  -- Close tabs/windows without WezTerm's process confirmation prompt.
  { key = 'w', mods = 'CMD', action = act.CloseCurrentTab { confirm = false } },
  { key = 'w', mods = 'CTRL|SHIFT', action = act.CloseCurrentTab { confirm = false } },
}

return config
