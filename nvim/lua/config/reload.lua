vim.o.autoread = true

local group = vim.api.nvim_create_augroup("herdr_reload", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = group,
  command = "silent! checktime",
})

local poll_for_agent_writes_ms = 1000
vim.fn.timer_start(poll_for_agent_writes_ms, function() vim.cmd("silent! checktime") end, { ["repeat"] = -1 })

vim.api.nvim_create_autocmd("FileChangedShell", {
  group = group,
  callback = function(ev)
    local name = vim.fn.fnamemodify(ev.file, ":t")
    if vim.v.fcs_reason == "deleted" then
      vim.v.fcs_choice = ""
      vim.notify(name .. " was deleted on disk", vim.log.levels.WARN)
    elseif vim.bo[ev.buf].modified then
      vim.v.fcs_choice = ""
      vim.notify(
        name .. " changed on disk. Your edits were kept: :e! takes the new version, :w keeps yours.",
        vim.log.levels.WARN
      )
    else
      vim.v.fcs_choice = "reload"
      vim.notify(name .. " reloaded")
    end
  end,
})
