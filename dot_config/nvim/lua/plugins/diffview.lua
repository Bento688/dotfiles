return {
  {
    "sindrets/diffview.nvim",
    event = "VeryLazy",
    opts = function()
      local paused_images

      return {
        hooks = {
          view_enter = function()
            local image = package.loaded.image
            if image and image.is_enabled() then
              paused_images = image
              image.disable()
            end
          end,
          view_leave = function()
            -- Wait for the tab switch before restoring image previews.
            vim.schedule(function()
              if paused_images and not require("diffview.lib").get_current_view() then
                paused_images.enable()
                paused_images = nil
              end
            end)
          end,
        },
      }
    end,
  }
}
