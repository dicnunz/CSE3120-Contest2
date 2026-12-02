; The bot that plays against you                  (Bot.asm)

INCLUDE Frontier.inc

.data
; The directions ChooseBotDirection tries, in order. The first two are
; filled in each turn with the way toward the goal, rows first.
TryOrder BYTE CmdNone, CmdNone, CmdUp, CmdDown, CmdLeft, CmdRight

.code
;-----------------------------------------------------
CellDistance PROC USES ebx ecx edx
;
; Counts the steps between two cells, moving only up, down, left and right.
; Receives: EAX = first cell, EBX = second cell
; Returns: EAX = |row1 - row2| + |column1 - column2|
;-----------------------------------------------------
    ret
CellDistance ENDP

END
