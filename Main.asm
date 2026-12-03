; Frontier                                        (Main.asm)

; Program Description: Main module of Frontier, a board game against a
;   bot on a 5 by 5 grid. Step on mines to take them. Every mine you own
;   scores 1 point each turn, and you have to outscore the bot in 20
;   turns. Each board you clear starts the next one with the bot further
;   ahead, and one loss ends the run.
; Author: Nicholas Welsh
; Creation Date: 11/20/2026
; Revisions: see the commit history

INCLUDE Frontier.inc

.data
KeyCodes    BYTE 'w', 's', 'a', 'd', ' ', 0Dh, 'r', 'q'
KeyCmds     BYTE CmdUp, CmdDown, CmdLeft, CmdRight
            BYTE CmdNext, CmdNext, CmdNewRun, CmdQuit
ArrowCodes  BYTE 48h, 50h, 4Bh, 4Dh   ; scan codes of up, down, left, right
GoodbyeText BYTE "Frontier: reached board ",0

.code
main PROC
    call SetupConsole           ; window title, hidden cursor, clear screen
    call Randomize              ; seed RandomRange so every board is new
    call NewBoard
GameLoop:
    call DrawScreen
    call ReadCommand            ; AL = a Cmd value
    cmp al,CmdQuit
    je QuitGame
    cmp GamePhase,PhaseWon
    je BoardWon
    cmp GamePhase,PhaseLost
    je RunLost
    call PlayTurn               ; does nothing unless AL is a move
    jmp GameLoop
BoardWon:
    cmp al,CmdNext
    jne GameLoop                ; only space or enter goes on
    inc BoardLevel
    call NewBoard               ; the bot starts HeadStart points further ahead
    jmp GameLoop
RunLost:
    cmp al,CmdNewRun
    jne GameLoop                ; only r starts over
    mov BoardLevel,1
    call NewBoard
    jmp GameLoop
QuitGame:
    call RestoreConsole         ; cursor back, normal colors, clear screen
    mov edx,OFFSET GoodbyeText
    call WriteString
    mov eax,BoardLevel
    call WriteDec
    mov al,'.'
    call WriteChar
    call Crlf
    exit
main ENDP


;-----------------------------------------------------
ReadCommand PROC USES ecx esi
;
; Waits for a key and turns it into a command. The arrow keys and w, a,
; s, d move, space or enter goes on to the next board, r starts a new
; run and q quits.
; Receives: nothing
; Returns: AL = CmdUp, CmdDown, CmdLeft, CmdRight, CmdNext, CmdNewRun,
;          CmdQuit, or CmdNone for any other key (EAX changed)
;-----------------------------------------------------
    call ReadChar               ; AL = ASCII code, AH = scan code
    cmp al,0
    je ArrowKey                 ; arrow keys come back with AL = 0
    cmp al,'A'
    jb FindKey
    cmp al,'Z'
    ja FindKey
    add al,'a' - 'A'            ; capital letters work like small ones
FindKey:
    mov esi,0
    mov ecx,LENGTHOF KeyCodes
CheckKey:
    cmp al,KeyCodes[esi]
    je Found
    inc esi
    loop CheckKey
    mov al,CmdNone              ; not one of the game's keys
    ret
ArrowKey:
    mov esi,0
    mov ecx,LENGTHOF ArrowCodes
CheckArrow:
    cmp ah,ArrowCodes[esi]
    je Found                    ; same order as w, s, a, d in KeyCmds
    inc esi
    loop CheckArrow
    mov al,CmdNone
    ret
Found:
    mov al,KeyCmds[esi]
    ret
ReadCommand ENDP


;-----------------------------------------------------
PlayTurn PROC USES eax ebx ecx edx esi edi
;
; Plays a turn when the command is a move. Your soldier moves first, and
; a move off the board or onto the bot does nothing and keeps the turn.
; Then the bot gets a short pause and its own move.
; Both sides score their mines at the end of the turn.
; After the last turn EndBoard decides the board.
; Receives: AL = command from ReadCommand
; Returns: nothing
;-----------------------------------------------------
    cmp al,CmdUp
    jb Done
    cmp al,CmdRight
    ja Done                     ; not a move key
    movzx ebx,al                ; EBX = direction
    mov esi,OFFSET PlayerCell
    mov edi,OFFSET BotCell
    mov cl,CellPlayer
    call MoveSoldier            ; EAX = MoveBlocked, MoveDone or MoveTook
    cmp eax,MoveBlocked
    je Done                     ; still your move
    mov GamePhase,PhaseBot
    call DrawScreen             ; show your move while the bot thinks
    mov eax,BotDelay
    call Delay
    call BotTurn
    call ScoreTurn
    mov GamePhase,PhaseYou
    cmp TurnNumber,MaxTurns
    jbe Done
    call EndBoard               ; that was the last turn
Done:
    ret
PlayTurn ENDP
END main
