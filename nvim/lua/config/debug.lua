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
