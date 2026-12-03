-- Pick-then-grep chain: stage 1 picks files and/or directories with find_files,
-- stage 2 greps only inside them via live_grep's search_dirs.
--
-- Stage 1 keeps telescope's defaults, so <Tab> (toggle_selection) marks entries
-- into the multi-select state; every marked entry is honored, not just the
-- cursor row. With nothing marked it falls back to the entry under the cursor.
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
      local picker = action_state.get_current_picker(prompt_bufnr)
      -- Read the multi-selection before closing: teardown clears picker state.
      local paths = {}
      if picker then
        for _, entry in ipairs(picker:get_multi_selection()) do
          if entry.path then
            paths[#paths + 1] = entry.path
          end
        end
      end
      if #paths == 0 then
        local entry = action_state.get_selected_entry()
        if entry and entry.path then
          paths[1] = entry.path
        end
      end
      actions.close(prompt_bufnr)
      if #paths == 0 then
        return
      end
      local title
      if #paths == 1 then
        title = "Grep in " .. vim.fs.basename(vim.fs.normalize(paths[1]))
      else
        title = string.format("Grep in %d paths", #paths)
      end
      -- Schedule so live_grep starts after stage 1 has fully torn down.
      vim.schedule(function()
        builtin.live_grep({
          cwd = cwd,
          search_dirs = paths,
          default_text = word,
          prompt_title = title,
        })
      end)
    end)
    return true
  end

  builtin.find_files(opts)
end

return M
