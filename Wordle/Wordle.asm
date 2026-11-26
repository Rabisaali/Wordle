
INCLUDE Irvine32.inc

; colours = text + (background * 16) 
COL_NORMAL = lightGray + (black * 16)
COL_EMPTY  = gray + (black * 16)
COL_GREY   = white + (gray * 16)
COL_YELLOW = black + (yellow * 16)
COL_GREEN  = white + (green * 16)
COL_KEY    = black + (lightGray * 16)       ; key not used yet
COL_TITLE  = lightCyan + (black * 16)
COL_ERR    = lightRed + (black * 16)
COL_WIN    = lightGreen + (black * 16)

; game constants 
WORD_LEN  = 5
MAX_TRIES = 6

; screen layout (column, row)
BOARD_X  = 20
BOARD_Y  = 2
KB_X     = 10
KB_Y     = 16
MSG_X    = 10
MSG_Y    = 14
PROMPT_X = 10
PROMPT_Y = 20
ERR_Y    = 21

;  procedure prototypes (for INVOKE) 
ClearLine PROTO, rowNum:DWORD
ShowMsg   PROTO, rowNum:DWORD, pMsg:PTR BYTE, clr:DWORD
DrawTile  PROTO, tx:DWORD, ty:DWORD, tch:DWORD, clr:DWORD
DrawKbRow PROTO, pRow:PTR BYTE, cnt:DWORD, kx:DWORD, ky:DWORD

;  macros
; set a colour, print a string, go back to the normal colour
PrintColor MACRO msg, clr
    push eax
    push edx
    mov  eax, clr
    call SetTextColor
    mov  edx, OFFSET msg
    call WriteString
    mov  eax, COL_NORMAL
    call SetTextColor
    pop  edx
    pop  eax
ENDM

; move the cursor to (row, column)
GotoRC MACRO rr, cc
    push edx
    mov  dh, rr
    mov  dl, cc
    call Gotoxy
    pop  edx
ENDM

.data
; word bank: loaded from words.txt at start-up
MAX_WORDS = 2000                          ; room for up to 2000 words
FILE_MAX  = 16384                         ; read at most 16 KB of the file
wordBank  BYTE MAX_WORDS * WORD_LEN DUP(0)  ; 5-byte entries, upper case
wordCount DWORD 0                         ; how many words were loaded
fileBuf   BYTE FILE_MAX + 1 DUP(0)        ; raw text of words.txt
fileLen   DWORD 0
tmpWord   BYTE 5 DUP(0)                   ; word being collected
fileName  BYTE "words.txt", 0
errFile   BYTE "Could not read words.txt. Put it in the project folder.", 0

; game variables 
secret    BYTE 5 DUP(0), 0          ; hidden word (null-terminated)
guess     BYTE 5 DUP(0), 0          ; current guess (upper case)
buf       BYTE 32 DUP(0)            ; raw text typed by the player
result    BYTE 5 DUP(0)             ; 0 = grey, 1 = yellow, 2 = green
used      BYTE 5 DUP(0)             ; 1 = this secret letter already matched
board     BYTE 30 DUP(0)            ; 6 x 5 letters  (index = row*5 + col)
boardRes  BYTE 30 DUP(0)            ; 6 x 5 results
keyState  BYTE 26 DUP(0)            ; per letter: 0 unused 1 grey 2 yellow 3 green
tries     DWORD 0

colors    DWORD COL_GREY, COL_YELLOW, COL_GREEN                 ; by result
kbColors  DWORD COL_KEY, COL_GREY, COL_YELLOW, COL_GREEN        ; by keyState

kbRow1    BYTE "QWERTYUIOP"
kbRow2    BYTE "ASDFGHJKL"
kbRow3    BYTE "ZXCVBNM"

; text
title1    BYTE "    W O R D L E", 0
menuTitle BYTE "=== W O R D L E ===", 0
menu1     BYTE "1.  Play", 0
menu2     BYTE "2.  How to Play", 0
menu3     BYTE "3.  Exit", 0
menuAsk   BYTE "Press 1-3 to choose.", 0

prompt    BYTE "Your guess: ", 0
errLen    BYTE "Please type exactly 5 letters.", 0
errChars  BYTE "Only the letters A-Z are allowed.", 0
errWord   BYTE "Not in my word list, try another.", 0
winMsg1   BYTE "You got it in ", 0
winMsg2   BYTE " tries!", 0
loseMsg   BYTE "Out of tries! The word was ", 0

