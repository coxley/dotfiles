local map = vim.api.nvim_set_keymap
local options = { noremap = true, silent = true }

vim.g.mapleader = ','

map('i', 'hh', '<Esc>', options)
map('n', '<leader><leader>n', ':nohl<CR>', options)
map('n', 'Q', ':q<CR>', options)
-- map('n', 'bq', ':BufferClose<CR>', options)
map('n', '<C-s>', ':w<CR>', options)
map('n', '<C-s>', ':w<CR>', options)

-- Expand all buffers into tabs
map('n', '<leader>ba', ':ball<CR>', options)

-- Top/bottom helpers
map('n', '<CR>', 'G', options)
map('n', '<BS>', 'gg', options)

-- Split navigation
map('n', 'vv', ':vnew<CR>', options)
map('n', 'VV', ':vsplit<CR>', options)
map('n', '--', '<C-w>n', options)
map('n', '__', ':split<CR>', options)
map('n', '<C-J>', '<C-W><C-J>', options)
map('n', '<C-K>', '<C-W><C-K>', options)
map('n', '<C-L>', '<C-W><C-L>', options)
map('n', '<C-H>', '<C-W><C-H>', options)

map('v', 'Y', "y']", options)

map('n', 'mt', 'call MoveToNextTab()<CR>', options)
map('n', 'mT', 'call MoveToPrevTab()<CR>', options)

map('n', '<space>', 'za', options)
map('v', '<space>', 'zf', options)

map('n', '<leader>ge', ':GoIfErr<CR>', options)
map('n', '<leader>gr', ':GoGenReturn<CR>', options)

vim.api.nvim_create_user_command("LinkToCode", function(opts)
    local open = false
    local blame = false
    for _, arg in ipairs(opts.fargs) do
        if arg == "open" then
            open = true
        end
        if arg == "blame" then
            blame = true
        end
    end
    require("link2code").run {
        blame = blame,
        open = open,
        line1 = opts.line1,
        line2 = opts.line2,
    }
end, {
    range = true,
    nargs = "*",
})

vim.keymap.set({ "n", "v" }, "<leader><leader>l", ":LinkToCode<CR>", options)
vim.keymap.set({ "n", "v" }, "<leader><leader>b", ":LinkToCode blame<CR>", options)
vim.keymap.set({ "n", "v" }, "<leader>ol", ":LinkToCode open<CR>", options)
vim.keymap.set({ "n", "v" }, "<leader>ob", ":LinkToCode open blame<CR>", options)

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection DOWN" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection UP" })

map('n', '<C-n>', ':cnext<CR>', options)
map('n', '<C-p>', ':cprevious<CR>', options)

vim.keymap.set('n', '<X1Mouse>', '<C-O>', { noremap = true, silent = true })
vim.keymap.set('n', '<X2Mouse>', '<C-I>', { noremap = true, silent = true })

-- Rex: floating pane running `go test ./...` from the vim cwd.
-- First press creates it; later presses queue a fresh run into it.
vim.keymap.set('n', '<leader>T', function()
  local bid = os.getenv('REX_BLOCK')
  if not bid then
    vim.notify('go-test: not inside a Rex pane (REX_BLOCK missing)', vim.log.levels.WARN)
    return
  end
  -- Newer Rex sets only REX_BLOCK; ask it for the block's session.
  local sid = os.getenv('REX_SESSION')
  if not sid then
    local out = vim.system({ 'rex', 'block', 'inspect', bid, '--json' }, { text = true }):wait()
    local ok, info = pcall(vim.json.decode, out.stdout or '')
    sid = ok and type(info) == 'table' and info.session_id or nil
  end
  if not sid then
    vim.notify('go-test: cannot find the Rex session of this pane', vim.log.levels.WARN)
    return
  end
  vim.system({ 'rex', 'do', '-s', sid, 'go_test', '--args',
    vim.json.encode({ block_id = bid, cwd = vim.fn.getcwd() }) })
end, { desc = 'Rex: go test ./... in floating pane' })
