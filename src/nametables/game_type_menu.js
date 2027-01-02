const {
    writeRLE,
    blankNT,
    drawTiles,
    drawAttrs,
    flatLookup,
} = require("./nametables");


const lookup = flatLookup(`
0123456789ABCDEF
GHIJKLMNOPQRSTUV
WXYZ-,˙>########
########qweadzxc
###############/
##!##~###tyu[]()
#########»#####.
################
################
################
################
################
################
################
################
###############
`);

const buffer = blankNT();

drawTiles(
    buffer,
    lookup,
    `
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
#a                            d#
`,
);

require("./party_art.json").forEach(
    ([col, row, tile]) => (buffer[row * 32 + col] = tile),
);

drawAttrs(buffer, [
    `
    2222222222222222
    2222000000002222
    2222000000002222
    2222000000002222
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
`,
    `
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222002
    2222222222222002
    2222222222222222
    2222222222222222
`,
]);

// version, bottom left
const font = require("./nametables").flatLookup(
    require("fs").readFileSync(__dirname + "/level_menu.js", "utf8").match(/flatLookup\(`([\s\S]*?)`\)/)[1],
);
[..."V1.3.4"].forEach((c, i) => (buffer[26 * 32 + 3 + i] = c === "." ? 0x6f : font.indexOf(c) & 255));

writeRLE(__dirname + "/game_type_menu_nametable_practise.bin", buffer);
