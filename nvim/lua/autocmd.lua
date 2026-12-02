local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

augroup("ableton", { clear = true })
augroup("max/msp", { clear = true })

----------

autocmd({ "BufReadPre", "FileReadPre" }, {
  group = "ableton",
  pattern = "*.adg",
  command = "setlocal bin",
})

autocmd({ "BufReadPost", "FileReadPost"}, {
  group = "ableton",
  pattern = "*.adg",
  callback = function(args)
    local func = args.event == "FileAppendPre" and "gzip#appre" or "gzip#read"
    vim.call(func, "gzip --decompress --no-name --suffix .adg")
  end,
})

autocmd({ "BufWritePost", "FileWritePost", "FileAppendPost" }, {
  group = "ableton",
  pattern = "*.adg",
  callback = function()
    vim.call("gzip#write", "gzip --best --suffix .adg")
  end,
})

---------

autocmd("VimResized", {
  desc = "Automatically resize the window splits when resizing the window",
  command = "wincmd =",
  pattern = "*",
})

autocmd("QuickFixCmdPost", {
  desc = "Automatically open quickfix on :make",
  command = "cwindow",
  pattern = "[^l]*",
  nested = true,
})

autocmd("QuickFixCmdPost", {
  desc = "Automatically open quickfix on :make",
  command = "lwindow",
  pattern = "l*",
  nested = true,
})

autocmd("LspAttach", {
  desc = "LSP Formatting",
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buffer)
    end
    if client:supports_method("textDocument/formatting") then
      autocmd("BufWritePre", {
        buffer = event.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = event.buf, id = client.id, timeout_ms = 1000 })
        end
      })
    end
  end,
})

autocmd("BufWritePre", {
  desc = "Create a directory when saving a file if the path doesn't exist",
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then return end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end
})

autocmd("FileType", {
  pattern = package.loaded.filetype,
  callback = function() vim.treesitter.start() end,
})

autocmd("FileType", {
  group = "max/msp",
  pattern = { "jitter-xml-shader" },
  callback = function() vim.treesitter.start() end,
})

autocmd({"User"}, {
  desc = "Build custom languages for nvim-treesitter",
  pattern = "TSUpdate",
  callback = function()
    require("nvim-treesitter.parsers").hexpat = {
      install_info = {
        url = 'https://github.com/jtkot/tree-sitter-hexpat.git',
        branch = 'main',
        files = { 'src/parser.c' },
        generate = true,
        generate_from_json = true,
      }
    }
  end,
})

autocmd("InsertEnter", {
  desc = "Lazy Load blink complete",
  once = true,
  pattern = "*",
  callback = function()
    require("blink.cmp").setup({
      keymap = { preset = "super-tab" },
      sources = { "lsp", "snippets", "buffer" },
    })
  end,
})
