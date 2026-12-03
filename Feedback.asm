; Frontier feedback                               (Feedback.asm)

; Program Description: Holds the run statistics and builds the window
;   title from the board number, turn and both scores.
; Author: Nicholas Dunzelman
; Creation Date: 11/21/2026
; Revisions: see the commit history

INCLUDE Frontier.inc
.data
Stats RunStats <>
TitleStart BYTE "Frontier - board ",0
TurnText   BYTE "   turn ",0
YouText    BYTE "   you ",0
BotText    BYTE "   bot ",0
TitleBuf   BYTE 80 DUP(0)

.code
;-----------------------------------------------------
AppendText PROC USES eax esi
; Copies a string without its null terminator.
; Receives: ESI = source, EDI = destination
; Returns: EDI = address after the copied bytes
;-----------------------------------------------------
    cld
CopyByte:
    lodsb
    cmp al,0
    je Done
    stosb
    jmp CopyByte
Done:
    ret
AppendText ENDP

;-----------------------------------------------------
AppendNumber PROC USES eax ebx ecx edx
; Appends unsigned decimal digits to the destination.
; Receives: EAX = number, EDI = destination
; Returns: EDI = address after the last digit
;-----------------------------------------------------
    cld
    mov ebx,10
    xor ecx,ecx
SplitDigit:
    xor edx,edx
    div ebx
    push edx
    inc ecx
    cmp eax,0
    jne SplitDigit
WriteDigit:
    pop eax
    add al,'0'
    stosb
    loop WriteDigit
    ret
AppendNumber ENDP

;-----------------------------------------------------
UpdateTitle PROC USES eax ecx edx esi edi
; Updates the console title from the shared board state.
; Receives: nothing
; Returns: nothing
;-----------------------------------------------------
    mov edi,OFFSET TitleBuf
    mov esi,OFFSET TitleStart
    call AppendText
    mov eax,BoardLevel
    call AppendNumber
    mov esi,OFFSET TurnText
    call AppendText
    mov eax,TurnNumber
    cmp eax,MaxTurns
    jbe WriteTurn
    mov eax,MaxTurns
WriteTurn:
    call AppendNumber
    mov esi,OFFSET YouText
    call AppendText
    mov eax,PlayerPoints
    call AppendNumber
    mov esi,OFFSET BotText
    call AppendText
    mov eax,BotPoints
    call AppendNumber
    mov BYTE PTR [edi],0
    INVOKE SetConsoleTitle, ADDR TitleBuf
    ret
UpdateTitle ENDP

END
