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


;-----------------------------------------------------
FindBotGoal PROC USES ebx ecx edx esi
;
; Picks the cell the bot heads for: the closest mine it doesn't own that
; the player isn't standing on. It checks from cell 24 down to 0, so a tie
; goes to the higher cell, the mirror image of how the player's corner
; sees the board. With no such mine left it goes after the player.
; Receives: nothing
; Returns: EAX = goal cell
;-----------------------------------------------------
    movzx esi,PlayerCell        ; ESI = goal so far
    mov edx,CellCount           ; EDX = best distance, more than any real one
    mov ecx,CellCount           ; ECX = cell + 1, counts 25 down to 1
CheckCell:
    mov ebx,ecx
    dec ebx                     ; EBX = cell, 24 down to 0
    cmp CellType[ebx],CellEmpty
    je NextCell                 ; no mine
    cmp CellType[ebx],CellBot
    je NextCell                 ; already the bot's
    cmp bl,PlayerCell
    je NextCell                 ; the player is standing on it
    movzx eax,BotCell
    call CellDistance           ; EAX = steps from the bot to this mine
    cmp eax,edx
    jae NextCell                ; not closer than the best so far
    mov edx,eax
    mov esi,ebx
NextCell:
    loop CheckCell
    mov eax,esi
    ret
FindBotGoal ENDP


;-----------------------------------------------------
ChooseBotDirection PROC USES ebx ecx edx esi
;
; Picks the bot's step toward its goal, fixing the row first and then the
; column. If that way is off the board or the player is there, it takes
; the first of up, down, left and right that works.
; Receives: nothing
; Returns: EAX = CmdUp, CmdDown, CmdLeft or CmdRight,
;          or CmdNone if every way is blocked
;-----------------------------------------------------
    call FindBotGoal
    call CellToRowCol           ; EAX = goal row, EDX = goal column
    mov ebx,eax                 ; EBX = goal row
    mov ecx,edx                 ; ECX = goal column
    movzx eax,BotCell
    call CellToRowCol           ; EAX = bot row, EDX = bot column
    mov TryOrder[0],CmdNone
    mov TryOrder[1],CmdNone
    cmp ebx,eax
    je RowDone                  ; already on the goal's row
    mov TryOrder[0],CmdDown     ; MOV leaves the flags alone, so JA
    ja RowDone                  ; still sees the CMP above it
    mov TryOrder[0],CmdUp
RowDone:
    cmp ecx,edx
    je ColumnDone               ; already in the goal's column
    mov TryOrder[1],CmdRight
    ja ColumnDone
    mov TryOrder[1],CmdLeft
ColumnDone:
    mov esi,0
    mov ecx,LENGTHOF TryOrder
TryNext:
    movzx ebx,TryOrder[esi]
    cmp ebx,CmdNone
    je Skip                     ; nothing to fix on that axis
    movzx eax,BotCell
    call NeighborCell           ; EAX = the cell that way
    cmp eax,NoCell
    je Skip                     ; off the board
    cmp al,PlayerCell
    je Skip                     ; the player is there
    mov eax,ebx                 ; this way works
    ret
Skip:
    inc esi
    loop TryNext
    mov eax,CmdNone
    ret
ChooseBotDirection ENDP


;-----------------------------------------------------
BotTurn PROC USES eax ebx ecx esi edi
;
; Moves the bot one step toward its goal and takes any mine it lands on.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    call ChooseBotDirection     ; EAX = direction or CmdNone
    mov ebx,eax
    cmp ebx,CmdNone
    je Stuck                    ; boxed in, the bot skips its move
    mov esi,OFFSET BotCell
    mov edi,OFFSET PlayerCell
    mov cl,CellBot
    call MoveSoldier            ; EAX = MoveDone or MoveTook
Stuck:
    ret
BotTurn ENDP

END
