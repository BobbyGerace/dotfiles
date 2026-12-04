local on_attach = require("config/shared/on_attach")
local capabilities = require('cmp_nvim_lsp').default_capabilities(vim.lsp.protocol.make_client_capabilities())

-- vim.fs.root() only matches literal filenames, so markers like *.sln need a
-- predicate. Patterns are tried in order, so the earlier ones win outright.
local function root_dir_by_pattern(patterns)
  return function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    for _, pattern in ipairs(patterns) do
      local dir = vim.fs.root(fname, function(name) return name:match(pattern) ~= nil end)
      if dir then
        return on_dir(dir)
      end
    end
    on_dir(nil)
  end
end

vim.diagnostic.config({
  virtual_lines = {
   -- Only show virtual line diagnostics for the current cursor line
   current_line = true,
  },
})

-- Go
vim.lsp.config.gopls = {
  cmd = { 'gopls' },
  filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    on_dir(vim.fs.root(fname, 'go.work') or vim.fs.root(fname, 'go.mod') or vim.fs.root(fname, '.git'))
  end,
  on_attach = on_attach,
  capabilities = capabilities,
}
vim.lsp.enable('gopls')

-- Rust
vim.lsp.config.rust_analyzer = {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  on_attach = on_attach,
  capabilities = capabilities,
}

-- Lua Language Server
local lua_ls_binary_path = vim.fn.exepath('lua-language-server')
if lua_ls_binary_path ~= "" then
  local runtime_path = vim.split(package.path, ';')
  table.insert(runtime_path, "lua/?.lua")
  table.insert(runtime_path, "lua/?/init.lua")

  vim.lsp.config.lua_ls = {
    cmd = { lua_ls_binary_path },
    filetypes = { 'lua' },
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
      Lua = {
        runtime = {
          -- Tell the language server which version of Lua you're using (most likely LuaJIT in the case of Neovim)
          version = 'LuaJIT',
          -- Setup your lua path
          path = runtime_path,
        },
        diagnostics = {
          -- Get the language server to recognize the `vim` global
          globals = { 'vim' },
        },
        workspace = {
          -- Make the server aware of Neovim runtime files
          library = vim.api.nvim_get_runtime_file("", true),
        },
        -- Do not send telemetry data containing a randomized but unique identifier
        telemetry = {
          enable = false,
        },
      },
    },
  }
end

-- ESLint
vim.lsp.config.eslint = {
  cmd = { 'vscode-eslint-language-server', '--stdio' },
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  capabilities = capabilities,
}

-- Haskell
vim.lsp.config.hls = {
  cmd = { 'haskell-language-server-wrapper', '--lsp' },
  filetypes = { 'haskell', 'lhaskell' },
  on_attach = on_attach,
  capabilities = capabilities,
}

-- C#
local csharp_ls_path = vim.fn.exepath('csharp-ls')
if csharp_ls_path ~= "" then
  vim.lsp.config.csharp_ls = {
    cmd = { csharp_ls_path },
    cmd_env = { DOTNET_ROOT = '/usr/local/share/dotnet' },
    filetypes = { 'cs' },
    root_dir = root_dir_by_pattern({ '%.sln$', '%.csproj$', '^%.git$' }),
    on_attach = on_attach,
    capabilities = capabilities,
  }
  vim.lsp.enable('csharp_ls')
end

-- F#
local fsautocomplete_path = vim.fn.exepath('fsautocomplete')
if fsautocomplete_path ~= "" then
  -- FSAC 0.83.0 emits a negative semantic-token length (wrapped to ~4.29e9 as uint32)
  -- on incomplete expressions such as `arr[1..x`. The token -> range loop in
  -- vim/lsp/semantic_tokens.lua walks one line per iteration until the length runs
  -- out, so nvim wedges at 100% CPU for minutes. Drop tokens with a bogus length.
  local function scrub_semantic_tokens(result)
    if type(result) ~= 'table' then
      return
    end
    local function scrub(data)
      if type(data) ~= 'table' then
        return
      end
      -- tokens are 5 ints each: delta_line, delta_start, length, type, modifiers
      for i = 3, #data, 5 do
        if data[i] >= 2 ^ 31 then
          data[i] = 0
        end
      end
    end
    scrub(result.data)
    for _, edit in ipairs(result.edits or {}) do
      scrub(edit.data)
    end
  end

  vim.lsp.config.fsautocomplete = {
    cmd = { fsautocomplete_path, '--adaptive-lsp-server-enabled' },
    cmd_env = { DOTNET_ROOT = '/usr/local/share/dotnet' },
    filetypes = { 'fsharp' },
    root_dir = root_dir_by_pattern({ '%.sln$', '%.fsproj$', '^%.git$' }),
    init_options = { AutomaticWorkspaceInit = true },
    settings = {
      FSharp = {
        keywordsAutocomplete = true,
        externalAutocomplete = false,
        unionCaseStubGeneration = true,
        recordStubGeneration = true,
        interfaceStubGeneration = true,
        addFsiWatcher = true,
        enableAnalyzers = true,
        enableReferenceCodeLens = true,
      },
    },
    on_init = function(client)
      local request = client.request
      client.request = function(self, method, params, handler, bufnr, opts)
        if handler and type(method) == 'string' and method:find('semanticTokens', 1, true) then
          local inner = handler
          handler = function(err, result, ctx, cfg)
            scrub_semantic_tokens(result)
            return inner(err, result, ctx, cfg)
          end
        end
        return request(self, method, params, handler, bufnr, opts)
      end
    end,
    on_attach = on_attach,
    capabilities = capabilities,
  }
  vim.lsp.enable('fsautocomplete')
end

-- Tailwind CSS
vim.lsp.config.tailwindcss = {
  cmd = { 'tailwindcss-language-server', '--stdio' },
  filetypes = { 'css', 'scss', 'sass', 'html', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  capabilities = capabilities,
}

vim.diagnostic.config({ severity_sort = true })

local x = vim.diagnostic.severity

vim.diagnostic.config {
  signs  = { text = { [x.ERROR] = ">>", [x.WARN] = ">>", [x.HINT] = ">>", [x.INFO] = ">>" } },
  underline = true
}
