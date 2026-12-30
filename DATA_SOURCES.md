# Data sources

- **Rotations:** the priority lists of [WoWSims Forever](https://github.com/wowsims/forever) (MIT), commit 30d602a.
  The hunter lists are rewritten by hand after `ui/specs/hunter/dps/apls`. All other classes use the simulator's lists
  unchanged: `Lists.lua` in each class folder is written by `tools/build_lists.py` from the files named in it. The
  licence text is in `ThirdParty/WoWSims-LICENSE.txt` and in every class folder.
- **Spell names, icons, cooldowns:** read from the game client at run time. Nothing is shipped.
- **What an addon may read in a fight:** Blizzard's own API description for WoW Forever 1.60.1.
- **Fonts:** Barlow and Barlow Condensed by Jeremy Tribby (SIL Open Font License 1.1), licence text in
  `DPSPilot/Media/Fonts/OFL-Barlow.txt`.
