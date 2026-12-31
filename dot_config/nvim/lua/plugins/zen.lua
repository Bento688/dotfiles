return {
  "folke/zen-mode.nvim",
  cmd = "ZenMode",
  keys = {
    {
      "<leader>z",
      "<cmd>ZenMode<cr>",
      desc = "Toggle Zen Mode",
    },
  },
  opts = {
    window = {
      width = 90,
      height = 1,
      backdrop = 1,
    },
    plugins = {
      twilight = { enabled = false },
      options = {
        laststatus = 3,
      },
    },
  },
}