hpHead    BYTE "=== HOW TO PLAY ===", 0
hp1       BYTE "  Guess the hidden 5-letter word in 6 tries.", 0
hp2       BYTE "  Type a word from the word list and press Enter.", 0
hp3       BYTE "  After each guess every letter changes colour:", 0
hp4       BYTE "    GREEN  = right letter, right place", 0
hp5       BYTE "    YELLOW = letter is in the word, wrong place", 0
hp6       BYTE "    GREY   = letter is not in the word", 0
hp7       BYTE "  Example: secret CRANE, guess CARER ->", 0
hp8       BYTE "  The last R is grey: CRANE has only one R.", 0
hp9       BYTE "  Invalid entries do not use up a try.", 0

.code

;  main : load the word list, then run the menu loop

main PROC
    call Randomize
    call LoadWords              ; read words.txt, eax = number of words
    cmp  eax, 0
    jne  words_ok
    mov  edx, OFFSET errFile    ; file missing or empty
    call WriteString
    call Crlf
    call WaitMsg
    exit
words_ok:

menu_loop:
    call ShowMenu
    call ReadChar               ; al = key pressed
    cmp  al, 'a'                ; lower case -> upper case
    jb   menu_key
    cmp  al, 'z'
    ja   menu_key
    sub  al, 32
menu_key:
    cmp  al, '1'
    je   do_play
    cmp  al, 'P'
    je   do_play
    cmp  al, '2'
    je   do_help
    cmp  al, 'H'
    je   do_help
    cmp  al, '3'
    je   quit
    cmp  al, 'X'
    je   quit
    jmp  menu_loop

do_play:
    call PlayRound
    jmp  menu_loop              
do_help:
    call HowToPlay
    jmp  menu_loop

quit:
    call Clrscr
    exit
main ENDP

;  ShowMenu : draw the main menu
ShowMenu PROC
    call Clrscr
    GotoRC 3, 28
    PrintColor menuTitle, COL_TITLE
    GotoRC 6, 30
    PrintColor menu1, COL_NORMAL
    GotoRC 8, 30
    PrintColor menu2, COL_NORMAL
    GotoRC 10, 30
    PrintColor menu3, COL_NORMAL
    GotoRC 13, 28
    PrintColor menuAsk, COL_EMPTY
    ret
ShowMenu ENDP

HowToPlay PROC
    call Clrscr
    GotoRC 1, 5
    PrintColor hpHead, COL_TITLE
    GotoRC 3, 5
    PrintColor hp1, COL_NORMAL
    GotoRC 4, 5
    PrintColor hp2, COL_NORMAL
    GotoRC 5, 5
    PrintColor hp3, COL_NORMAL
    GotoRC 7, 5
    PrintColor hp4, COL_NORMAL
    GotoRC 8, 5
    PrintColor hp5, COL_NORMAL
    GotoRC 9, 5
    PrintColor hp6, COL_NORMAL
    GotoRC 11, 5
    PrintColor hp7, COL_NORMAL
    ; CARER against CRANE : C green, A R E yellow, R grey
    INVOKE DrawTile, 14, 13, 'C', COL_GREEN
    INVOKE DrawTile, 18, 13, 'A', COL_YELLOW
    INVOKE DrawTile, 22, 13, 'R', COL_YELLOW
    INVOKE DrawTile, 26, 13, 'E', COL_YELLOW
    INVOKE DrawTile, 30, 13, 'R', COL_GREY
    GotoRC 15, 5
    PrintColor hp8, COL_NORMAL
    GotoRC 16, 5
    PrintColor hp9, COL_NORMAL
    GotoRC 19, 5
    call WaitMsg
    ret
HowToPlay ENDP

;  PlayRound : one complete game 

PlayRound PROC
    ; reset the game state with string instructions 
    mov  tries, 0
    cld
    mov  al, 0
    mov  edi, OFFSET board
    mov  ecx, 30
    rep  stosb
    mov  edi, OFFSET boardRes
    mov  ecx, 30
    rep  stosb
    mov  edi, OFFSET keyState
    mov  ecx, 26
    rep  stosb

    call PickSecret
    call Clrscr
    GotoRC 0, 20
    PrintColor title1, COL_TITLE
    call DrawBoard
    call DrawKeyboard

