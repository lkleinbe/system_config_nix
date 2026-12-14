# Plugin to smoothly leave insert mode
{
  programs.nixvim.plugins.better-escape = {
    enable = true;
    # do not use better escape in visual mode so you can select lines as normal
    settings.mappings = {
      i.j.j = false;
      c.j.j = false;
      i.k.k = false;
      c.k.k = false;
      v.j.k = false;
      v.k.j = false;
    };
  };
}
