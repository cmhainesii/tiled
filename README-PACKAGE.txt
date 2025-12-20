TileZed for Linux - Project Zomboid Build 41 Tools
===================================================

Installation
------------
1. Extract this entire folder anywhere you like
2. The package contains:
   - TileZed/     (the main application)
   - Tiles/       (tileset images)


Running TileZed
---------------
To run TileZed, execute:
  cd TileZed
  ./TileZed.sh

Or from anywhere:
  /path/to/TileZed/TileZed.sh


First-Time Setup (IMPORTANT)
-----------------------------
On first run, TileZed will automatically configure:
- Config directory: TileZed/config/
- Tiles directory: ../Tiles/

However, you MUST manually configure the following in Edit > Preferences:

1. ZOMBOID TAB:
   - Click "Add WorldEd Project File"
   - Select your WorldEd project file (.pzw)
   - Without this, lots (buildings) will NOT appear in TileZed!
   
2. ZOMBOID2 TAB (Recommended):
   - Add the path to your newtiledefinitions.tiles file
   - This ensures proper tile definitions are loaded


Configuration Details
---------------------
The config directory (TileZed/config/) contains:
- TileProperties.txt    - Tile property definitions
- Tilesets.txt          - Tileset configuration
- BuildingEditor configs (BuildingFurniture.txt, BuildingTemplates.txt, etc.)
- LuaTools.txt          - Lua tool definitions
- Various other .txt configuration files

To change config or tiles directories:
  cd TileZed
  ./bin/config


Lua Scripts
-----------
Custom Lua tools and scripts are in TileZed/lua/


Troubleshooting
---------------

Problem: Buildings/lots don't show up in TileZed
Solution: You MUST add your WorldEd project file (.pzw) in:
          Edit > Preferences > Zomboid tab > Add WorldEd Project File
          This is required even with official B41 tools!

Problem: TileZed can't find config files
Solution: Run ./bin/config and verify paths are correct

Problem: Tilesets not loading
Solution: Check Edit > Preferences and verify Tiles directory points
          to the Tiles folder (should be auto-detected)

Problem: GUI rendering issues on KDE/Wayland
Solution: The launcher already includes Qt/KDE fixes. If issues persist,
          try running from X11 session instead of Wayland.


Package Structure
-----------------
TileZed/
├── bin/           - Executables (TileZed, config, etc.)
├── lib/           - Shared libraries
├── plugins/       - TileZed plugins
├── config/        - Configuration files (*.txt)
├── lua/           - Lua scripts and tools
├── docs/          - Documentation
└── TileZed.sh     - Main launcher script

Tiles/             - Tileset images (used by both TileZed and WorldEd)


For more information:
https://theindiestone.com/
https://pzwiki.net/wiki/Modding
