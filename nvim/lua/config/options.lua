local o = vim.opt

o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400

o.number = true
o.cursorline = true
o.cursorlineopt = "number"
o.signcolumn = "yes:1"
o.statuscolumn = "%s%=%l   "
o.numberwidth = 5
o.fillchars = { eob = " ", fold = " ", diff = " " }
o.winbar = " "
o.laststatus = 3
o.cmdheight = 0
o.showmode = false
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.linebreak = true
o.splitright = true
o.splitbelow = true
o.winborder = "rounded"

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text", "gitcommit" },
  callback = function() vim.opt_local.wrap = true end,
})

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  signs = false,
  virtual_text = { current_line = true, prefix = "●", spacing = 3 },
  float = { border = "rounded" },
})
