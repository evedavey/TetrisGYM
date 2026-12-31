const {
    blankNT,
    writeRLE,
    drawTiles,
    drawAttrs,
    flatLookup,
} = require('./nametables');

const buffer = blankNT();

let lookup = flatLookup(`
0123456789ABCDEF
GHIJKLMNOPQRSTUV
WXYZ-,˙>rtyfhvbn
########qweadzxc
####ĄąĆćĈĉĊċjkl/
ui!###g@ß#####()
###########æ^$#.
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

drawTiles(buffer, lookup, `
ɠɡɠɡɢʂɢʐʃɢɢɢʂʀʑʀʑɰɱɢʂʀʁʁʃʐʃɢɢʀʁʑ
ɰqwwwwwwwwwwwwwwwwwwwwwwwwwwwweʂ
ʀa                            dɡ
ʀa                   qwwwwwwe dɱ
ɢa                   a      d dʃ
ɲa                   zxxxxxxc dʑ
ʠa                            dɲ
ʐa      ĄąąąąąĆ               dʂ
ʂa      ćLEVELĈ               dʑ
ɠa      ĉĊĊĊĊĊċ               dʂ
ɰa    rtututututy             dʑ
ʀa    f0f1f2f3f4h   rttty     dʂ
ɢa    jbkbkbkbkbl   f   h     dʀ
ɲa    f5f6f7f8f9h   vbbbn     dʃ
ɲa    vbibibibibn             dʃ
ʂa                            dʃ
ɢa                            dʑ
ʠa rtttttttttttttttttttttttty dɲ
ɢa fNAME     SCORE   LNS  LVh dʂ
╂a jbbbbbbbbbbbbbbbbbbbbbbbbl dʑ
ʂa f                        h dʂ
ʀa f                        h dʑ
ɠa f                        h dʂ
ɰa f                        h dʀ
ɢa f                        h dʃ
ɲa f                        h dʃ
ɲa vbbbbbbbbbbbbbbbbbbbbbbbbn dɡ
ʂa                            dɱ
ɢzxxxxxxxxxxxxxxxxxxxxxxxxxxxxcɢ
ɲʀʡʀ╁ʃɢʂʀ╃ʃʀʡɢɲɢɰɱʂʀʁʡɢʂɠɡʠʃʠʃʀ╁
`);

drawAttrs(buffer, [`
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
    2223333333333222
    2223333333333222
    2223333333333222
`,`
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2222222222222222
    2222222222222222
`]);

writeRLE(
    __dirname + '/level_menu_nametable_practise.bin',
    buffer,
);

const format = [...buffer];
for (let row = 6; row <= 16; row++)
    for (let col = 3; col <= 28; col++) format[row * 32 + col] = 0xff;
drawTiles(format, lookup, 'ĄąąąąąąĆ', 0);
const box = format.slice(0, 8);
format.splice(0, 8, ...buffer.slice(0, 8));
const put = (row, tiles) => tiles.forEach((t, i) => (format[row * 32 + 12 + i] = t));
put(6, box);
put(7, [..."ćFORMATĈ"].map((c) => lookup.indexOf(c)));
put(8, [..."ĉĊĊĊĊĊĊċ"].map((c) => lookup.indexOf(c)));
const panel = (row, l, m, r) =>
    [l, ...m.repeat(14), r].forEach(
        (c, i) => (format[row * 32 + 8 + i] = c === " " ? 0xff : lookup.indexOf(c)),
    );
panel(10, "q", "w", "e");
panel(11, "a", " ", "d");
panel(12, "a", " ", "d");
panel(13, "z", "x", "c");
drawAttrs(format, [`
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
    2222222222222222
    2222000000002222
    2222000000002222
    2222000000002222
`, `
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2000000000000002
    2222222222222222
    2222222222222222
`]);
writeRLE(__dirname + '/format_menu_nametable_practise.bin', format);
