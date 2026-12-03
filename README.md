# Frontier

**[Download the gameplay demo (MP4)](https://github.com/dicnunz/CSE3120-Contest2/releases/download/gameplay-demo/Frontier-Gameplay-Demo.mp4)**

A small strategy game against a bot, written in MASM with the Irvine32
library. Five mines sit on a 5 by 5 board. Step on one to take it, and
every mine you own scores a point at the end of each turn. Outscore the
bot within 20 turns to clear the board.

By Nicholas Welsh.

## How to play

Move with the arrow keys or w, a, s, d. The bot moves right after you. A
move off the board or onto the bot doesn't count, so you just try again.

- Brown tiles marked `<$$>` are free mines, blue ones are yours and red
  ones are the bot's. Stepping on the bot's mine takes it back.
- After turn 20, more points than the bot clears the board. A draw or
  fewer points ends the run.
- After a cleared board, space or enter starts the next one, with the
  bot 3 points further ahead each time. After a loss, r starts a new run.
- q quits at any time.

Every board is random but mirrored. A mine on tile c means there's also
one on tile 24 - c, and the center always has one, so both corners are
the same distance from the same mines.
