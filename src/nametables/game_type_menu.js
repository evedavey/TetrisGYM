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

writeRLE(__dirname + "/game_type_menu_nametable_practise.bin", buffer);
