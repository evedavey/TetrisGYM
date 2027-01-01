const {
    writeRLE,
    blankNT,
    drawTiles,
    drawAttrs,
} = require("./nametables");

const lookup = require("fs").existsSync ? null : null;
const code = (c) =>
    ({ " ": 0xff, "-": 0x24, "/": 0x4f, "(": 0x5e, ")": 0x5f, "*": 0x69 })[c] ??
    parseInt(c, 36);
// border tiles are the same as the home screen's
const border = require("./party_border.json");

function screen(name, lines, title = "PRACTICE") {
    const buffer = blankNT();
    for (let row = 0; row < 30; row++) {
        buffer[row * 32 + 1] = border.left;
        buffer[row * 32 + 30] = border.right;
    }
    const text = (row, col, string) =>
        [...string].forEach((c, i) => (buffer[row * 32 + col + i] = code(c)));
    text(3, 12, title);
    lines.forEach(([row, label]) => text(row, 6, label));
    const red = ["2222222222222222", "2222000000002222"];
    const plain = "2222222222222222";
    drawAttrs(buffer, [
        "`".slice(1) + [...red, ...Array(6).fill(plain)].join("\n"),
        Array(8).fill(plain).join("\n"),
    ].map((a) => "\n" + a + "\n"));
    writeRLE(__dirname + "/" + name + "_nametable_practise.bin", buffer);
}

screen("practice_menu", [
    "TETRIS", "B-TYPE", "(QUICK)TAP", "TRANSITION", "FLOOR", "DROUGHT",
    "TAP QUANTITY", "CHECKERBOARD", "KILLSCREEN *2", "TAP/ROLL SPEED",
].map((label, i) => [10 + i, label]).concat([[21, "LINECAP"]]));

screen("practice_linecap", [
    [10, "LINECAP"], [12, "LINECAP HOW"], [14, "LINECAP LEVEL"], [16, "LINECAP LINES"],
]);

screen("match_blank", [], "");
