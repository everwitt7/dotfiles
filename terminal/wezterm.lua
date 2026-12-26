local wezterm = require 'wezterm'

-- Light terminal schemes keep the ANSI "white"/"bright white"/"bright black"
-- slots near-white, so tools that print those colors (Claude Code's dim and
-- highlighted text) are unreadable on the light background. Darken any slot
-- that falls below a 4.5:1 contrast ratio against the background.
local function fix_light_scheme(name)
  local scheme = wezterm.color.get_builtin_schemes()[name]
  local bg = wezterm.color.parse(scheme.background)
  local function ensure_readable(color, min_ratio)
    local c = wezterm.color.parse(color)
    while bg:contrast_ratio(c) < min_ratio do
      c = c:darken(0.1):desaturate(0.05)
    end
    return tostring(c)
  end
  scheme.foreground = ensure_readable(scheme.foreground, 4.5)
  for i = 1, 8 do
    -- slots 1/8 are black/white: full text contrast; colors just need legibility
    local min_ratio = (i == 1 or i == 8) and 4.5 or 3.0
    scheme.ansi[i] = ensure_readable(scheme.ansi[i], min_ratio)
    scheme.brights[i] = ensure_readable(scheme.brights[i], min_ratio)
  end
  return scheme
end

local custom_schemes = {
  ['Estuary Light (readable)'] = fix_light_scheme('Atelier Estuary Light (base16)'),
  ['Belafonte Day (readable)'] = fix_light_scheme('Belafonte Day'),
}

local color_schemes = {
  -- "Catppuccin Mocha",
  -- "Gruvbox (Gogh)",
  -- "Selenized Light (Gogh)",
  -- 'Estuary Light (readable)',
  'Belafonte Day (readable)',
  -- 'Bespin (base16)',
  'Nova (base16)',
}

local current_scheme_index = 1

wezterm.on("toggle-color-scheme", function(window, pane)
  current_scheme_index = current_scheme_index % #color_schemes + 1
  window:set_config_overrides({
    color_scheme = color_schemes[current_scheme_index]
  })
end)

local config = {
  -- font
  font = wezterm.font('Zed Mono'),
  font_size = 14.0,
  adjust_window_size_when_changing_font_size = false,

  -- Set the color scheme
  color_schemes = custom_schemes,
  color_scheme = color_schemes[current_scheme_index],

  -- Set maximum frame rate to 120 FPS
  max_fps = 120,

  -- Set the window decorations and initial size
  window_decorations = "RESIZE",
  initial_cols = 240,
  initial_rows = 55,

  window_close_confirmation = "NeverPrompt",

  keys = {
    -- Move left by word (Alt + Left Arrow)
    {key="LeftArrow", mods="ALT", action=wezterm.action{SendString="\x1bb"}},
    -- Move right by word (Alt + Right Arrow)
    {key="RightArrow", mods="ALT", action=wezterm.action{SendString="\x1bf"}},
    -- Auto rotate through terminal color scheme
    {key="T", mods="CMD|SHIFT", action=wezterm.action{EmitEvent="toggle-color-scheme"}},
    -- Quit without asking for confirmation
    {key="w", mods="CMD", action=wezterm.action.CloseCurrentTab { confirm = false }},
  }
}

-- Raycast maps Caps Lock to Control+Option+Command. Translate Hyper+A-Z
-- to the standard Control+A-Z bytes for tmux and terminal applications.
for code = 1, 26 do
  table.insert(config.keys, {
    key = string.char(96 + code),
    mods = "CTRL|ALT|CMD",
    action = wezterm.action{SendString=string.char(code)},
  })
end

return config
