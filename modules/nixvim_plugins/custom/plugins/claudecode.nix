# Claude Code
{
  programs.nixvim = {
    # https://github.com/coder/claudecode.nvim
    plugins.claudecode = {
      enable = true;

      settings = {
        track_selection = true;
        focus_after_send = true;

        terminal = {
          provider = "native"; # plain nvim split; "snacks" if you add snacks.nvim
          split_side = "right";
          split_width_percentage = 0.35;
          diff_split_width_percentage = 0.22; # shrink the chat while reviewing a diff
          auto_insert = false; # keep Normal mode + scroll position on <C-w>l
        };
        diff_opts.layout = "unified";
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>af";
        action = "<cmd>ClaudeCodeFocus --continue<cr>";
        options.desc = "Claude: focus / open / hide";
      }
      {
        mode = "v";
        key = "<leader>as";
        action = "<cmd>ClaudeCodeSend<cr>";
        options.desc = "Claude: ask about selection";
      }
      {
        mode = "n";
        key = "<leader>ar";
        action = "<cmd>ClaudeCode --resume<cr>";
        options.desc = "Claude: resume older session";
      }
      {
        mode = "n";
        key = "<leader>aa";
        action = "<cmd>ClaudeCodeDiffAccept<cr>";
        options.desc = "Claude: accept diff";
      }
      {
        mode = "n";
        key = "<leader>ad";
        action = "<cmd>ClaudeCodeDiffDeny<cr>";
        options.desc = "Claude: deny diff";
      }
      {
        mode = "n";
        key = "<leader>aq";
        action = "<cmd>ClaudeCodeCloseAllDiffs<cr>";
        options.desc = "Claude: close all diffs";
      }
    ];
  };
}
