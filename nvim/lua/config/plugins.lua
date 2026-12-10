vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.schedule(function() vim.cmd("TSUpdate") end)
    end
  end,
})

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh("navarasu/onedark.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("lewis6991/gitsigns.nvim"),
  gh("folke/which-key.nvim"),
  gh("folke/snacks.nvim"),
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("stevearc/conform.nvim"),
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
  gh("mason-org/mason-lspconfig.nvim"),
  gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
}, { confirm = false })

local parsers = {
  "bash", "css", "go", "html", "javascript", "json", "lua", "markdown", "markdown_inline",
  "python", "rust", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml",
}
require("nvim-treesitter").install(parsers)
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "▁" },
    topdelete = { text = "▔" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
})

require("snacks").setup({
  picker = { enabled = true, layout = { preset = "select" } },
  indent = { enabled = true, animate = { enabled = false }, scope = { enabled = false } },
  notifier = { enabled = true, style = "compact", top_down = true },
})

require("which-key").setup({ preset = "helix", delay = 300 })

require("blink.cmp").setup({
  keymap = { preset = "default" },
  completion = { documentation = { auto_show = true, auto_show_delay_ms = 300 } },
  signature = { enabled = true },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})

require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = {
    "lua_ls", "ts_ls", "gopls", "rust_analyzer", "basedpyright", "ruff", "taplo",
    "stylua", "prettier",
  },
})
vim.lsp.config("lua_ls", {
  settings = { Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } } },
})
require("mason-lspconfig").setup()

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    json = { "prettier" },
    markdown = { "prettier" },
    css = { "prettier" },
    yaml = { "prettier" },
    go = { "gofmt" },
    rust = { "rustfmt" },
    python = { "ruff_format" },
    toml = { "taplo" },
  },
  formatters = {
    prettier = { require_cwd = true },
    stylua = { require_cwd = true },
  },
  format_on_save = { timeout_ms = 1000, lsp_format = "never" },
})
