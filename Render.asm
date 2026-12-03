; Everything that draws on the screen             (Render.asm)

INCLUDE Frontier.inc

.data
BlankTile    BYTE TileWidth DUP(' '),0
MineText     BYTE "<$$>",0
PlayerBadge  BYTE " P ",0
BotBadge     BYTE " B ",0
StickFigure  BYTE "/|\",0
TitleText    BYTE "FRONTIER",0
BlankLine    BYTE PanelWidth DUP(' '),0
BoardText    BYTE "BOARD ",0
TurnText     BYTE "TURN ",0
YouText      BYTE "YOU",0
BotText      BYTE "BOT",0
PointWord    BYTE "point",0
MineWord     BYTE " mine",0
YourMoveText BYTE "your move",0
ThinkingText BYTE "bot is thinking...",0
AheadText    BYTE "bot started ",0
AheadEnd     BYTE " points ahead",0
BoardBanner  BYTE " BOARD ",0
ClearedText  BYTE " CLEARED ",0
NextText     BYTE "space: next board (bot +",0
RunOverText  BYTE " RUN OVER ",0
ClearedCount BYTE "cleared ",0
BoardWord    BYTE " board",0
NewRunText   BYTE "   r new run",0
WindowTitle  BYTE "Frontier",0
CursorInfo   CONSOLE_CURSOR_INFO <25, TRUE>  ; cursor height in percent, shown
OutputHandle DWORD ?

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
WritePluralS PROC USES eax
;
; Writes an s after a word unless the count is exactly 1.
; Receives: EAX = count
; Returns: nothing
;-----------------------------------------------------
    cmp eax,1
    je JustOne
    mov al,'s'
    call WriteChar
JustOne:
    ret
WritePluralS ENDP


;-----------------------------------------------------
ClearPanelLine PROC USES eax edx esi
;
; Blanks one line of the side panel, so shorter text doesn't leave old
; letters behind.
; Receives: DH = row
; Returns: nothing
;-----------------------------------------------------
    mov dl,PanelLeft
    mov eax,lightGray + (black * 16)
    mov esi,OFFSET BlankLine
    call WriteAt
    ret
ClearPanelLine ENDP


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
    mov ebx,eax                 ; EBX = cell
    call TileBackground         ; EAX = background color
    mov ecx,eax                 ; ECX = background color
    mov eax,ebx
    call TileCorner             ; DH, DL = top-left corner
    mov eax,ecx
    shl eax,4                   ; the background goes in the high 4 bits
    add eax,lightGray
    mov esi,OFFSET BlankTile
    push edx                    ; save the corner
    push ecx
    mov ecx,TileHeight
FillRow:
    call WriteAt                ; one row of spaces in the tile's color
    inc dh
    loop FillRow
    pop ecx
    pop edx
    inc dl
    call Gotoxy                 ; one column in from the corner
    mov eax,ebx
    call WriteTwoDigits         ; the tile number, 00 to 24
    cmp CellType[ebx],CellEmpty
    je NoMine
    add dl,2                    ; the mark starts 3 columns in
    inc dh                      ; on the second row
    mov eax,ecx
    shl eax,4
    cmp ecx,brown                ; black lettering on a free gold mine
    je DrawMineMark
    add eax,yellow
DrawMineMark:
    mov esi,OFFSET MineText
    call WriteAt
NoMine:
    mov eax,ebx
    call DrawSoldier
    ret
DrawTile ENDP


;-----------------------------------------------------
DrawSoldier PROC USES eax edx esi
;
; Draws the player's or the bot's soldier if one stands on this tile:
; a badge in the team color with a stick figure under it. On a mine of
; the same color the badge uses the light color so it still shows.
; Receives: EAX = cell, ECX = the tile's background color
; Returns: nothing
;-----------------------------------------------------
    call TileCorner             ; DH, DL = top-left corner
    cmp al,PlayerCell
    je PlayerHere
    cmp al,BotCell
    jne Done                    ; nobody on this tile
    mov esi,OFFSET BotBadge
    mov eax,red
    jmp DrawIt
