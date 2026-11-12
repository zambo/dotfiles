---@class snacks.Config

-- Files and directories to ignore within snacks nvim context (grep, explorer, files)
local ignoreList = {
  ".git",
  "node_modules",
  ".cache",
  ".next",
  "dist",
  "^build",
  ".DS_Store",
  "thumbs.db",
  "storybook-static",
}

local it = [[
╻╺┳╸
┃ ┃ 
╹ ╹ 
]]

local works = [[
██╗    ██╗ ██████╗ ██████╗ ██╗  ██╗███████╗
██║    ██║██╔═══██╗██╔══██╗██║ ██╔╝██╔════╝
██║ █╗ ██║██║   ██║██████╔╝█████╔╝ ███████╗
██║███╗██║██║   ██║██╔══██╗██╔═██╗ ╚════██║
╚███╔███╔╝╚██████╔╝██║  ██║██║  ██╗███████║
 ╚══╝╚══╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
]]

local onmy = [[
┏━┓┏┓╻ ┏┳┓╻ ╻
┃ ┃┃┗┫ ┃┃┃┗┳┛
┗━┛╹ ╹ ╹ ╹ ╹ 
]]

local machine = [[
███╗   ███╗ █████╗  ██████╗██╗  ██╗██╗███╗   ██╗███████╗ 
████╗ ████║██╔══██╗██╔════╝██║  ██║██║████╗  ██║██╔════╝ 
██╔████╔██║███████║██║     ███████║██║██╔██╗ ██║█████╗   
██║╚██╔╝██║██╔══██║██║     ██╔══██║██║██║╚██╗██║██╔══╝   
██║ ╚═╝ ██║██║  ██║╚██████╗██║  ██║██║██║ ╚████║███████╗ 
╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝ 
]]

local P = {
  blue = "#82aaff",
  cyan = "#86e1fc",
  purple = "#c099ff",
  green = "#c3e88d",
  teal = "#4fd6be",
  orange = "#ff966c",
  yellow = "#ffc777",
  red = "#ff757f",
  dim = "#636da6",
}

local function rgb(h)
  return tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16)
end

local function lerp(a, b, t)
  local ar, ag, ab = rgb(a)
  local br, bg, bb = rgb(b)
  return string.format("#%02x%02x%02x", ar + (br - ar) * t + 0.5, ag + (bg - ag) * t + 0.5, ab + (bb - ab) * t + 0.5)
end

local function gradient(stops, t)
  t = math.max(0, math.min(1, t))
  local seg = t * (#stops - 1)
  local i = math.min(math.floor(seg), #stops - 2)
  return lerp(stops[i + 1], stops[i + 2], seg - i)
end

local used = {}

local function hl(fg, opts)
  opts = opts or {}
  local name = "DashExp_" .. fg:sub(2) .. (opts.bold and "_b" or "") .. (opts.italic and "_i" or "")
  used[name] = vim.tbl_extend("force", { fg = fg }, opts)
  vim.api.nvim_set_hl(0, name, used[name])
  return name
end

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    for name, def in pairs(used) do
      vim.api.nvim_set_hl(0, name, def)
    end
  end,
})

