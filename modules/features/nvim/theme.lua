-- themeset and the theme feature write "dark" or "light" to this file
local function read_theme()
  local f = io.open(vim.fn.stdpath("config") .. "/theme", "r")
  if not f then return "dark" end
  local t = vim.trim(f:read("*l") or ""):lower()
  f:close()
  return t == "light" and "light" or "dark"
end
vim.o.background = read_theme()
vim.o.termguicolors = true
require("solarized").setup({})
vim.cmd.colorscheme("solarized")