PlayerHere:
    mov esi,OFFSET PlayerBadge
    mov eax,blue
DrawIt:                         ; EAX = team color, ESI = badge text
    cmp eax,ecx
    jne BadgeColor
    add eax,8                   ; lightBlue = blue + 8, lightRed = red + 8
BadgeColor:
    shl eax,4                   ; the badge color is the background
    add eax,white
    add dh,2
    add dl,3
    call WriteAt                ; " P " or " B " on the third row
    inc dh
    mov eax,ecx
    shl eax,4
    add eax,white
    mov esi,OFFSET StickFigure
    call WriteAt                ; the stick figure on the fourth row
Done:
    ret
DrawSoldier ENDP


;-----------------------------------------------------
DrawBoard PROC USES eax ecx
;
; Draws all 25 tiles.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov eax,0
    mov ecx,CellCount
TileLoop:
    call DrawTile
    inc eax
    loop TileLoop
    ret
DrawBoard ENDP


;-----------------------------------------------------
DrawHeader PROC USES eax edx esi
;
; Draws the title line above the board.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov dh,0
    mov dl,BoardLeft
    mov eax,white + (black * 16)
    mov esi,OFFSET TitleText
    call WriteAt
    ret
DrawHeader ENDP


;-----------------------------------------------------
DrawSideScore PROC USES eax ebx edx esi
;
; Draws one side's line in the panel: its name, its points and how many
; mines it owns.
; Receives: DH = row, EAX = color for the name, ESI = OFFSET of the name,
;           EBX = points, CL = CellPlayer or CellBot
; Returns: nothing
;-----------------------------------------------------
    call ClearPanelLine
    mov dl,PanelLeft
    call WriteAt                ; YOU or BOT in the team color
    mov dl,PanelLeft + 6
    call Gotoxy
    mov eax,white + (black * 16)
    call SetTextColor
    mov eax,ebx
    call WriteDec               ; points
    mov dl,PanelLeft + 11
    mov eax,lightGray + (black * 16)
    mov esi,OFFSET PointWord
    call WriteAt
    mov eax,ebx
    call WritePluralS
    mov dl,PanelLeft + 20       ; mine totals align after point or points
    call Gotoxy
    mov bl,cl
    call CountMines             ; EAX = mines this side owns
    call WriteDec
    mov edx,OFFSET MineWord
    call WriteString
    call WritePluralS
    ret
DrawSideScore ENDP


;-----------------------------------------------------
DrawScores PROC USES eax ebx ecx edx esi
;
; Shows the board number, the turn, and each side's points and mines.
; From board 2 on it also says how far ahead the bot started.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov dh,1
    call ClearPanelLine
    mov dl,PanelLeft
    mov eax,yellow + (black * 16)
    mov esi,OFFSET BoardText
    call WriteAt
    mov eax,BoardLevel
    call WriteDec
    mov dl,PanelLeft + 11
    mov eax,white + (black * 16)
    mov esi,OFFSET TurnText
    call WriteAt
    mov eax,TurnNumber
    cmp eax,MaxTurns
    jbe ShowTurn
    mov eax,MaxTurns            ; after the last turn it stays at 20/20
ShowTurn:
    call WriteDec
    mov al,'/'
    call WriteChar
    mov eax,MaxTurns
    call WriteDec
    mov dh,3
    mov eax,lightBlue + (black * 16)
    mov esi,OFFSET YouText
    mov ebx,PlayerPoints
    mov cl,CellPlayer
    call DrawSideScore
    mov dh,4
    mov eax,lightRed + (black * 16)
    mov esi,OFFSET BotText
    mov ebx,BotPoints
    mov cl,CellBot
    call DrawSideScore
    mov dh,5
    call ClearPanelLine
    mov ebx,BoardLevel
    dec ebx
    imul ebx,ebx,HeadStart      ; EBX = the bot's head start on this board
    cmp ebx,0
    je Done                     ; board 1 starts even
    mov dl,PanelLeft
    mov eax,gray + (black * 16)
    mov esi,OFFSET AheadText
    call WriteAt
    mov eax,ebx
    call WriteDec
    mov edx,OFFSET AheadEnd
    call WriteString
