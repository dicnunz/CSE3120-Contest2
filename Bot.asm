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
    call CellToRowCol           ; EAX = row1, EDX = column1
    mov ecx,eax                 ; ECX = row1
    push edx                    ; save column1
    mov eax,ebx
    call CellToRowCol           ; EAX = row2, EDX = column2
    sub ecx,eax                 ; ECX = row1 - row2
    jns RowPositive
    neg ecx
RowPositive:
    pop eax                     ; EAX = column1
    sub eax,edx                 ; EAX = column1 - column2
    jns ColumnPositive
    neg eax
ColumnPositive:
    add eax,ecx
    ret
CellDistance ENDP

END
