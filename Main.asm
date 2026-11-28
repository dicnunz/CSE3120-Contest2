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
    jmp GameLoop
QuitGame:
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
Found:
    mov al,KeyCmds[esi]
    ret
ReadCommand ENDP
END main
