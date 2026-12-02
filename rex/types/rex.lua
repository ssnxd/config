---@meta rex
-- LuaLS type definitions for Rex's Lua API (init.lua and `rex do` scripts).
-- Written from https://www.superlogical.com/rex/docs/reference/lua.md
-- Editor help only: Rex never loads this file. Update it when Rex's API changes.

---@alias rex.Origin "key"|"palette"|"api"|"cli"|"timer"|string
---@alias rex.LogLevel "debug"|"info"|"warn"|"error"

---@class rex.Context
---@field session_id? string
---@field block_id? string
---@field client_id? string
---@field origin? rex.Origin
---@field server? string

---@class rex.Event
---@field type string Event type; `block_event` for terminal events
---@field session_id? string
---@field block_id? string Block events only
---@field creator_name? string Block events only, such as `com.superlogical.terminal`
---@field name? string Block events only, such as `bell`
---@field payload table The event's own fields
---@field keybinding? string Key bindings: the key pressed
---@field prefix? string[] Key sequences: the keys before this one
---@field [string] any

---@class rex.Binding
---@field key string The key or sequence, without its mode
---@field mode? string
---@field action? string `nil` for a function binding
---@field fn? fun(ctx: rex.Context, ev: rex.Event): boolean?
---@field args? table
---@field source string Where it was bound, such as `keys.lua:3`

---@class rex.Mode
---@field name string
---@field exclusive boolean
---@field source string

---@class rex.ActionSpec
---@field name string Lowercase letters, digits and underscores
---@field title string Shown in the command palette
---@field run fun(ctx: rex.Context, args: table): any
---@field description? string
---@field category? string Palette group; defaults to `Actions`
---@field keywords? string Extra words for search
---@field args? table<string, string>|table Types (`string`, `number?`, ...) or a JSON Schema
---@field repeats? boolean Run again while the key is held

---@class rex.ExecOptions
---@field cwd? string
---@field env? table<string, string|false> `false` removes a variable
---@field clear_env? boolean
---@field stdin? string|boolean `true` keeps stdin open (exec.start only)
---@field timeout? number Seconds until SIGTERM
---@field stdout? false|fun(chunk: string) A function only with exec.start
---@field stderr? false|fun(chunk: string) A function only with exec.start
---@field text? boolean
---@field detach? boolean exec.start only: outlive the work that started it

---@class rex.ExecResult
---@field code integer Exit status, or -1 when a signal ended it
---@field signal? string
---@field stdout string
---@field stderr string
---@field timed_out boolean
---@field ok boolean

---@class rex.Process
---@field pid integer
local Process = {}
---@param seconds? number
---@return rex.ExecResult|nil, string?
function Process:wait(seconds) end
---@param data string
---@return true|nil, string?
function Process:write(data) end
function Process:close_stdin() end
---@param signal? string|integer Defaults to SIGTERM
function Process:kill(signal) end
---@return boolean
function Process:running() end

---@class rex.Timer
local Timer = {}
function Timer:cancel() end
---@return boolean
function Timer:active() end

---@class rex.Layout

---@class rex.HostSpec
---@field label string
---@field endpoints? string[] Tried in order
---@field endpoint? string
---@field id? string
---@field icon? string

---Calls into one Rex server. `rex` itself is one, and `rex.server(label)` returns others.
---@class rex.ServerApi
---@field session rex.SessionApi
---@field block rex.BlockApi
local ServerApi = {}
---Call any server method by its full name, such as `session.list`. See `rex api list`.
---@param method string
---@param args? table
---@return table|nil result, string? err
function ServerApi.call(method, args) end

