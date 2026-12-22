-- incase you're wondering i made this the way i did it, its due to compatibility.
-- asamiya pls lynx key 🥺
-- GIVE US WHILE LOCAL/IF LOCAL SYNTAX WE NEED IT!

if odh_shared_plugins then
  local _shared = odh_shared_plugins
  _shared.load_from_github_url("/notgatoooo/Random/refs/heads/main/A/V/S/M/loader.lua")
elseif mspaint.AddonInfo then
  loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/notgatoooo/Random/refs/heads/main/M/C/minecraftizer_alt.lua"))()
else
  return
end
