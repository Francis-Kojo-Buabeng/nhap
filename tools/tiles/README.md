# Map tiles

Makes the 533 small map images in `assets/tiles/` (about 3 MB). The app shows them with no internet.
You only need this to update the map or change its areas. The tiles are never downloaded from the OpenStreetMap tile server.

## What you need

Docker Desktop, about 5 GB of free disk space, and internet for about 1 GB of downloads.
Made with Planetiler 0.12.0-SNAPSHOT (image `sha256:b372fa22c37e`) and TileServer GL 5.8.0, from Ghana data of 26 December 2026.

## Steps

Run these in Git Bash, from the project folder. `WORK` is any empty folder outside the project.

```bash
export MSYS_NO_PATHCONV=1
WORK=C:/tiles-work
APP=$(pwd -W)

# 1. Get the map data for Ghana.
mkdir -p $WORK/sources
curl -L -o $WORK/sources/ghana.osm.pbf https://download.geofabrik.de/africa/ghana-latest.osm.pbf

# 2. Turn it into map data that can be drawn. Also fetches about 42 MB of coastline and borders.
docker run --rm -e JAVA_TOOL_OPTIONS=-Xmx4g -v "$WORK:/data" ghcr.io/onthegomap/planetiler:latest \
  --osm_path=/data/sources/ghana.osm.pbf --download --output=/data/ghana.mbtiles --maxzoom=14 --force

# 3. Start the program that draws, then draw every tile.
docker run -d --name nhap-tiles -v "$WORK:/data" -v "$APP/tools/tiles:/tools" -v "$APP/assets/tiles:/out" \
  maptiler/tileserver-gl:v5.8.0 --config /tools/config.json
sleep 10
docker exec nhap-tiles node /tools/render.js
docker rm -f nhap-tiles
```

Then run `flutter test test/assets/map_tiles_test.dart`. It checks that no tile is missing and that the total is under 10 MB.

## Files

- `render.js`: the areas and zoom levels, and the drawing. Areas must match `lib/features/sos/map_areas.dart`. If you make an area smaller, delete the old tiles first.
- `style.json`: colours, roads and labels. The land colour must match `AppColors.mapLand`.
- `config.json`: settings for TileServer GL.

## Credits

- Map data: © OpenStreetMap contributors, under the Open Database License. Tile format: © OpenMapTiles. The app must show both credits on the map.
- Low zoom levels also use Natural Earth, which is in the public domain.
- `style.json` is changed from the TileServer GL "Basic preview" style, which comes from the Mapbox Open Styles, © 2014 Mapbox. Code: BSD licence. Design: Creative Commons Attribution 3.0. Full text: https://github.com/mapbox/mapbox-gl-styles
- Labels are drawn with Noto Sans, under the SIL Open Font License.
