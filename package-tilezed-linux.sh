#!/bin/bash
# Package TileZed for Linux release
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
PACKAGE_DIR="${BUILD_DIR}/package"
TILEZED_DIR="${PACKAGE_DIR}/TileZed"

echo "Packaging TileZed for Linux..."

# Create directory structure
mkdir -p "${TILEZED_DIR}/bin"
mkdir -p "${TILEZED_DIR}/lib"
mkdir -p "${TILEZED_DIR}/plugins/tiled"
mkdir -p "${TILEZED_DIR}/bearer"
mkdir -p "${TILEZED_DIR}/iconengines"
mkdir -p "${TILEZED_DIR}/imageformats"
mkdir -p "${TILEZED_DIR}/platforms"
mkdir -p "${TILEZED_DIR}/styles"
mkdir -p "${TILEZED_DIR}/translations"
mkdir -p "${TILEZED_DIR}/docs"
mkdir -p "${TILEZED_DIR}/lua"
mkdir -p "${TILEZED_DIR}/config"

# Copy main binary
echo "Copying binaries..."
if [ -f "${BUILD_DIR}/bin/TileZed" ]; then
    cp "${BUILD_DIR}/bin/TileZed" "${TILEZED_DIR}/bin/"
    chmod +x "${TILEZED_DIR}/bin/TileZed"
    echo "  - TileZed"
else
    echo "ERROR: TileZed binary not found at ${BUILD_DIR}/bin/TileZed"
    exit 1
fi

# Copy additional tools
for tool in automappingconverter config tmxviewer tolua; do
    if [ -f "${BUILD_DIR}/bin/${tool}" ]; then
        cp "${BUILD_DIR}/bin/${tool}" "${TILEZED_DIR}/bin/"
        chmod +x "${TILEZED_DIR}/bin/${tool}"
        echo "  - ${tool}"
    fi
done

# Copy config files from repo root to package config/ subdirectory
echo "Copying config files..."
for config_file in TileProperties.txt Tilesets.txt Curbs.txt Edges.txt Fences.txt LuaTools.txt \
                   Rearrange.txt RearrangeGrid.txt RoomNames.txt RoomTone.txt Textures.txt TileShapes.txt; do
    if [ -f "${SCRIPT_DIR}/${config_file}" ]; then
        cp "${SCRIPT_DIR}/${config_file}" "${TILEZED_DIR}/config/"
        echo "  - ${config_file}"
    fi
done

# Copy BuildingEditor config files from src/tiled/BuildingEditor/ directory
echo "Copying BuildingEditor config files..."
BUILDING_EDITOR_DIR="${SCRIPT_DIR}/src/tiled/BuildingEditor"
for config_file in BuildingFurniture.txt BuildingTemplates.txt BuildingTiles.txt TMXConfig.txt; do
    if [ -f "${BUILDING_EDITOR_DIR}/${config_file}" ]; then
        cp "${BUILDING_EDITOR_DIR}/${config_file}" "${TILEZED_DIR}/config/"
        echo "  - ${config_file}"
    fi
done

# Remove any backup files from the package
echo "Cleaning up backup files..."
find "${TILEZED_DIR}" -name "*.bak" -delete
echo "  - Removed .bak files"