round_loop:                     
    cmp  tries, MAX_TRIES
    jae  round_lose

    call GetGuess               ; returns only a valid guess in 'guess'
    INVOKE ClearLine, ERR_Y

    ; store the guess in row 'tries' of the board
    mov  eax, tries
    imul eax, WORD_LEN
    mov  edi, OFFSET board
    add  edi, eax
    mov  esi, OFFSET guess
    mov  ecx, WORD_LEN
    cld
    rep  movsb

    call EvaluateGuess          ; fills 'result'

    ; store the result in row 'tries' of boardRes
    mov  eax, tries
    imul eax, WORD_LEN
    mov  edi, OFFSET boardRes
    add  edi, eax
    mov  esi, OFFSET result
    mov  ecx, WORD_LEN
    rep  movsb

    inc  tries
    call UpdateKeyboard
    call DrawBoard
    call DrawKeyboard

    ;  win? compare guess with secret
    mov  esi, OFFSET guess
    mov  edi, OFFSET secret
    mov  ecx, WORD_LEN
    cld
    repe cmpsb
    je   round_win
    jmp  round_loop

round_win:
    INVOKE ClearLine, MSG_Y
    GotoRC MSG_Y, MSG_X
    mov  eax, COL_WIN
    call SetTextColor
    mov  edx, OFFSET winMsg1
    call WriteString
    mov  eax, tries
    call WriteDec
    mov  edx, OFFSET winMsg2
    call WriteString
    mov  eax, COL_NORMAL
    call SetTextColor
    jmp  round_end

round_lose:
    INVOKE ClearLine, MSG_Y
    GotoRC MSG_Y, MSG_X
    mov  eax, COL_ERR
    call SetTextColor
    mov  edx, OFFSET loseMsg
    call WriteString
    mov  edx, OFFSET secret
    call WriteString
    mov  eax, COL_NORMAL
    call SetTextColor

round_end:
    INVOKE ClearLine, PROMPT_Y
    GotoRC PROMPT_Y, PROMPT_X
    call WaitMsg
    ret
PlayRound ENDP

;  LoadWords : read words.txt into 'wordBank'
;    Every run of exactly 5 letters in the file is one word, so it
;    works with one word per line (upper or lower case, LF or CRLF).
;    eax = number of words loaded (0 = failed)

LoadWords PROC USES ebx ecx edx esi edi
    mov  edx, OFFSET fileName
    call OpenInputFile          ; eax = file handle
    cmp  eax, INVALID_HANDLE_VALUE
    je   lw_fail
    push eax                    ; remember the handle
    mov  edx, OFFSET fileBuf
    mov  ecx, FILE_MAX
    call ReadFromFile           ; eax = bytes read
    mov  fileLen, eax
    pop  eax                    ; handle back in eax
    call CloseFile
    cmp  fileLen, 0
    je   lw_fail

    mov  ebx, fileLen
    mov  fileBuf[ebx], 0        ; 0 marks the end of the text
    inc  ebx                    ; ebx = bytes to scan
    mov  esi, OFFSET fileBuf    ; esi = read position
    mov  edi, OFFSET wordBank   ; edi = where the next word goes
    mov  ecx, 0                 ; ecx = letters in the current run
    mov  edx, 0                 ; edx = words stored so far
lw_scan:
    mov  al, [esi]
    inc  esi
    cmp  al, 'a'                ; lower case -> upper case
    jb   lw_chk
    cmp  al, 'z'
    ja   lw_chk
    sub  al, 32
lw_chk:
    cmp  al, 'A'
    jb   lw_sep
    cmp  al, 'Z'
    ja   lw_sep
    cmp  ecx, WORD_LEN          ; a letter: keep only the first 5
    jae  lw_count
    mov  tmpWord[ecx], al
lw_count:
    inc  ecx
    jmp  lw_next
lw_sep:                         ; new line / space / end of text
    cmp  ecx, WORD_LEN
    jne  lw_runend              ; not 5 letters long: ignore it
    cmp  edx, MAX_WORDS
    jae  lw_runend              ; list is full
    push esi
    mov  esi, OFFSET tmpWord
    mov  ecx, WORD_LEN
    cld
    rep  movsb                  ; save the word (edi advances by 5)
    pop  esi
    inc  edx
lw_runend:
    mov  ecx, 0                 ; start a new run
lw_next:
    dec  ebx
    jnz  lw_scan

    mov  wordCount, edx
    mov  eax, edx
    ret
lw_fail:
    mov  eax, 0
    ret
LoadWords ENDP

