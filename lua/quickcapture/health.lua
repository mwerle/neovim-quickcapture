local M = {}

function M.check()
    vim.health.start("quickcapture.nvim")

    -- 1. Check Neovim version (requires 0.9+ for nvim_get_hl and ui_attach)
    if vim.fn.has("nvim-0.9.0") == 1 then
        vim.health.ok("Neovim >= 0.9.0 detected")
    else
        vim.health.error("Neovim >= 0.9.0 is required for vim.ui_attach and nvim_get_hl")
    end

    -- 2. Check if setup() was called and verify command registrations
    local ok, qc = pcall(require, "quickcapture")
    if not ok then
        vim.health.error("Failed to load quickcapture module")
        return
    end

    if qc._config then
        local cmd = qc._config.command
        if cmd and cmd ~= "" and vim.fn.exists(":" .. cmd) == 2 then
            vim.health.ok(string.format("Commands registered: :%s, :%sToggle, :%sLast", cmd, cmd, cmd))
        else
            vim.health.warn("setup() initialized, but no valid user commands are registered")
        end

        -- 3. Check configured keymaps
        local km = qc._config.keymaps
        if km == false then
            vim.health.info("Default keymaps are disabled (keymaps = false)")
        elseif type(km) == "table" then
            for action, lhs in pairs(km) do
                if lhs and lhs ~= "" then
                    if vim.fn.maparg(lhs, "n") ~= "" then
                        vim.health.ok(string.format("Keymap [%s] mapped to '%s'", action, lhs))
                    else
                        vim.health.warn(string.format("Keymap [%s] ('%s') is not mapped in normal mode", action, lhs))
                    end
                end
            end
        end
    else
        vim.health.warn("setup() has not been called yet; user commands and keymaps are not registered")
    end

    -- 4. Check clipboard provider (helpful for GUI mouse-copy workflows)
    if vim.fn.has("clipboard") == 1 then
        vim.health.ok("System clipboard support is available")
    else
        vim.health.warn("No clipboard provider detected (install wl-clipboard, xclip, or pbcopy to copy to OS clipboard)")
    end
end

return M