# Copy shared libraries
echo "Copying shared libraries..."
if [ -d "${BUILD_DIR}/lib" ]; then
    # Copy all .so files (libtiled, etc.)
    if compgen -G "${BUILD_DIR}/lib/*.so*" > /dev/null; then
        cp -a "${BUILD_DIR}/lib"/*.so* "${TILEZED_DIR}/lib/" 2>/dev/null || true
        echo "  - Copied from build/lib"
    fi
fi

# Copy Qt plugins from build directory
echo "Copying Qt plugins..."
if [ -d "${BUILD_DIR}/plugins/tiled" ]; then
    cp -a "${BUILD_DIR}/plugins/tiled"/*.so "${TILEZED_DIR}/plugins/tiled/" 2>/dev/null || true
    echo "  - Tiled plugins"
fi

# Try to copy Qt platform plugins from system Qt installation
# (Adjust paths based on your Qt installation)
QT_PLUGIN_PATHS=(
    "/usr/lib/x86_64-linux-gnu/qt5/plugins"
    "/usr/lib/qt5/plugins"
    "/usr/local/lib/qt5/plugins"
    "${BUILD_DIR}/share/qt5/plugins"
)

for QT_PLUGINS in "${QT_PLUGIN_PATHS[@]}"; do
    if [ -d "${QT_PLUGINS}" ]; then
        echo "  - Found Qt plugins at ${QT_PLUGINS}"
        
        # Copy platform plugins (required for GUI)
        if [ -d "${QT_PLUGINS}/platforms" ]; then
            cp -a "${QT_PLUGINS}/platforms"/*.so "${TILEZED_DIR}/platforms/" 2>/dev/null || true
        fi
        
        # Copy image format plugins
        if [ -d "${QT_PLUGINS}/imageformats" ]; then
            cp -a "${QT_PLUGINS}/imageformats"/*.so "${TILEZED_DIR}/imageformats/" 2>/dev/null || true
        fi
        
        # Copy icon engine plugins
        if [ -d "${QT_PLUGINS}/iconengines" ]; then
            cp -a "${QT_PLUGINS}/iconengines"/*.so "${TILEZED_DIR}/iconengines/" 2>/dev/null || true
        fi
        
        # Copy bearer plugins
        if [ -d "${QT_PLUGINS}/bearer" ]; then
            cp -a "${QT_PLUGINS}/bearer"/*.so "${TILEZED_DIR}/bearer/" 2>/dev/null || true
        fi
        
        # Copy styles plugins
        if [ -d "${QT_PLUGINS}/styles" ]; then
            cp -a "${QT_PLUGINS}/styles"/*.so "${TILEZED_DIR}/styles/" 2>/dev/null || true
        fi
        
        break
    fi
done

# Copy translations
echo "Copying translations..."
if [ -d "${BUILD_DIR}/translations" ]; then
    cp -a "${BUILD_DIR}/translations"/*.qm "${TILEZED_DIR}/translations/" 2>/dev/null || true
    echo "  - Translation files"
fi

# Copy lua scripts and icons
echo "Copying lua scripts and icons..."
if [ -d "${SCRIPT_DIR}/lua" ]; then
    cp -a "${SCRIPT_DIR}/lua"/*.lua "${TILEZED_DIR}/lua/" 2>/dev/null || true
    cp -a "${SCRIPT_DIR}/lua"/*.png "${TILEZED_DIR}/lua/" 2>/dev/null || true
    echo "  - Lua scripts and tool icons"
fi

# Copy docs (if any exist)
echo "Copying docs..."
if [ -d "${SCRIPT_DIR}/docs" ]; then
    cp -a "${SCRIPT_DIR}/docs"/* "${TILEZED_DIR}/docs/" 2>/dev/null || true
    echo "  - Documentation files"
fi

# Copy Tiles directory to package root
echo "Copying Tiles..."
if [ -d "${SCRIPT_DIR}/Tiles" ]; then
    mkdir -p "${PACKAGE_DIR}/Tiles"
    cp -a "${SCRIPT_DIR}/Tiles"/* "${PACKAGE_DIR}/Tiles/" 2>/dev/null || true
    echo "  - Tiles directory (at package root)"
else
    echo "  - WARNING: Tiles directory not found in project root"
fi

# Copy the launcher script
echo "Copying launcher script..."
if [ -f "${SCRIPT_DIR}/TileZed.sh" ]; then
    cp "${SCRIPT_DIR}/TileZed.sh" "${TILEZED_DIR}/TileZed.sh"
    chmod +x "${TILEZED_DIR}/TileZed.sh"
    echo "  - TileZed.sh"
else
    echo "ERROR: TileZed.sh not found in project root"
    exit 1
fi

# Copy the config launcher script
echo "Copying launcher script..."
if [ -f "${SCRIPT_DIR}/config.sh" ]; then
    cp "${SCRIPT_DIR}/config.sh" "${TILEZED_DIR}/config.sh"
    chmod +x "${TILEZED_DIR}/config.sh"
    echo "  - config.sh"
else
    echo "ERROR: config.sh not found in project root"
    exit 1
fi


# Copy desktop entry for installer to use
echo "Copying desktop entry..."
if [ -f "${SCRIPT_DIR}/tilezed.desktop" ]; then
    cp "${SCRIPT_DIR}/tilezed.desktop" "${TILEZED_DIR}/tilezed.desktop"
    echo "  - tilezed.desktop"
fi

# Copy MIME package definition into the distribution
echo "Copying MIME definition..."
if [ -f "${SCRIPT_DIR}/share/mime/packages/tilezed-tmx.xml" ]; then
    mkdir -p "${TILEZED_DIR}/mime/packages"
    cp "${SCRIPT_DIR}/share/mime/packages/tilezed-tmx.xml" "${TILEZED_DIR}/mime/packages/"
    echo "  - mime/packages/tilezed-tmx.xml"
fi

# Copy simple user installer script
echo "Copying installer script..."
if [ -f "${SCRIPT_DIR}/install-tilezed-linux.sh" ]; then
    cp "${SCRIPT_DIR}/install-tilezed-linux.sh" "${TILEZED_DIR}/install.sh"
    chmod +x "${TILEZED_DIR}/install.sh"
    echo "  - install.sh"
else
    echo "  - WARNING: install-tilezed-linux.sh not found (skipping)"
fi

# Copy application icon
echo "Copying application icon..."
ICON_SRC_32="${SCRIPT_DIR}/src/tiled/images/tiled-icon-32.png"
if [ -f "${ICON_SRC_32}" ]; then
    mkdir -p "${TILEZED_DIR}/icons"
    cp "${ICON_SRC_32}" "${TILEZED_DIR}/icons/tilezed.png"
    echo "  - icons/tilezed.png"
else
    echo "  - WARNING: ${ICON_SRC_32} not found (skipping)"
fi

# Copy README to package root
echo "Copying README..."
if [ -f "${SCRIPT_DIR}/README-PACKAGE.txt" ]; then
    cp "${SCRIPT_DIR}/README-PACKAGE.txt" "${PACKAGE_DIR}/README.txt"
    echo "  - README.txt (at package root)"
else
    echo "  - WARNING: README-PACKAGE.txt not found"
fi

echo ""
echo "✓ Packaging complete!"
echo ""
echo "Package location: ${TILEZED_DIR}"
echo ""
echo "Structure:"
echo "  TileZed/"
echo "  ├── bin/"
echo "  │   ├── TileZed"
echo "  │   └── (helper tools)"
echo "  ├── lib/"
echo "  │   └── *.so*"
echo "  ├── plugins/"
echo "  │   └── tiled/"
echo "  ├── bearer/"
echo "  ├── iconengines/"
echo "  ├── imageformats/"
echo "  ├── platforms/"
echo "  ├── styles/"
echo "  ├── translations/"
echo "  ├── docs/"
echo "  ├── lua/"
echo "  │   └── *.lua, *.png"
echo "  ├── config/"
echo "  │   └── *.txt (config files)"
echo "  ├── mime/"
echo "  │   └── packages/tilezed-tmx.xml"
echo "  ├── tilezed.desktop"
echo "  ├── icons/"
echo "  │   └── tilezed.png"
echo "  ├── install.sh"
echo "  └── TileZed.sh (launcher)"
echo "  "
echo "  Tiles/"
echo "  └── (tileset images)"
echo ""
echo "To test:"
echo "  cd ${TILEZED_DIR}"
echo "  ./TileZed.sh"
echo ""
echo "To install file associations (recommended):"
echo "  cd ${TILEZED_DIR}"
echo "  ./install.sh"
echo "  # Then double-click any .tbx to open in TileZed"
echo ""
echo "To create a combined release with PZWorldEd:"
echo "  cd ${PACKAGE_DIR}"
echo "  tar -czf TileZed-PZWorldEd-linux.tar.gz TileZed/ PZWorldEd/"
echo ""
echo "Note: Place your Tiles directory in the project root before packaging"
echo "      to include tilesets that will be auto-detected on first run."
echo ""
