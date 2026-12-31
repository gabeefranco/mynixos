vim.api.nvim_create_autocmd("FileType", {
  pattern = "nix",
  callback = function(args)
    -- schedule: roda depois do treesitter setar o indentexpr dele
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.bo[args.buf].indentexpr = "GetNixIndent()"
      end
    end)
  end,
})

-- format on save for servers that support it
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client:supports_method('textDocument/willSaveWaitUntil')
        and client:supports_method('textDocument/formatting') then
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})

vim.lsp.config('jdtls', {
  root_dir = function(bufnr, on_dir)
    on_dir(vim.fs.root(bufnr, { 'mvnw', 'gradlew', 'settings.gradle', 'pom.xml', 'build.gradle', '.git' }))
  end,
  on_init = function(client)
    client.server_capabilities.semanticTokensProvider = nil
  end,
})
