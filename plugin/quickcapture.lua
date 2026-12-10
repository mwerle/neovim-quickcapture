if vim.g.loaded_quickcapture then
    return
end
vim.g.loaded_quickcapture = 1

vim.keymap.set("n", "<Plug>(QuickCapture)", function()
    require("quickcapture").prompt()
end, { desc = "Prompt for a command to capture in QuickCapture" })

vim.keymap.set("n", "<Plug>(QuickCaptureToggle)", function()
    require("quickcapture").toggle()
end, { desc = "Toggle the QuickCapture output window" })

vim.keymap.set("n", "<Plug>(QuickCaptureLast)", function()
    require("quickcapture").run_last()
end, { desc = "Re-run the last Ex command in QuickCapture" })

