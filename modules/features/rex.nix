{ ... }:
{
  flake.modules.homeManager.feature-rex = { ... }:
  {
    xdg.configFile."rex/init.lua".text = #lua
    ''
      -- Rex config

      -- Prefix-free fast paths (tmux root table)
      rex.bind("alt+shift+enter", "client.tab.new")
      rex.bind("alt+l", "client.tab.next")
      rex.bind("alt+h", "client.tab.previous")
      -- TODO detach (tmux M-q) and command palette (tmux M-:): no action names in the docs yet

      -- which-key style menu (tmux M-Enter): a mode that runs one action, then exits.
      -- Exclusive, so unbound keys do nothing instead of reaching the terminal; Escape cancels.
      rex.mode("wk", { exclusive = true })
      rex.bind("alt+enter", "client.mode.enter", { name = "wk", once = true })

      -- Tabs
      rex.bind("wk/enter", "client.tab.new")
      rex.bind("wk/alt+l", "client.tab.next")
      rex.bind("wk/alt+h", "client.tab.previous")
      -- TODO rename tab (tmux ",") and close tab (tmux "&"): find names via `rex actions`

      -- Sessions (tmux: sesh picker on "s" and C-b s)
      rex.bind("wk/s", "session.switch")
      rex.bind("ctrl+b>s", "session.switch")
    '';
  };
}
