# Frontier

**[Download the gameplay demo (MP4)](https://github.com/dicnunz/CSE3120-Contest2/releases/download/gameplay-demo/Frontier-Gameplay-Demo.mp4)**

A small strategy game against a bot, written in MASM with the Irvine32
library. Five mines sit on a 5 by 5 board. Step on one to take it, and
every mine you own scores a point at the end of each turn. Finish turn 20
with more points than the bot to clear the board.

By Nicholas Welsh and Nicholas Dunzelman.

## How to play

You start as the blue `P` at the top left. The red `B` starts at the bottom
right. Move one tile with the arrow keys or WASD. The bot moves after each
legal move. Hitting an edge or the bot keeps your turn.

- Brown tiles marked `<$$>` are free mines, blue ones are yours and red
  ones are the bot's. Stepping on the bot's mine takes it back.
- After turn 20, more points than the bot clears the board. A draw or
  fewer points ends the run.
- After a cleared board, space or enter starts the next one, with the
  bot 3 points further ahead each time. After a loss, r starts a new run.
- The window title shows the board number, turn, and both scores.
- q quits at any time.

Every board is random but mirrored. A mine on tile c means there's also
one on tile 24 - c, and the center always has one, so both corners are
the same distance from the same mines.

## How to compile and run

1. Install the Irvine32 library in C:\Irvine.
2. Open the "x86 Native Tools Command Prompt for VS" in this folder.
3. Run build.bat. It assembles the five .asm files and links Frontier.exe.
4. Run Frontier.exe in a console at least 80 columns wide and 25 rows tall.

## Files

| File | What's in it |
|---|---|
| `Frontier.inc` | constants, shared data and every procedure's PROTO |
| `Main.asm` | startup, reading keys, the game loop and one turn |
| `Board.asm` | the board, moving, mines, scoring and run mode |
| `Bot.asm` | how the bot picks its move |
| `Render.asm` | everything drawn on the screen |
| `Feedback.asm` | live console window title |
