-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- autoset background
if vim.env.TMUX then
  vim.api.nvim_set_hl(0, "Normal", { bg = "#000000" })
end

-- format on save
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(args)
    vim.lsp.buf.format({ bufnr = args.buf, async = false })
  end,
})

-- only jedi_language_server does hover
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and (client.name == "ruff" or client.name == "ty") then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

-- open watch for typst
vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  once = true,
  callback = function(args)
    local pdf = args.file:gsub("%.typ$", ".pdf")
    vim.fn.jobstart({ "typst", "watch", args.file, pdf })
    vim.fn.jobstart({ "sh", "-c", 'until [ -f "' .. pdf .. '" ]; do sleep 0.1; done; exec zathura "' .. pdf .. '"' },
      { detached = true })
  end,
})
