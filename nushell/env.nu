# Nushell environment. Mirrors zsh/zshrc so both shells see the same tools.

$env.EDITOR = "nvim"
$env.XDG_CONFIG_HOME = ($env.HOME | path join ".config")
$env.JAVA_HOME = "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
$env.ANDROID_HOME = ($env.HOME | path join "Library/Android/sdk")
$env.BUN_INSTALL = ($env.HOME | path join ".bun")
$env.PNPM_HOME = ($env.HOME | path join "Library/pnpm")

# Started from Rex or the Dock, nu does not inherit a login PATH: build it here.
$env.PATH = ($env.PATH | split row (char esep)
  | prepend [
      ($env.HOME | path join ".local/bin")
      ($env.HOME | path join "go/bin")
      ($env.BUN_INSTALL | path join "bin")
      ($env.HOME | path join "config/scripts")
      ($env.PNPM_HOME | path join "bin")
      ($env.HOME | path join ".vite-plus/bin")
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
    ]
  | append [
      ($env.ANDROID_HOME | path join "emulator")
      ($env.ANDROID_HOME | path join "platform-tools")
    ]
  | uniq)
