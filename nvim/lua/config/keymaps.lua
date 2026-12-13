-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
local wk = require("which-key")
local general = require("utils.general")

-- LazyVim and plugin defaults can be conditional or absent on another host.
local function delete_default(mode, lhs)
  if vim.fn.maparg(lhs, mode) ~= "" then
    vim.keymap.del(mode, lhs)
  end
end

-- Delete some default keymaps
delete_default("n", "<leader>K")
delete_default("n", "<leader>L")
delete_default("n", "<leader>-")
delete_default("n", "<leader>|")
delete_default("n", "<leader>/")
delete_default("n", "<leader>bb")
delete_default("n", "<leader>bo")
delete_default("n", "<leader>l")
delete_default("n", "<leader>fb")
delete_default("n", "<leader>fB")
delete_default("n", "<leader>ft")
delete_default("n", "<leader>fT")
delete_default("n", "<leader>fg")
delete_default("n", "<leader>fF")
delete_default("n", "<leader>gf")
delete_default("n", "<leader>gG")
delete_default("n", "<leader>gL")
delete_default("n", "<leader>sG")
delete_default("n", "<leader>sW")
delete_default("n", "<leader><tab>o")
delete_default("n", "<C-/>")
delete_default("n", "<C-_>")
delete_default("t", "<C-/>")
delete_default("t", "<C-_>")

-- General
vim.keymap.set("i", "kj", "<esc>")
vim.keymap.set("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit" })

vim.keymap.set("i", "<C-Del>", function()
  local col = vim.fn.col(".")
  local line = vim.fn.getline(".")
  -- If at the end of the line, delete to the start of the next line
  if col > #line then
    return vim.api.nvim_replace_termcodes("<C-o>J", true, true, true)
  else
    return vim.api.nvim_replace_termcodes("<C-o>dw", true, true, true)
  end
end, { expr = true, desc = "Delete word forward" })
vim.keymap.set({ "n", "x" }, "gg", "mggg", { desc = "Go to top of file" })
vim.keymap.set({ "n", "x" }, "G", "mgG", { desc = "Go to bottom of file" })
vim.keymap.set("v", "A", "<Esc>ggVG$", { desc = "Select all" })
vim.keymap.set("n", "<leader>fs", "<cmd>w<cr><esc>", { desc = "Save File" })
vim.keymap.set("n", "q", "<nop>", { noremap = true }) -- unmap q because its too easy to hit by accident
vim.keymap.set("n", "Q", "q", { noremap = true, desc = "Record macro" }) -- remap Q to record macros
vim.keymap.set("n", "<leader>cq", general.add_current_line_to_qf, { noremap = true, desc = "Add to quickfix" })
vim.keymap.set("n", "<M-q>", "Q", { noremap = true, desc = "Replay last register" })

-- Windows
vim.keymap.set("n", "<leader>wD", "<C-W>o", { desc = "Delete other windows" })
vim.keymap.set("n", "<leader>wo", "<C-W>p", { desc = "Other window" })

-- Tabs
vim.keymap.set("n", "<leader><tab>n", "<cmd>tabedit<cr>", { desc = "New Tab" })
vim.keymap.set("n", "<leader><tab>D", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })

-- Terminals
vim.keymap.set({ "t" }, "<esc>", "<C-\\><C-n>", { silent = true })
vim.keymap.set({ "t", "i" }, "<C-h>", "<C-\\><C-n><C-w>h", { silent = true })
vim.keymap.set({ "t", "i" }, "<C-j>", "<C-\\><C-n><C-w>j", { silent = true })
vim.keymap.set({ "t", "i" }, "<C-k>", "<C-\\><C-n><C-w>k", { silent = true })
vim.keymap.set({ "t", "i" }, "<C-l>", "<C-\\><C-n><C-w>l", { silent = true })

-- Tools
wk.add({ "<leader>z", group = "tools", icon = "" })
vim.keymap.set("n", "<leader>zl", "<cmd>Lazy<cr>", { desc = "Lazy" })
vim.keymap.set("n", "<leader>zm", "<cmd>Mason<cr>", { desc = "Mason" })
vim.keymap.set("n", "<leader>zh", "<cmd>LazyHealth<cr>", { desc = "Health" })
vim.keymap.set("n", "<leader>zL", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP Info" })
vim.keymap.set("n", "<leader>zr", function()
  if vim.fn.exists(":lsp") ~= 2 then
    vim.cmd("LspRestart")
    return
  end

  -- Keep restarting all active servers, including those in other buffers.
  local active_servers = {}
  for _, client in ipairs(vim.lsp.get_clients()) do
    active_servers[client.name] = true
  end
  local names = vim.tbl_keys(active_servers)
  if #names > 0 then
    vim.cmd.lsp({ "restart", unpack(names) })
  end
end, { desc = "Restart LSP" })
vim.keymap.set("n", "<leader>zc", "<cmd>CccPick<cr>", { desc = "Color Picker" })
