// Draws the app's map tiles. Runs inside the TileServer GL container, which
// already has the `sharp` image library. See README.md.
const fs = require('fs');
const sharp = require('/usr/src/app/node_modules/sharp');

// west, south, east, north. Keep in step with lib/features/sos/map_areas.dart.
const areas = [
  { box: [-3.3, 4.7, 1.25, 11.2], zooms: [5, 9] }, // Ghana
  { box: [-1.7, 6.58, -1.45, 6.78], zooms: [10, 14] }, // Kumasi
  { box: [-2.22, 5.36, -2.06, 5.52], zooms: [10, 14] }, // Prestea
  { box: [-1.84, 4.85, -1.66, 5.01], zooms: [10, 14] }, // Takoradi
];

const column = (lon, z) => Math.floor(((lon + 180) / 360) * 2 ** z);
const row = (lat, z) => {
  const r = (lat * Math.PI) / 180;
  return Math.floor(((1 - Math.log(Math.tan(r) + 1 / Math.cos(r)) / Math.PI) / 2) * 2 ** z);
};

const names = new Set();
for (const { box: [west, south, east, north], zooms } of areas) {
  for (let z = zooms[0]; z <= zooms[1]; z++) {
    for (let x = column(west, z); x <= column(east, z); x++) {
      for (let y = row(north, z); y <= row(south, z); y++) names.add(`${z}/${x}/${y}`);
    }
  }
}

async function draw(name) {
  // @2x draws 512 pixels for a 256-pixel tile, so it is sharp on phones.
  const answer = await fetch(`http://127.0.0.1:8080/styles/nhap/256/${name}@2x.png`);
  if (!answer.ok) throw new Error(`${name}: ${answer.status}`);
  const image = await sharp(Buffer.from(await answer.arrayBuffer()))
    .webp({ quality: 75, effort: 6 })
    .toBuffer();
  fs.writeFileSync(`/out/${name.replaceAll('/', '_')}.webp`, image);
  return image.length;
}

(async () => {
  const queue = [...names];
  let bytes = 0;
  const work = async () => {
    while (queue.length) {
      const size = await draw(queue.pop());
      bytes += size;
    }
  };
  await Promise.all(Array.from({ length: 8 }, work));
  console.log(`${names.size} tiles, ${(bytes / 1048576).toFixed(2)} MB`);
})();
