; The bot that plays against you                  (Bot.asm)

INCLUDE Frontier.inc

.data
; The directions ChooseBotDirection tries, in order. The first two are
; filled in each turn with the way toward the goal, rows first.
TryOrder BYTE CmdNone, CmdNone, CmdUp, CmdDown, CmdLeft, CmdRight

.code

END
