-- Pick-then-grep chain: stage 1 picks a file or directory with find_files,
-- stage 2 greps only inside it via live_grep's search_dirs.
--
-- fd lists directories (no --type f) and emits absolute paths with a trailing
-- "/" on dirs, which live_grep accepts in search_dirs unchanged. Without fd we
-- omit find_command so telescope falls back to its rg --files default: the chain
-- still works, only directories cannot be picked.
local M = {}

function M.grep_in_selection()
  -- Read the cursor word before stage 1 steals the cursor into its prompt.
  local word = vim.fn.expand("<cword>")
  local cwd = vim.fn.getcwd()

  local builtin = require("telescope.builtin")
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local opts = { cwd = cwd }
  if require("config.exe").has("fd") then
    opts.find_command = { "fd", "--color", "never", "--hidden", "--exclude", ".git" }
  end

  opts.attach_mappings = function(prompt_bufnr, _)
    actions.select_default:replace(function()
      local entry = action_state.get_selected_entry()
      local path = entry and entry.path
      actions.close(prompt_bufnr)
      if not path then
        return
      end
      -- Schedule so live_grep starts after stage 1 has fully torn down.
      vim.schedule(function()
        builtin.live_grep({
          cwd = cwd,
          search_dirs = { path },
          default_text = word,
          prompt_title = "Grep in " .. vim.fs.basename(vim.fs.normalize(path)),
        })
      end)
    end)
    return true
  end

  builtin.find_files(opts)
end

return M
