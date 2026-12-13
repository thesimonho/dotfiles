vim.lsp.set_log_level("off") -- Disable LSP logging

return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "postgres-language-server", -- supabase
        "graphql-language-service-cli",
        "vim-language-server",
        "yaml-language-server",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = {
          spacing = 10,
          source = "if_many",
          prefix = "icons",
        },
      },
      inlay_hints = {
        enabled = false,
      },
      codelens = {
        enabled = false,
      },
      servers = {
        ["*"] = {
          keys = {
            { "gr", false },
            {
              "grr",
              function()
                Snacks.picker.lsp_references()
              end,
              desc = "References",
            },
            { "<C-k>", false, mode = "i" },
          },
          capabilities = {
            textDocument = {
              foldingRange = {
                lineFoldingOnly = true,
              },
            },
          },
        },
      },
    },
  },
}
