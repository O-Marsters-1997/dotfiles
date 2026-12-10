local map = vim.keymap.set
local pick = function(name, opts) return function() Snacks.picker[name](opts) end end

map({ "n", "i", "v" }, "<C-s>", "<cmd>write<cr><esc>", { desc = "Save" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")

map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<leader>?", pick("keymaps"), { desc = "Keymaps" })
map("n", "<leader>/", pick("grep"), { desc = "Grep" })

map("n", "<leader>ff", pick("files"), { desc = "Files" })
map("n", "<leader>fr", pick("recent"), { desc = "Recent" })
map("n", "<leader>fw", pick("grep_word"), { desc = "Word under cursor" })
map("n", "<leader>fh", pick("help"), { desc = "Help" })

map("n", "<leader>bb", pick("buffers"), { desc = "Switch buffer" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Close buffer" })

map("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next hunk" })
map("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous hunk" })
map("n", "<leader>gp", function() require("gitsigns").preview_hunk() end, { desc = "Preview hunk" })
map("n", "<leader>gr", function() require("gitsigns").reset_hunk() end, { desc = "Reset hunk" })
map("n", "<leader>gb", function() require("gitsigns").blame_line() end, { desc = "Blame line" })
map("n", "<leader>gs", pick("git_status"), { desc = "Changed files" })

map("n", "gd", pick("lsp_definitions"), { desc = "Go to definition" })
map("n", "<leader>lr", vim.lsp.buf.rename, { desc = "Rename" })
map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>ld", pick("diagnostics_buffer"), { desc = "Diagnostics" })
map("n", "<leader>ls", pick("lsp_symbols"), { desc = "Symbols" })
map("n", "<leader>lf", function() require("conform").format({ lsp_format = "fallback" }) end, { desc = "Format" })

require("which-key").add({
  { "<leader>f", group = "find" },
  { "<leader>b", group = "buffers" },
  { "<leader>g", group = "git" },
  { "<leader>l", group = "lsp" },
})