;  PickSecret : copy a random word-bank entry into 'secret'

PickSecret PROC USES eax ecx esi edi
    mov  eax, wordCount
    call RandomRange            ; eax = 0 .. wordCount-1
    imul eax, WORD_LEN          ; byte offset of the entry
    mov  esi, OFFSET wordBank
    add  esi, eax
    mov  edi, OFFSET secret
    mov  ecx, WORD_LEN
    cld
    rep  movsb
    ret
PickSecret ENDP

;  GetGuess : keep asking until the player types a valid word.

GetGuess PROC USES eax ebx ecx edx esi edi
gg_again:
    INVOKE ClearLine, PROMPT_Y
    GotoRC PROMPT_Y, PROMPT_X
    PrintColor prompt, COL_NORMAL
    mov  edx, OFFSET buf
    mov  ecx, 20
    call ReadString             ; eax = number of characters typed
    cmp  eax, WORD_LEN
    jne  gg_badlen

    mov  esi, OFFSET buf
    mov  edi, OFFSET guess
    mov  ecx, WORD_LEN
gg_loop:
    mov  al, [esi]
    cmp  al, 'a'                ; lower case -> upper case
    jb   gg_chk
    cmp  al, 'z'
    ja   gg_chk
    sub  al, 32
gg_chk:
    cmp  al, 'A'                ; must be A..Z
    jb   gg_badchar
    cmp  al, 'Z'
    ja   gg_badchar
    mov  [edi], al
    inc  esi
    inc  edi
    loop gg_loop

    call IsValidWord            ; eax = 1 if in the word bank
    cmp  eax, 0
    je   gg_badword
    ret

gg_badlen:
    INVOKE ShowMsg, ERR_Y, ADDR errLen, COL_ERR
    jmp  gg_again
gg_badchar:
    INVOKE ShowMsg, ERR_Y, ADDR errChars, COL_ERR
    jmp  gg_again
gg_badword:
    INVOKE ShowMsg, ERR_Y, ADDR errWord, COL_ERR
    jmp  gg_again
GetGuess ENDP

;  IsValidWord : eax = 1 if 'guess' is in the word bank, else 0

IsValidWord PROC USES ebx ecx edx esi edi
    cld
    mov  ebx, OFFSET wordBank
    mov  edx, wordCount
iv_next:
    mov  esi, OFFSET guess
    mov  edi, ebx
    mov  ecx, WORD_LEN
    repe cmpsb                  ; compare 5 letters
    je   iv_found
    add  ebx, WORD_LEN          ; next entry
    dec  edx
    jnz  iv_next
    mov  eax, 0
    ret
iv_found:
    mov  eax, 1
    ret
IsValidWord ENDP

;  EvaluateGuess : compare 'guess' with 'secret', fill result[0..4]
;    pass 1 marks the greens
;    pass 2 marks yellows; each secret letter can be used once

EvaluateGuess PROC USES eax esi edi
    mov  esi, 0
ev_pass1:
    mov  result[esi], 0
    mov  used[esi], 0
    mov  al, guess[esi]
    cmp  al, secret[esi]
    jne  ev_p1_next
    mov  result[esi], 2         ; green
    mov  used[esi], 1           ; this secret letter is taken
ev_p1_next:
    inc  esi
    cmp  esi, WORD_LEN
    jb   ev_pass1

    mov  esi, 0                 ; esi = position in guess
ev_pass2:
    cmp  result[esi], 2
    je   ev_p2_next             ; already green
    mov  al, guess[esi]
    mov  edi, 0                 ; edi = position in secret
ev_inner:
    cmp  used[edi], 0
    jne  ev_inner_next          ; this secret letter is taken
    cmp  al, secret[edi]
    jne  ev_inner_next
    mov  result[esi], 1         ; yellow
    mov  used[edi], 1
    jmp  ev_p2_next
ev_inner_next:
    inc  edi
    cmp  edi, WORD_LEN
    jb   ev_inner
ev_p2_next:
    inc  esi
    cmp  esi, WORD_LEN
    jb   ev_pass2
    ret
EvaluateGuess ENDP

;  UpdateKeyboard : colour state of each letter used in this guess.

UpdateKeyboard PROC USES eax ebx esi
    mov  esi, 0
uk_loop:
    movzx ebx, guess[esi]
    sub  ebx, 'A'               ; 0..25
    movzx eax, result[esi]
    inc  eax                    ; 1 grey, 2 yellow, 3 green
    cmp  al, keyState[ebx]
    jbe  uk_next
    mov  keyState[ebx], al