Done:
    ret
DrawScores ENDP


;-----------------------------------------------------
WriteScore PROC USES eax
;
; Writes the score as player-bot and a space, in the current color.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov eax,PlayerPoints
    call WriteDec
    mov al,'-'
    call WriteChar
    mov eax,BotPoints
    call WriteDec
    mov al,' '
    call WriteChar
    ret
WriteScore ENDP


;-----------------------------------------------------
DrawStatus PROC USES eax edx esi
;
; Shows whose move it is on panel line 7.
; When a board ends, line 7 shows the result and line 8 the key to press.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov dh,7
    call ClearPanelLine
    mov dh,8
    call ClearPanelLine
    mov dh,7
    mov dl,PanelLeft
    cmp GamePhase,PhaseBot
    je BotThinking
    cmp GamePhase,PhaseWon
    je BoardCleared
    cmp GamePhase,PhaseLost
    je RunOver
    mov eax,lightGreen + (black * 16)
    mov esi,OFFSET YourMoveText
    call WriteAt
    ret
BotThinking:
    mov eax,lightRed + (black * 16)
    mov esi,OFFSET ThinkingText
    call WriteAt
    ret
BoardCleared:
    mov eax,black + (lightGreen * 16)
    mov esi,OFFSET BoardBanner
    call WriteAt
    mov eax,BoardLevel
    call WriteDec
    mov edx,OFFSET ClearedText
    call WriteString
    call WriteScore
    mov dh,8
    mov dl,PanelLeft
    mov eax,lightGray + (black * 16)
    mov esi,OFFSET NextText
    call WriteAt
    mov eax,HeadStart
    call WriteDec
    mov al,')'
    call WriteChar
    ret
RunOver:
    mov eax,white + (red * 16)
    mov esi,OFFSET RunOverText
    call WriteAt
    call WriteScore
    mov dh,8
    mov dl,PanelLeft
    mov eax,lightGray + (black * 16)
    mov esi,OFFSET ClearedCount
    call WriteAt
    mov eax,BoardLevel
    dec eax                     ; the board just lost doesn't count
    call WriteDec
    mov edx,OFFSET BoardWord
    call WriteString
    call WritePluralS
    mov edx,OFFSET NewRunText
    call WriteString
    ret
DrawStatus ENDP


;-----------------------------------------------------
DrawScreen PROC USES eax edx
;
; Draws the whole screen: the title line, the board and the side panel.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    call DrawHeader
    call DrawBoard
    call DrawScores
    call DrawStatus
    mov eax,lightGray + (black * 16)
    call SetTextColor           ; back to normal colors
    mov dh,BoardTop + BoardSize * TileHeight + 2
    mov dl,0
    call Gotoxy                 ; park the cursor under the board
    ret
DrawScreen ENDP


;-----------------------------------------------------
SetupConsole PROC USES eax ecx edx
;
; Names the console window, hides the blinking cursor so it doesn't
; jump around the board while it is drawn, and clears the screen.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    INVOKE SetConsoleTitle, ADDR WindowTitle
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov OutputHandle,eax
    mov CursorInfo.bVisible,FALSE
    INVOKE SetConsoleCursorInfo, OutputHandle, ADDR CursorInfo
    call Clrscr
    ret
SetupConsole ENDP


;-----------------------------------------------------
RestoreConsole PROC USES eax ecx edx
;
; Shows the cursor again and clears the screen in normal colors before
; the game exits.
; Receives: nothing
; Returns: nothing
; Requires: SetupConsole was called
;-----------------------------------------------------
    mov CursorInfo.bVisible,TRUE
    INVOKE SetConsoleCursorInfo, OutputHandle, ADDR CursorInfo
    mov eax,lightGray + (black * 16)
    call SetTextColor
    call Clrscr
    ret
RestoreConsole ENDP

END
