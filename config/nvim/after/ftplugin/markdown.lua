-- Follow the markdown link under the cursor. Reference-style links
-- ([text][1], [text][], [text]) are resolved here rather than by
-- follow-md-links.nvim: its treesitter query is exact-match and misses
-- case-insensitive labels, collapsed refs, and definitions not separated
-- from the paragraph by a blank line. Everything else (inline links,
-- local files, headings) falls through to the plugin.

local function ref_url(label)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local def, url = line:match('^%s*%[([^%]]*)%]:%s*<?([^%s>]+)')
    if def and def:lower() == label:lower() then return url end
  end
end

local function reference_url_at_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local spans = {}
  for s, text, ref, e in line:gmatch('()%[([^%]]*)%]%[([^%]]*)%]()') do
    table.insert(spans, { s = s, e = e, label = ref ~= '' and ref or text })
  end
  for s, text, e in line:gmatch('()%[([^%]]*)%]()') do
    local nxt = line:sub(e, e)
    if nxt ~= '(' and nxt ~= '[' then
      table.insert(spans, { s = s, e = e, label = text })
    end
  end
  for _, sp in ipairs(spans) do
    if col >= sp.s and col < sp.e then
      local url = ref_url(sp.label)
      if url then return url end
    end
  end
end

local function follow_link()
  local url = reference_url_at_cursor()
  if url and url:match('^https?://') then
    vim.ui.open(url)
  else
    require('follow-md-links').follow_link()
  end
end

vim.keymap.set('n', '<CR>', follow_link, { buffer = true, silent = true })
vim.keymap.set('n', '<2-LeftMouse>', follow_link, { buffer = true, silent = true })