uk_next:
    inc  esi
    cmp  esi, WORD_LEN
    jb   uk_loop
    ret
UpdateKeyboard ENDP

;  Screen helpers

; ClearLine : blank 70 columns of one screen row, cursor to column 0
ClearLine PROC USES eax ecx edx, rowNum:DWORD
    mov  eax, COL_NORMAL
    call SetTextColor
    mov  dh, BYTE PTR rowNum
    mov  dl, 0
    call Gotoxy
    mov  ecx, 70
cl_loop:
    mov  al, ' '
    call WriteChar
    loop cl_loop
    mov  dh, BYTE PTR rowNum
    mov  dl, 0
    call Gotoxy
    ret
ClearLine ENDP

; ShowMsg : replace the text of a row by a coloured message
ShowMsg PROC USES eax edx, rowNum:DWORD, pMsg:PTR BYTE, clr:DWORD
    INVOKE ClearLine, rowNum
    mov  dh, BYTE PTR rowNum
    mov  dl, MSG_X
    call Gotoxy
    mov  eax, clr
    call SetTextColor
    mov  edx, pMsg
    call WriteString
    mov  eax, COL_NORMAL
    call SetTextColor
    ret
ShowMsg ENDP

; DrawTile : print " X " in a colour at (tx, ty)
DrawTile PROC USES eax edx, tx:DWORD, ty:DWORD, tch:DWORD, clr:DWORD
    mov  dl, BYTE PTR tx
    mov  dh, BYTE PTR ty
    call Gotoxy
    mov  eax, clr
    call SetTextColor
    mov  al, ' '
    call WriteChar
    mov  al, BYTE PTR tch
    call WriteChar
    mov  al, ' '
    call WriteChar
    mov  eax, COL_NORMAL
    call SetTextColor
    ret
DrawTile ENDP

; DrawBoard : the 6 x 5 grid; tile (r,c) is at (BOARD_X + 4c, BOARD_Y + 2r)
DrawBoard PROC USES eax ebx ecx edx esi edi
    mov  esi, 0                 ; esi = row
db_row:
    mov  edi, 0                 ; edi = column
db_col:
    mov  eax, esi
    imul eax, WORD_LEN
    add  eax, edi               ; eax = row*5 + col
    movzx ebx, board[eax]       ; letter (0 = empty)
    mov  ecx, edi
    shl  ecx, 2                 ; column * 4
    add  ecx, BOARD_X           ; ecx = screen x
    mov  edx, esi
    shl  edx, 1                 ; row * 2
    add  edx, BOARD_Y           ; edx = screen y
    cmp  ebx, 0
    jne  db_filled
    INVOKE DrawTile, ecx, edx, '_', COL_EMPTY
    jmp  db_next
db_filled:
    movzx eax, boardRes[eax]    ; 0 / 1 / 2
    mov  eax, colors[eax * 4]
    INVOKE DrawTile, ecx, edx, ebx, eax
db_next:
    inc  edi
    cmp  edi, WORD_LEN
    jb   db_col
    inc  esi
    cmp  esi, MAX_TRIES
    jb   db_row
    ret
DrawBoard ENDP

; DrawKbRow : one row of the on-screen keyboard
DrawKbRow PROC USES eax ebx ecx edx esi, pRow:PTR BYTE, cnt:DWORD, kx:DWORD, ky:DWORD
    mov  esi, pRow
    mov  ecx, cnt
    mov  edx, kx                ; edx = screen x of the next key
dk_loop:
    movzx eax, BYTE PTR [esi]   ; the letter
    mov  ebx, eax
    sub  ebx, 'A'
    movzx ebx, keyState[ebx]
    mov  ebx, kbColors[ebx * 4]
    INVOKE DrawTile, edx, ky, eax, ebx
    add  edx, 4
    inc  esi
    loop dk_loop
    ret
DrawKbRow ENDP

; DrawKeyboard : QWERTY keyboard coloured by what is known about each letter
DrawKeyboard PROC
    INVOKE DrawKbRow, ADDR kbRow1, 10, KB_X,     KB_Y
    INVOKE DrawKbRow, ADDR kbRow2, 9,  KB_X + 2, KB_Y + 1
    INVOKE DrawKbRow, ADDR kbRow3, 7,  KB_X + 6, KB_Y + 2
    ret
DrawKeyboard ENDP

END main