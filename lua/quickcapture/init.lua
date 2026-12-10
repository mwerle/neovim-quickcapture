-- quickcapture.lua
-- A tiny plugin to capture command-output into a scratch buffer
local M = {}
local buf, ns = nil, vim.api.nvim_create_namespace("quickcapture")

local config = {
    command = "QC",
    height = 10,
    focus = true,
    keymaps = {
        prompt = "<leader>qc",
        toggle = "<leader>qt",
        last = false,
    },
}

local function ensure_buf()
    if not buf or not vim.api.nvim_buf_is_valid(buf) then
        buf = vim.api.nvim_create_buf(false, true)
        vim.bo[buf].buftype = "nofile"
        vim.bo[buf].filetype = "quickcapture"
        vim.api.nvim_buf_set_name(buf, "[QuickCapture]")
        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true, desc = "Close QuickCapture" })
    end
    return buf
end

local function show_win(should_focus)
    ensure_buf()
    local win = vim.fn.bufwinid(buf)
    if win == -1 then
        vim.cmd("botright " .. config.height .. "split")
        win = vim.api.nvim_get_current_win()
        vim.api.nvim_win_set_buf(win, buf)
        vim.wo[win].number = false
        vim.wo[win].relativenumber = false
        vim.wo[win].signcolumn = "no"
    end
    if should_focus then
        vim.api.nvim_set_current_win(win)
        vim.api.nvim_win_set_cursor(win, { 1, 0 })
    end
end

function M.prompt()
    vim.api.nvim_feedkeys(":" .. config.command .. " ", "n", false)
end

function M.toggle()
    if buf and vim.api.nvim_buf_is_valid(buf) then
        local win = vim.fn.bufwinid(buf)
        if win ~= -1 then
            vim.api.nvim_win_close(win, true)
            return
        end
    end
    show_win(config.focus)
end

function M.run(cmd)
    if not cmd or cmd == "" then return end

    if cmd:match("^!") then
        local lines = vim.fn.systemlist(cmd:sub(2))
        if #lines == 0 or (#lines == 1 and lines[1] == "") then return end
        ensure_buf()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        show_win(config.focus)
        return
    end

    local lines, marks, row = { "" }, {}, 0
    vim.ui_attach(ns, { ext_messages = true }, function(ev, ...)
        if ev ~= "msg_show" then return end
        if row > 0 or #lines[1] > 0 then
            row = row + 1
            lines[row + 1] = ""
        end
        for _, chunk in ipairs(select(2, ...)) do
            local attr, parts = chunk[1], vim.split(chunk[2], "\n", { plain = true })
            for i, part in ipairs(parts) do
                if i > 1 then
                    row = row + 1
                    lines[row + 1] = ""
                end
                local col = #lines[row + 1]
                lines[row + 1] = lines[row + 1] .. part
                if attr > 0 and #part > 0 then
                    table.insert(marks, { row, col, col + #part, attr })
                end
            end
        end
    end)

    pcall(vim.cmd, cmd)

    vim.schedule(function()
        vim.ui_detach(ns)
        if #lines == 1 and lines[1] == "" then return end

        ensure_buf()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        for _, m in ipairs(marks) do
            local hl = "QuickCapture" .. m[4]
            if vim.fn.hlexists(hl) == 0 then
                vim.api.nvim_set_hl(0, hl, vim.api.nvim_get_hl(0, { id = m[4] }))
            end
            vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = hl })
        end
        show_win(config.focus)
    end)
end

function M.run_last()
    local escaped = vim.pesc(config.command)
    local run_prefix = "^" .. escaped .. "%s+"

    for i = -1, -vim.fn.histnr(":"), -1 do
        local entry = vim.fn.histget(":", i)
        if entry ~= "" and not entry:match("^" .. escaped .. "Last%s*$") and not entry:match("^" .. escaped .. "Toggle%s*$") then
            M.run((entry:gsub(run_prefix, "")))
            return
        end
    end
end

function M.setup(opts)
    config = vim.tbl_deep_extend("force", config, opts or {})
    M._config = config

    if config.command and config.command ~= "" then
        vim.api.nvim_create_user_command(config.command, function(c)
            M.run(c.args)
        end, { nargs = "+", complete = "command", desc = "Capture Ex or shell command output" })

        vim.api.nvim_create_user_command(config.command .. "Toggle", function()
            M.toggle()
        end, { desc = "Toggle QuickCapture output window" })

        vim.api.nvim_create_user_command(config.command .. "Last", function()
            M.run_last()
        end, { desc = "Re-run last Ex command in QuickCapture" })
    end

    if config.keymaps then
        if config.keymaps.prompt then
            vim.keymap.set("n", config.keymaps.prompt, "<Plug>(QuickCapture)", { desc = "QuickCapture prompt" })
        end
        if config.keymaps.toggle then
            vim.keymap.set("n", config.keymaps.toggle, "<Plug>(QuickCaptureToggle)", { desc = "QuickCapture toggle" })
        end
        if config.keymaps.last then
            vim.keymap.set("n", config.keymaps.last, "<Plug>(QuickCaptureLast)", { desc = "QuickCapture run last" })
        end
    end
end

return M

