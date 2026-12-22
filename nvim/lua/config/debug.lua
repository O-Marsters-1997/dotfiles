local dap = require("dap")
local widgets = require("dap.ui.widgets")

dap.adapters.delve = {
  type = "server",
  port = "${port}",
  executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
}

dap.adapters.lldb = { type = "executable", command = "xcrun", args = { "lldb-dap" }, name = "lldb" }

dap.configurations.go = {
  { type = "delve", name = "Debug package", request = "launch", program = "${fileDirname}" },
  { type = "delve", name = "Debug test (package)", request = "launch", mode = "test", program = "${fileDirname}" },
  { type = "delve", name = "Debug main module", request = "launch", program = "${workspaceFolder}" },
  { type = "delve", name = "Attach to process", request = "attach", mode = "local", processId = require("dap.utils").pick_process },
}

local lldb_launch = {
  type = "lldb",
  name = "Launch binary",
  request = "launch",
  cwd = "${workspaceFolder}",
  program = function()
    return vim.fn.input("Binary: ", vim.fn.getcwd() .. "/target/debug/", "file")
  end,
  args = function()
    return vim.split(vim.fn.input("Args: "), " ", { trimempty = true })
  end,
  stopOnEntry = false,
}
dap.configurations.rust = { lldb_launch }
dap.configurations.c = { lldb_launch }
dap.configurations.cpp = { lldb_launch }

dap.adapters["pwa-node"] = {
  type = "server",
  host = "127.0.0.1",
  port = "${port}",
  executable = {
    command = "node",
    args = { vim.fn.stdpath("data") .. "/js-debug/src/dapDebugServer.js", "${port}", "127.0.0.1" },
  },
}
dap.adapters.node = vim.tbl_extend("force", dap.adapters["pwa-node"], {
  enrich_config = function(config, on_config)
    on_config(vim.tbl_extend("force", config, { type = "pwa-node" }))
  end,
})

local js = {
  { type = "pwa-node", name = "Launch file", request = "launch", program = "${file}", cwd = "${workspaceFolder}" },
  { type = "pwa-node", name = "Attach to process", request = "attach", processId = require("dap.utils").pick_process, cwd = "${workspaceFolder}" },
  { type = "pwa-node", name = "Attach to :9229", request = "attach", port = 9229, cwd = "${workspaceFolder}" },
}
for _, ft in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
  dap.configurations[ft] = js
end

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
vim.fn.sign_define("DapLogPoint", { text = "◇", texthl = "DiagnosticInfo" })
vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

require("nvim-dap-virtual-text").setup({ commented = false })

local hover_saved = {}
local function hover_map(buf)
  if hover_saved[buf] or not vim.api.nvim_buf_is_valid(buf) then return end
  hover_saved[buf] = vim.fn.maparg("K", "n", false, true)
  vim.keymap.set("n", "K", widgets.hover, { buffer = buf, desc = "Inspect value" })
end
local hover_group = vim.api.nvim_create_augroup("dap-hover", {})
dap.listeners.after.event_initialized.hover = function()
  vim.api.nvim_create_autocmd("BufEnter", { group = hover_group, callback = function(ev) hover_map(ev.buf) end })
  for _, win in ipairs(vim.api.nvim_list_wins()) do hover_map(vim.api.nvim_win_get_buf(win)) end
end
local session_end = vim.schedule_wrap(function()
  if dap.session() then return end
  local virtual_text = require("nvim-dap-virtual-text/virtual_text")
  virtual_text.clear_virtual_text()
  virtual_text.clear_last_frames()
  vim.api.nvim_clear_autocmds({ group = hover_group })
  for buf, saved in pairs(hover_saved) do
    if vim.api.nvim_buf_is_valid(buf) then
      pcall(vim.keymap.del, "n", "K", { buffer = buf })
      if saved.buffer == 1 then vim.api.nvim_buf_call(buf, function() vim.fn.mapset("n", false, saved) end) end
    end
  end
  hover_saved = {}
end)
dap.listeners.after.event_terminated.hover = session_end
dap.listeners.after.event_exited.hover = session_end
dap.listeners.after.disconnect.hover = session_end

local sidebar = function(kind)
  local bar
  return function()
    bar = bar or widgets.sidebar(widgets[kind], { width = 50 })
    bar.toggle()
  end
end

local map = vim.keymap.set
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>dB", function() dap.set_breakpoint(vim.fn.input("Condition: ")) end, { desc = "Conditional breakpoint" })
map("n", "<leader>dL", function() dap.set_breakpoint(nil, nil, vim.fn.input("Log message: ")) end, { desc = "Log point" })
map("n", "<leader>dX", dap.clear_breakpoints, { desc = "Clear breakpoints" })
map("n", "<leader>dc", dap.continue, { desc = "Start / continue" })
map("n", "<leader>dl", dap.run_last, { desc = "Run last" })
map("n", "<leader>dn", dap.step_over, { desc = "Step over" })
map("n", "<leader>di", dap.step_into, { desc = "Step into" })
map("n", "<leader>do", dap.step_out, { desc = "Step out" })
map("n", "<leader>dC", dap.run_to_cursor, { desc = "Run to cursor" })
map("n", "<leader>dq", dap.terminate, { desc = "Terminate" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "REPL" })
map({ "n", "v" }, "<leader>dh", widgets.hover, { desc = "Inspect value" })
map("n", "<leader>ds", sidebar("scopes"), { desc = "Scopes" })
map("n", "<leader>df", sidebar("frames"), { desc = "Frames" })

require("which-key").add({ { "<leader>d", group = "debug" } })