---Session methods. Each takes an args table (`session_id` is filled in) and
---returns a result table, or `nil, err`. See `rex api describe session.<method>`.
---@class rex.SessionApi
---@field view fun(args?: table): table|nil, string?
---@field list_blocks fun(args?: table): table|nil, string?
---@field list_clients fun(args?: table): table|nil, string?
---@field describe_block fun(args: table): table|nil, string?
---@field new_window fun(args: { layout?: rex.Layout, [string]: any }): table|nil, string?
---@field new_split fun(args: table): table|nil, string?
---@field new_block fun(args: table): table|nil, string?
---@field new_layer fun(args: table): table|nil, string?
---@field close_window fun(args: table): table|nil, string?
---@field close_layer fun(args: table): table|nil, string?
---@field move_block fun(args: table): table|nil, string?
---@field swap_blocks fun(args: table): table|nil, string?
---@field detach_block fun(args: table): table|nil, string?
---@field float_block fun(args: table): table|nil, string?
---@field zoom_block fun(args: table): table|nil, string?
---@field resize_pane fun(args: table): table|nil, string?
---@field resize_layer fun(args: table): table|nil, string?
---@field raise_layer fun(args: table): table|nil, string?
---@field lower_layer fun(args: table): table|nil, string?
---@field move_window fun(args: table): table|nil, string?
---@field focus_block fun(args: table): table|nil, string?
---@field focus_window fun(args: table): table|nil, string?
---@field focus_direction fun(args: table): table|nil, string?
---@field focus_next_pane fun(args?: table): table|nil, string?
---@field focus_previous_pane fun(args?: table): table|nil, string?
---@field focus_next_window fun(args?: table): table|nil, string?
---@field focus_previous_window fun(args?: table): table|nil, string?
---@field set_label fun(args: { label: string, [string]: any }): table|nil, string?
---@field set_window_label fun(args: table): table|nil, string?
---@field set_block_label fun(args: { block_id: string, label: string, [string]: any }): table|nil, string?
---@field attach fun(args?: table): table|nil, string? Scripts: hear this session's events
---@field detach fun(args?: table): table|nil, string? Scripts: stop hearing this session's events
---@field help fun(args?: table): table|nil, string?

---@class rex.BlockApi
local BlockApi = {}
---Call a method on a block, such as `rex.block.call("com.superlogical.terminal", "title", {})`.
---Terminal methods: format, process, pwd, title, size, write, reset, resize,
---set_theme, program_status, list_dir, program_resume_records.
---@param creator string Full block kind, such as `com.superlogical.terminal`
---@param method string
---@param args? table `block_id` is filled in from the current block
---@return table|nil result, string? err
function BlockApi.call(creator, method, args) end

---@class rex.LayoutApi
local LayoutApi = {}
---@param spec { flavor: string, options?: { command?: string[], shell?: string, cwd?: string, initial_input?: string, exit?: { on_completion?: boolean } } }
---@return rex.Layout
function LayoutApi.block(spec) end
---@param ratio number Share given to `a`, 0 to 1
---@param a rex.Layout
---@param b rex.Layout
---@return rex.Layout
function LayoutApi.horizontal(ratio, a, b) end
---@param ratio number Share given to `a`, 0 to 1
---@param a rex.Layout
---@param b rex.Layout
---@return rex.Layout
function LayoutApi.vertical(ratio, a, b) end

---@class rex.JsonApi
local JsonApi = {}
---@param value any
---@param opts? { indent?: boolean }
---@return string|nil text, string? err
function JsonApi.encode(value, opts) end
---@param text string
---@return any value, string? err
function JsonApi.decode(text) end

---@class rex.Matcher

---@class rex.MatchApi
---@field uuid rex.Matcher|fun(opts?: { prefix?: string }): rex.Matcher
---@field id rex.Matcher|fun(opts?: { prefix?: string }): rex.Matcher
---@field name rex.Matcher|fun(opts?: { prefix?: string }): rex.Matcher
---@field any rex.Matcher
local MatchApi = {}
---Match an absolute path inside `dir` (not `dir` itself).
---@param dir string Absolute or starting with `~`
---@return rex.Matcher
function MatchApi.under(dir) end

