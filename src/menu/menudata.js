// Counterpick menu. Variables live in menuram.asm.
const mainMenu = {
    " [mode=tetris]": [
        ["TYPE_GAMEMODE", "practice", "MODE_TETRIS"],
        ["TYPE_HEX", "seed", 6, "set_seed_input"],
        ["TYPE_CHOICES", "picks", ["gold", "silver"], "picksFlag"],
        ["TYPE_BOOL", "goofy foot", "goofyFlag"],
    ],
};

const extraSpriteStrings = ["pause", "block", "clear?", "sure?!", "confetti", "wait", "crash", "top", "show", "halt", "inviz", "floor", "ks*2", "lines", "level"];

module.exports = { mainMenu, extraSpriteStrings };
