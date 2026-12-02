# Nushell config. Docs: https://www.nushell.sh/book/configuration.html
# The prompt is starship (~/.config/starship.toml), shared with zsh.

$env.config.show_banner = false
$env.config.edit_mode = "emacs"
$env.config.history.file_format = "sqlite"
$env.config.history.max_size = 50_000
$env.config.completions.algorithm = "fuzzy"
$env.config.table.mode = "rounded"
$env.config.footer_mode = "auto"
$env.config.buffer_editor = "nvim"

# --- Aliases ---
# `ls` stays nushell's own: it returns a table you can filter, sort and pipe.
alias ll = eza -lh --icons
alias la = eza -a --icons
alias lla = eza -lah --icons
alias lt = eza --tree --level=2 --icons
alias tree = eza --tree --icons
alias cc = claude --dangerously-skip-permissions

# --- Tool init scripts ---
# Generated into the vendor autoload dir, which nushell sources after this file.
# Regenerated only when missing; delete the folder to refresh after upgrades.
let vendor = ($nu.data-dir | path join "vendor/autoload")
mkdir $vendor
def --env gen [name: string, cmd: closure] {
  let file = ($vendor | path join $"($name).nu")
  if not ($file | path exists) { do $cmd | save -f $file }
}
gen starship { starship init nu }
gen zoxide { zoxide init nushell }
gen atuin { atuin init nu --disable-up-arrow }
gen rex { rex completion nu }
if (which wt | is-not-empty) { gen wt { ^wt config shell init nu } }

# direnv: load .envrc on every prompt.
$env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt? | default [] | append {||
  if (which direnv | is-empty) { return }
  direnv export json | from json | default {} | load-env
})

# Local overrides (secrets, work paths; not in git).
const local = ($nu.default-config-dir | path join "local.nu")
source (if ($local | path exists) { $local } else { null })