---@class rex.ExecApi
---@overload fun(argv: string[], opts?: rex.ExecOptions): rex.ExecResult|nil, string?
local ExecApi = {}
---Start a command without waiting.
---@param argv string[]
---@param opts? rex.ExecOptions
---@return rex.Process|nil, string?
function ExecApi.start(argv, opts) end

---@class rex.ClientApi
local ClientApi = {}
---Ask the client to perform one of its actions, such as `pane.zoom`.
---In an action, queued actions run after `run` returns.
---@param name string
---@param args? table
function ClientApi.queue(name, args) end

---@class rex: rex.ServerApi
---@field layout rex.LayoutApi
---@field json rex.JsonApi
---@field match rex.MatchApi
---@field exec rex.ExecApi
---@field client rex.ClientApi
---@field args? table Scripts only: the script's arguments
---@field session_id? string Scripts only
---@field block_id? string Scripts only
rex = {}

---Bind a key to an action, or to a function `fn(ctx, ev)` that returns `true`
---when it handled the key. Keys: `cmd+shift+d`, `ctrl+[KeyA]`, `ctrl+b>c`,
---`resize/left` (in a mode).
---@overload fun(key: string, fn: fun(ctx: rex.Context, ev: rex.Event): boolean?)
---@param key string
---@param action string
---@param args? table
function rex.bind(key, action, args) end

---Remove a key's bindings (this file and client defaults), a whole mode
---(`{ mode = name }`) or one binding from `rex.bindings`. Returns how many of
---this file's bindings it removed.
---@overload fun(spec: { mode: string }): integer
---@overload fun(binding: rex.Binding): integer
---@param key string
---@param target? string|function Only bindings to this action or function
---@return integer
function rex.unbind(key, target) end

---Declare a key mode.
---@param name string Lowercase letters, digits, `_` and `-`
---@param options? { exclusive?: boolean }
function rex.mode(name, options) end

---@param filter? { key?: string, mode?: string, action?: string }
---@return rex.Binding[]
function rex.bindings(filter) end

---@return rex.Mode[]
function rex.modes() end

---Define an action for the palette, key bindings and `rex do`.
---@param spec rex.ActionSpec
function rex.action(spec) end

---Run an action. Returns its result, or `nil, err`.
---@param name string
---@param args? table
---@return any result, string? err
function rex.invoke(name, args) end

---Scripts only: call `fn(ctx, ev)` each time `event` happens.
---Events: `block_closed`, `window_created`, `terminal.bell`, `terminal.pwd_changed`, ...
---@param event string
---@param fn fun(ctx: rex.Context, ev: rex.Event)
function rex.on(event, fn) end

---Scripts only: wait for an event. Returns `ev, ctx`, or `nil, "timeout"`.
---@param event string
---@param filter? table|fun(ev: rex.Event, ctx: rex.Context): boolean
---@param timeout? number Seconds
---@return rex.Event|nil ev, rex.Context|string ctx_or_err
function rex.wait(event, filter, timeout) end

---Scripts only.
---@param seconds number
function rex.sleep(seconds) end

---Scripts only: end the script; `rex do` exits with `code` (default 0).
---@param code? integer
function rex.stop(code) end

---@param seconds number
---@param fn fun(ctx: rex.Context)
---@return rex.Timer
function rex.after(seconds, fn) end

---@param seconds number Greater than 0
---@param fn fun(ctx: rex.Context)
---@return rex.Timer
function rex.every(seconds, fn) end

---Config only: declare another Rex server.
---@param spec rex.HostSpec
function rex.host(spec) end

---@return string[] labels
function rex.servers() end

---@param label string
---@return rex.ServerApi
function rex.server(label) end

---Config only, while the file loads: set a setting by dotted key.
---@param key string Such as `resume.trust.claude.dir`
---@param value boolean|number|string|table
function rex.set(key, value) end

---@overload fun(message: string)
---@param level rex.LogLevel
---@param message string
function rex.log(level, message) end
