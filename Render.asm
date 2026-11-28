; Everything that draws on the screen             (Render.asm)

INCLUDE Frontier.inc

.data

.code
;-----------------------------------------------------
WriteAt PROC USES edx
;
; Writes a string at a screen position in a color.
; Receives: DH = row, DL = column, EAX = color (text + background * 16),
;           ESI = OFFSET of the string
; Returns: nothing
;-----------------------------------------------------
    call Gotoxy
    call SetTextColor
    mov edx,esi
    call WriteString
    ret
WriteAt ENDP


;-----------------------------------------------------
WriteTwoDigits PROC USES eax
;
; Writes a number with two digits, so 7 shows as 07.
; Receives: EAX = number from 0 to 99
; Returns: nothing
;-----------------------------------------------------
    cmp eax,10
    jae TwoDigits
    push eax
    mov al,'0'
    call WriteChar
    pop eax
TwoDigits:
    call WriteDec
    ret
WriteTwoDigits ENDP


;-----------------------------------------------------
TileBackground PROC USES ebx edx
;
; Picks a tile's background color: brown for a free mine, blue for the
; player's mine, red for the bot's, and a black and gray checkerboard
; for tiles without a mine.
; Receives: EAX = cell
; Returns: EAX = background color
;-----------------------------------------------------
    mov bl,CellType[eax]
    cmp bl,CellFree
    je FreeMine
    cmp bl,CellPlayer
    je PlayerMine
    cmp bl,CellBot
    je BotMine
    call CellToRowCol           ; EAX = row, EDX = column
    add eax,edx
    and eax,1                   ; 0 when row + column is even, 1 when odd
    shl eax,3                   ; 0 is black and 8 is gray
    ret
FreeMine:
    mov eax,brown
    ret
PlayerMine:
    mov eax,blue
    ret
BotMine:
    mov eax,red
    ret
TileBackground ENDP


;-----------------------------------------------------
TileCorner PROC USES eax
;
; Finds the screen position of a tile's top-left corner.
; Receives: EAX = cell
; Returns: DH = screen row, DL = screen column (EDX changed)
;-----------------------------------------------------
    call CellToRowCol           ; EAX = row, EDX = column
    imul edx,edx,TileWidth
    add edx,BoardLeft           ; DL = column * 9 + 1, DH = 0
    imul eax,eax,TileHeight
    add eax,BoardTop
    mov dh,al                   ; DH = row * 4 + 1
    ret
TileCorner ENDP


;-----------------------------------------------------
DrawTile PROC USES eax ebx ecx edx esi
;
; Draws one tile: its background, its number in the top-left corner,
; the <$$> mark if it has a mine, and a soldier standing on it.
; Receives: EAX = cell
; Returns: nothing
;-----------------------------------------------------
    ret
DrawTile ENDP

END
