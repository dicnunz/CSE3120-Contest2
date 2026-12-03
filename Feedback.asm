; Frontier feedback                               (Feedback.asm)

; Program Description: Module for the window title, tile flashes,
;   and board history.
; Author: Nicholas Dunzelman
; Creation Date: 11/21/2026
; Revisions: see the commit history

INCLUDE Frontier.inc
.data
Stats RunStats <>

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
    ret
AppendNumber ENDP

END
