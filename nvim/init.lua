-- This file simply bootstraps the installation of Lazy.nvim and then calls other files for execution
-- This file doesn't necessarily need to be touched, BE CAUTIOUS editing this file and proceed at your own risk.
local lazypath = vim.env.LAZY or vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not (vim.env.LAZY or (vim.uv or vim.loop).fs_stat(lazypath)) then
  -- stylua: ignore
  local result = vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
  if vim.v.shell_error ~= 0 then
    -- stylua: ignore
    vim.api.nvim_echo({ { ("Error cloning lazy.nvim:\n%s\n"):format(result), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
    vim.fn.getchar()
    vim.cmd.quit()
  end
end

vim.opt.rtp:prepend(lazypath)

-- validate that lazy is available
if not pcall(require, "lazy") then
  -- stylua: ignore
  vim.api.nvim_echo({ { ("Unable to load lazy from: %s\n"):format(lazypath), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
  vim.fn.getchar()
  vim.cmd.quit()
end

require "lazy_setup"
require "polish"


--My Custom Modifications
-- Map Ctrl+N to "run current file" in a terminal split
vim.keymap.set("n", "<C-n>", function()
  -- Detect current buffer's filetype (python, javascript, etc.)
  local ft = vim.bo.filetype

  -- Expand current filename (without extension) — needed for Java "java ClassName"
  local fname = vim.fn.expand("%:r")

  -- Define commands for different filetypes
  local cmd_by_ft = {
    -- Python
    python      = "python3 %",

    -- JavaScript (Node.js)
    javascript  = "node %",

    -- TypeScript (modern Node with tsx loader)
    -- requires: npm install -g tsx
    typescript  = "node %",

    -- Java (compile then run)
    java        = "javac % && java " .. fname,

    -- C (compile to /tmp/a.out then run)
    c           = "gcc % -O2 -o /tmp/a.out && /tmp/a.out",

    -- C++ (compile with C++17, optimize, run)
    cpp         = "g++ % -std=c++17 -O2 -o /tmp/a.out && /tmp/a.out",
  }

  -- Pick the command based on filetype
  local cmd = cmd_by_ft[ft]

  -- If no command found, print a warning
  if not cmd then
    print("⚠ No run command for filetype: " .. ft)
    return
  end

  -- Open a bottom split, resize it, run command in a terminal, then return to code window
  vim.cmd("botright split | resize 6 | terminal " .. cmd)
end, {
  noremap = true,    -- prevent recursive mapping
  silent = true,     -- no command echo
  desc = "Run current file", -- shows up in :map descriptions
})