local function paint(art, f)
  local rows = vim.split(art, "\n", { plain = true })
  while rows[#rows] == "" do
    table.remove(rows)
  end
  local width = 0
  for _, line in ipairs(rows) do
    width = math.max(width, vim.fn.strchars(line))
  end
  local items = {}
  for r, line in ipairs(rows) do
    local cur, buf = nil, ""
    for c, ch in ipairs(vim.fn.split(line, "\\zs")) do
      local group = f(c - 1, r - 1, ch, width, #rows)
      if group ~= cur and buf ~= "" then
        items[#items + 1] = { buf, hl = cur }
        buf = ""
      end
      cur = group
      buf = buf .. ch
    end
    if buf ~= "" then
      items[#items + 1] = { buf, hl = cur }
    end
    if r < #rows then
      items[#items + 1] = { "\n" }
    end
  end
  return items
end

local function frac(v, max)
  return v / math.max(max - 1, 1)
end

local function two_tone(c, r, ch, w, h)
  if ch == "█" then
    return hl(gradient({ P.yellow, P.orange }, frac(r, h)), { bold = true })
  end
  return hl(gradient({ P.purple, P.blue }, frac(r, h)))
end

local function solid()
  return hl(P.green)
end

local sections = {
  { text = paint(it, solid), align = "center", padding = 1 },
  { text = paint(works, two_tone), align = "center", padding = 1 },
  { text = paint(onmy, solid), align = "center", padding = 1 },
  { text = paint(machine, two_tone), align = "center", padding = 1 },
  { section = "keys", gap = 1, padding = 16 },
  { section = "startup" },
}

return {
  {
    "folke/snacks.nvim",
    ---@type snacks.Config
    opts = {
      -- debug = true,
      styles = {
        -- Terminal
        terminal = {
          stack = true,
        },
      },
      dashboard = {
        sections = sections,
      },
      picker = {
        actions = {
          sidekick_send = function(...)
            return require("sidekick.cli.picker.snacks").send(...)
          end,
        },
        win = {
          input = {
            keys = {
              ["<a-a>"] = {
                "sidekick_send",
                mode = { "n", "i" },
              },
            },
          },
        },
        sources = {
          explorer = {
            -- Show hidden and ignored files within the explorer picker
            hidden = true, -- show hidden files
            ignored = true, -- show ignored files
            exclude = ignoreList,
            -- NOTE: Custom preview behavior for explorer picker by drowning-cat
            -- https://github.com/folke/snacks.nvim/discussions/1306#discussioncomment-12248922
            on_show = function(picker)
              local show = false
              local gap = 1
              local clamp_width = function(value)
                return math.max(20, math.min(100, value))
              end
              --
              local position = picker.resolved_layout.layout.position
              local rel = picker.layout.root
              local update = function(win) ---@param win snacks.win
                local border = win:border_size().left + win:border_size().right
                win.opts.row = vim.api.nvim_win_get_position(rel.win)[1]
                win.opts.height = 0.8
                if position == "left" then
                  win.opts.col = vim.api.nvim_win_get_width(rel.win) + gap
                  win.opts.width = clamp_width(vim.o.columns - border - win.opts.col)
                end
                if position == "right" then
                  win.opts.col = -vim.api.nvim_win_get_width(rel.win) - gap
                  win.opts.width = clamp_width(vim.o.columns - border + win.opts.col)
                end
                win:update()
              end
              local preview_win = Snacks.win.new({
                relative = "editor",
                external = false,
                focusable = false,
                border = "rounded",
                backdrop = false,
                show = show,
                bo = {
                  filetype = "snacks_float_preview",
                  buftype = "nofile",
                  buflisted = false,
                  swapfile = false,
                  undofile = false,
                },
                on_win = function(win)
                  update(win)
                  picker:show_preview()
                end,
              })
              rel:on("WinLeave", function()
                vim.schedule(function()
                  if not picker:is_focused() then
                    if picker.preview and picker.preview.win then
                      picker.preview.win:close()
                    end
                  end
                end)
              end)
              rel:on("WinResized", function()
                update(preview_win)
              end)
              picker.preview.win = preview_win
              picker.main = preview_win.win
            end,
            on_close = function(picker)
              if picker.preview and picker.preview.win then
                picker.preview.win:close()
              end
            end,
            layout = {
              preset = "sidebar",
              preview = false, ---@diagnostic disable-line
            },
            actions = {
              -- `<A-p>`
              toggle_preview = function(picker) --[[Override]]
                picker.preview.win:toggle()
              end,
              -- `y`: yank paths with `~` for the home directory
              explorer_yank = function(picker) --[[Override]]
                local files = {} ---@type string[]
                if vim.fn.mode():find("^[vV]") then
                  picker.list:select()
                end
                for _, item in ipairs(picker:selected({ fallback = true })) do
                  table.insert(files, vim.fn.fnamemodify(Snacks.picker.util.path(item), ":~"))
                end
                picker.list:set_selected() -- clear selection
                vim.fn.setreg(vim.v.register or "+", table.concat(files, "\n"), "l")
                Snacks.notify.info("Yanked " .. #files .. " files")
              end,
              -- `p`: expand `~` back to the home directory before pasting
              explorer_paste = function(picker) --[[Override]]
                local reg = vim.v.register or "+"
                local value = vim.fn.getreg(reg)
                local files = vim.tbl_map(function(file)
                  return (file:gsub("^~/", vim.env.HOME .. "/"):gsub("^~$", vim.env.HOME))
                end, vim.split(value, "\n", { plain = true }))
                vim.fn.setreg(reg, table.concat(files, "\n"), "l")
                require("snacks.explorer.actions").actions.explorer_paste(picker)
                vim.fn.setreg(reg, value, "l")
              end,
            },
          },
          files = {
            -- Show hidden and ignored files within the files picker
            hidden = true, -- show hidden files
            ignored = true, -- show ignored files
            exclude = ignoreList,
          },
          grep = {
            -- Show hidden and ignored files within the grep picker
            hidden = true, -- show hidden files
            ignored = true, -- show ignored files
            exclude = ignoreList,
          },
        },
      },
      terminal = {
        ---@class snacks.terminal.Config
        ---@field override? fun(cmd?: string|string[], opts?: snacks.terminal.Opts) Use this to use a different terminal implementation
        {
          win = { style = "terminal" },
        },
      },
    },
  },
}
