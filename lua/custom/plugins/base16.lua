-- base16-nvim is the engine behind the `matugen` colorscheme (colors/matugen.lua).
-- It must NOT apply a theme itself: doing so at boot painted the Matugen palette
-- over whatever custom.colorscheme-persist had just restored. Startup theme
-- selection (including the Matugen/habamax fallback) lives in colorscheme-persist.
return {
  'RRethy/base16-nvim',
  lazy = false,
  priority = 1000,
}
