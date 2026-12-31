-- harpoon list in a telescope picker, and its keymaps
local harpoon = require('harpoon')
harpoon:setup()

local conf = require('telescope.config').values

local toggle_telescope = function(harpoon_files)
  local file_paths = {}
  for _, item in ipairs(harpoon_files.items) do
    table.insert(file_paths, item.value)
  end

  require('telescope.pickers').new({}, {
    prompt_title = "Harpoon",
    finder = require('telescope.finders').new_table({
      results = file_paths,
    }),
    previewer = conf.file_previewer({}),
    sorter = conf.generic_sorter({}),
  }):find()
end

local nmap = function(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { desc = desc })
end

nmap('<leader>hh', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
nmap('<leader>ha', function() harpoon:list():add() end, "Add buffer to harpoon list")

nmap('<leader>h1', function() harpoon:list():select(1) end, "Harpoon buffer 1")
nmap('<leader>h2', function() harpoon:list():select(2) end, "Harpoon buffer 2")
nmap('<leader>h3', function() harpoon:list():select(3) end, "Harpoon buffer 3")
nmap('<leader>h4', function() harpoon:list():select(4) end, "Harpoon buffer 4")
