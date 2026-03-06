INCLUDE Irvine32.inc
INCLUDE macros.inc
INCLUDELIB winmm.lib

; ProtoType of a winApi function for Adding Sounds 
PlaySound PROTO,
        pszSound:PTR BYTE, ; Pointer to filename
        hmod:DWORD,        ; Unused 
        fdwSound:DWORD     ; Flags that control sound play

SND_SYNC        EQU 00000000h   ; Play and wait 
SND_ASYNC       EQU 00000001h   ; Play and continue
SND_LOOP        EQU 00000008h   
SND_FILENAME    EQU 00020000h   



.data ;======================== DATA PORTION HERE ========================================

ground BYTE " ",0

strScore BYTE "Your score is: ",0
score DD 0

xPos BYTE 0
yPos BYTE 26

screenRow db 30
screenCol db 120
temp db 0

gameGrid byte 30 * 120 dup('0')

spc db " " , 0
pole db "|" , 0
stair db "-" , 0
coin db "0" , 0
flag db "=" , 0
goomba db "G" , 0
koopa db "K" , 0
bowser db "B" , 0
mushRoom db "*" , 0

inputChar BYTE ?

; Coins Data
coinStr db "Coins: " , 0
coins DD 0

xCoinPos BYTE 0
yCoinPos BYTE 0

;Time Data
timeStr db "Time Left: ",0

;lives data
lifeStr db "Lives Remaining: " , 0
lives DD 3

; Display for main menu
myRollNum db "24i-0519" , 0
marioStr db "Super Mario " , 0
startStr db "Start Game" , 0
scoreStr db " View High Scores" , 0
exitStr db "Exit Game" , 0
choice BYTE 1     

; Player name data
playerNamePrompt db "Enter your name: ",0
playerName db 50 DUP(0) 
nameLength db 0  

; file read

mapFileName db "l1m1.txt", 0
l2Name db "l1m2.txt" , 0
l3Name db "l1m3.txt" , 0
fileHandle DWORD ?
bytesRead DWORD ?
fileBuffer byte 4096 dup(0)
errorMsg db "Error: Could not load map file!", 0
levelNum db 1

; For boss level here 
bossLevel    BYTE 0
bossMapName  BYTE "fm1.txt", 0

; Score File saving
scoreFileName db "score.txt" , 0
scoreFileHandle DWORD ?

; Enemy Data here 
; These are now empty buffers. We fill them when we load a level.
MAX_ENEMIES = 10
enemyCount BYTE 0 
enemyCurrX BYTE MAX_ENEMIES DUP(0)    
enemyCurrY BYTE MAX_ENEMIES DUP(0)    
enemyType BYTE MAX_ENEMIES DUP(0)     
enemyDirection BYTE MAX_ENEMIES DUP(1)
enemyActive BYTE MAX_ENEMIES DUP(0)   
enemyMinX BYTE MAX_ENEMIES DUP(0)     
enemyMaxX BYTE MAX_ENEMIES DUP(0)    

; Map 1 enemies 
L1_Count BYTE 4 
L1_X     BYTE 44, 71, 103, 115 
L1_Y     BYTE 26, 26, 26, 26 
L1_Type  BYTE 'G', 'K', 'G', 'K'
L1_MinX  BYTE 41, 66, 100, 110
L1_MaxX  BYTE 47, 76, 106, 120

; map 2 enemies

L2_Count BYTE 4
L2_X     BYTE 10, 41, 73 , 106
L2_Y     BYTE 26, 26, 26 , 26       
L2_Type  BYTE 'G', 'G', 'K' , 'K'
L2_MinX  BYTE 6, 37, 69 , 101
L2_MaxX  BYTE 14, 44, 77 , 114

; map 3 enemies
L3_Count BYTE 5
L3_X     BYTE 16, 27, 54, 80, 100
L3_Y     BYTE 26, 26, 26, 26, 26
L3_Type  BYTE 'K', 'K', 'G', 'G', 'K'
L3_MinX  BYTE 15, 26, 53, 75, 95
L3_MaxX  BYTE 17, 28, 55, 85, 105

; Boss Level Bowser
bowserDirY      BYTE 0          ; 0 = Up, 1 = Down
BOWSER_MIN_Y    = 7            
BOWSER_MAX_Y    = 14

;  HIGH SCORE DATA 
scoreBuffer BYTE 1000 DUP(0)       
bytesReadScore DWORD ?             
hsTitle BYTE "========= HIGH SCORES =========", 0
noScoreFileMsg BYTE "No high scores recorded yet.", 0
backMsg BYTE "Press 'x' to return to menu", 0
startX BYTE 40                    
startY BYTE 6               

; SCORE SAVING DATA 
scoreSaveBuffer BYTE 5000 DUP(0)       
totalBytes  DWORD 0               
colonStr    BYTE ": ", 0
newLine     BYTE 0Dh, 0Ah          

;  MAGNET DATA
magnetActive    BYTE 0         
magnetTimer     DWORD 0        
MAGNET_DURATION = 80

; SOUND FILES
bgMusicFile     BYTE "Title BGM.wav",0
jumpSound       BYTE "jumpMario.wav",0
coinSound       BYTE "Coin.wav",0
enemyDieSound   BYTE "enemyDie.wav",0
playerDieSound  BYTE "Player Down.wav",0
flyingSound BYTE "helicopter.wav" , 0
flagSound BYTE "flag.wav"
lvl1File        BYTE "level1.wav",0   
bossMusicFile   BYTE "bosslvl.wav",0   
powerUp BYTE "powerUp.wav" , 0

;  PAUSE MENU STRINGS
pauseMsg      BYTE "====== GAME PAUSED ======", 0
pauseOpt      BYTE "Press 'R' to Resume || 'X' to Exit", 0
blankLine     BYTE "                                    ", 0

; Power Up settings
isPoweredUp BYTE 0
flyCount BYTE 3

; Time Logic here 
timeLeft        DWORD 120       
timerCounter    DWORD 0         
timeLabel       BYTE "Time: ", 0
timeBonusMsg    BYTE "Time Bonus: ", 0

;==================================================================================================================
;=============================================================> MAIN <=============================================
;==================================================================================================================
.code
main PROC
    
   call gameMenu

   call InitializeMap
   
   call LoadLevelEnemies

   call drawMap

   call DrawPlayer

   call Randomize

  
    mov timeLeft, 120
    mov timerCounter, 0
  
	gameLoop:

    call UpdateTimer

    mov dl,0
    mov dh,0
    call Gotoxy
    mov eax , white + (blue * 16)
    call setTextColor
    mov edx,OFFSET strScore
    call WriteString
    mov eax,score
    call WriteInt

    mov dl,32
    mov dh,0
    call Gotoxy
    mov eax , white + (blue * 16)
    call setTextColor
    mov edx,OFFSET coinStr
    call WriteString
    mov eax,coins
    call WriteInt

    mov dl,57
    mov dh,0
    call Gotoxy
    mov eax , white + (blue * 16)
    call setTextColor
    cmp bossLevel , 1
    je bossL
    mWrite "World 1-1"
    jmp skipM
    bossL:
    mWrite "Boss Level"
   

    skipM:

    mov dl,80
    mov dh,0
    call Gotoxy
    mov eax ,white + (blue * 16)
    call setTextColor
    mov edx,OFFSET lifeStr
    call WriteString
    mov eax,lives
    call WriteInt

    
    mov dl, 105     
    mov dh, 0
    call Gotoxy
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET timeLabel
    call WriteString
    mov eax, timeLeft
    call WriteInt
   
    call UpdateEnemies    
    call DrawEnemies   
    mov ebx, 0              
    call CheckEnemyCollision

   

    cmp lives , 0
    jle gameLost

    call UpdateMagnetEffect

    
    call ReadKey         
    jz NoInput           

   
    mov inputChar, al    


    cmp inputChar, 'p'
    jne CheckMagnet    
    call PauseGame
    jmp NoInput
    
    CheckMagnet:
    cmp inputChar, "c"
    je ActivateMagnet

    cmp inputChar, "x"
    je exitGame

    cmp inputChar, "w"
    je moveUp

    cmp inputChar, "a"
    je moveLeft

    cmp inputChar, "d"
    je moveRight

    cmp inputChar, "f"  
    je flyCheat

    ActivateMagnet:
    mov magnetActive, 1
    mov magnetTimer, 0
    jmp NoInput

NoInput:
    
    mov eax, 200
    call Delay

    jmp gameLoop          
		;----------------- JUMP Mechanics here 
		
	moveUp:

    push eax    
    push edx    

    INVOKE PlaySound, OFFSET jumpSound, NULL, SND_ASYNC

    pop edx     
    pop eax 

   

    
    mov ecx, 5          ; Jump 5 blocks high

     

    
	jumpUp:
        
        call CheckCollision
		call CheckMovement
      
    
		call UpdatePlayer
		dec yPos
		call DrawPlayer
		mov eax, 50
		call Delay

        mov ebx , 0
        call CheckEnemyCollision
        call UpdateEnemies
        call DrawEnemies

		loop jumpUp

	
	fallDown:
		
        call CheckCollision
		call CheckMovement
       
		
            mov dl, xPos
            mov dh, yPos
            inc dh
    
            movzx eax, dh        
            mov bl, screenCol
            mul bl               
            movzx ebx, dl        
            add eax, ebx   

            cmp gameGrid[eax], 's'
            je stopFalling
            cmp gameGrid[eax], 'g'
            je stopFalling
            cmp gameGrid[eax], 'p'
            je stopFalling
            cmp gameGrid[eax], 'b'
            je stopFalling
            cmp gameGrid[eax], 'S'
            je stopFalling


            call UpdatePlayer
		    inc yPos
		    call DrawPlayer
		    mov eax, 50
		    call Delay

            mov ebx , 1
            call CheckEnemyCollision
            call UpdateEnemies
            call DrawEnemies

          
            JMP fallDown



        stopFalling:
		jmp gameLoop

	
	CheckMovement PROC
    push eax

    call ReadKey        
    jz noMovement  

    cmp al, 'd'
    je moveForward
    cmp al, 'a'
    je moveBackward
    jmp noMovement

        moveForward:
            push eax
            movzx eax, screenCol
            dec eax
            cmp xPos, al
            jge skipForward
            call UpdatePlayer
            ; check Pole collision for right movement
            mov dl, xPos
            inc dl
            mov dh, yPos
            call Gotoxy
    
            movzx eax, dh        
            mov bl, screenCol
            mul bl               
            movzx ebx, dl        
            add eax, ebx   
            cmp gameGrid[eax], 'p'
            je skipForward
            cmp gameGrid[eax] ,'b'
            je skipForward

            inc xPos
            call DrawPlayer
            call CheckCollision
            jmp skipForward

        moveBackward:
            push eax
            cmp xPos, 0
            jle skipBackward
            call UpdatePlayer
            ; check Pole collision for left movement
            mov dl, xPos
            dec dl
            mov dh, yPos
            call Gotoxy
    
            movzx eax, dh        
            mov bl, screenCol
            mul bl               
            movzx ebx, dl        
            add eax, ebx   
            cmp gameGrid[eax], 'p'
            je skipBackward
            cmp gameGrid[eax] ,'b'
            je skipBackward

            dec xPos
            call DrawPlayer
            call CheckCollision

        skipBackward:
            pop eax
            jmp noMovement

        skipForward:
            pop eax

        noMovement:
            pop eax
            ret
CheckMovement ENDP
 jmp gameLoop

;----------------------------- Move Left here --------------------------------------
 moveLeft:
            call UpdatePlayer
            cmp xPos , 0
            jle checkLevelL
            ; to check pole collision here 
            mov dl, xPos
            dec dl
            mov dh, yPos
            call Gotoxy
    
            movzx eax, dh        
            mov bl, screenCol
            mul bl               
            movzx ebx, dl        
            add eax, ebx   
            cmp gameGrid[eax] , 'p'
            je skipL
            cmp gameGrid[eax] , 'b'
            je skipL
            cmp gameGrid[eax], 'S'
            je skipL
            cmp gameGrid[eax], 'R'
            je skipL


            dec xPos
            call CheckCollision
             mov ebx , 0
             call CheckEnemyCollision
            call DrawPlayer
            jmp gameLoop

        checkLevelL:
            cmp levelNum , 1
            jle skipL          ; Can't go left from level 1

            ; Decrease level
            dec levelNum
    
      
            cmp levelNum , 2
            je level2L
            ; Level 3
            mov esi, OFFSET l3Name
            jmp loadMapL

        level2L:
            mov esi, OFFSET l2Name

        loadMapL:
            ; Copy the entire filename string
            mov edi, OFFSET mapFileName
            mov ecx, 12       
            rep movsb
    
            ; Load the new map
            call InitializeMap
            call LoadLevelEnemies
            call drawMap
    
            ; Position player at right side of the new level
            mov al, screenCol
            dec al
            mov xPos, al
            mov yPos, 26
            call DrawPlayer

            jmp fallDown

            jmp gameLoop

        skipL:
            call DrawPlayer
            jmp gameLoop
        
        

;----------------------------------- Move RIght here ---------------------------------------
	moveRight:
        call UpdatePlayer
        push eax
        movzx eax , screenCol
        dec eax
        cmp xPos , al
        jge checkLevel
        ; to check pole collision here
        mov dl, xPos
        inc dl
        mov dh, yPos
        call Gotoxy
    
        movzx eax, dh        
        mov bl, screenCol
        mul bl               
        movzx ebx, dl        
        add eax, ebx   
        cmp gameGrid[eax] , 'p'
        je skip
        cmp gameGrid[eax] , 'b'
        je skip
        cmp gameGrid[eax], 'S'
        je skip
        cmp gameGrid[eax], 'R'
        je skip
        inc xPos
        call CheckCollision
        push 0
        call CheckEnemyCollision

    skip:
        pop eax
        call DrawPlayer

        jmp fallDown

        jmp gameLoop

    checkLevel:
        cmp levelNum , 3
        jge gameLoop       
      
        inc levelNum
    
        
        cmp levelNum , 2
        je level2R
       
        mov esi, OFFSET l3Name
        jmp loadMapR

    level2R:
        mov esi, OFFSET l2Name

    loadMapR:
        
        mov edi, OFFSET mapFileName
        mov ecx, 12       
        rep movsb
    
       
        call InitializeMap
        call LoadLevelEnemies
        call drawMap
    
       
        mov xPos, 0
        mov yPos, 26
        call DrawPlayer
    
        jmp gameLoop

    ;------------------------------------------------------------------------ This function is for the cheat code 
    FlyCheat:

       cmp flyCount , 0
       jle gameLoop

       dec flyCount

        push eax    
        push edx    
        INVOKE PlaySound, OFFSET flyingSound, NULL, SND_ASYNC OR SND_FILENAME
        pop edx     
        pop eax 

         call UpdateTimer


        
        mov ecx, 15          
    
    FlyLoop:
      
        call CheckMovement   
        
        cmp yPos, 4          
        jle HoverSetup       

        call UpdatePlayer    
        dec yPos             ; Move Up
        call DrawPlayer      
        
        mov eax, 50          
        call Delay

        
        push ecx             
        mov ebx, 0
        call CheckEnemyCollision
        call UpdateEnemies
        call DrawEnemies
        pop ecx              

        loop FlyLoop

  
    HoverSetup:
       
        mov ecx, 60

    ; 3. Floating in Air
    HoverLoop:
       
        call CheckMovement   
        ; ---------------------------------------------------

        ; Redraw player in case they moved Left/Right
        call DrawPlayer

        mov eax, 50
        call Delay

       
        push ecx
        mov ebx, 0
        call CheckEnemyCollision
        call UpdateEnemies
        call DrawEnemies
        pop ecx

        loop HoverLoop

  
    jmp fallDown
    
    gameLost:
    call Clrscr

    call SaveScoreReadWrite

    mov dh , 15
    mov dl , 50
    call Gotoxy

    mov eax , red + (black * 16)
    call setTextcolor

    mWrite "You Lost :( , Donot try again" , 0
   
    call Readchar
    cmp al , 'x'
    je exitGame
    


	exitGame:
	exit
main ENDP

;============================================================================================================
;========================================== Game Functions start here =======================================
;============================================================================================================

DrawPlayer PROC
    
     mov eax , 0
	 mov al , 2
	 mov ebx , 16
	 mul ebx
	 call SetTextColor   
  
	
	mov dl,xPos
	mov dh,yPos
	call Gotoxy
	mov al,"X"
	call WriteChar
	ret
DrawPlayer ENDP

UpdatePlayer PROC
    pushad
    
    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    
   
    movzx eax, dh        
    mov bl, screenCol
    mul bl               
    movzx ebx, dl        
    add eax, ebx         
    
   
    cmp gameGrid[eax], 's'
    je drawSoilBg
    cmp gameGrid[eax], 'g'
    je drawGrassBg
    cmp gameGrid[eax] , 'B'
    je drawBg
    cmp gameGrid[eax] , 'F'
    je drawLava
    
  
    mov eax, 16          
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp doneUpdate
    
drawSoilBg:
    mov eax, 6*16      
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp doneUpdate
    
drawGrassBg:
    mov eax, 2*16        
    call SetTextColor
    mov edx, offset spc
    call WriteString
     jmp doneUpdate

drawBg:
    mov eax, black*16        
    call SetTextColor
    mov edx, offset spc
    call WriteString
     jmp doneUpdate

drawLava:
    mov eax, red*16        
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp doneUpdate


    
doneUpdate:
    popad
    ret
UpdatePlayer ENDP

; =========================================================> Proc for map drawing
initializeMap PROC
pushad
call Clrscr

mov edx, OFFSET mapFileName
call OpenInputFile
mov fileHandle, eax


mov eax, fileHandle
mov edx, OFFSET fileBuffer
mov ecx, 4096
call ReadFromFile


mov eax, fileHandle
call CloseFile


mov esi, OFFSET fileBuffer
mov edi, OFFSET gameGrid
mov ecx, 4096 
xor ebx, ebx

copyLoop:
    cmp ecx, 0
    je doneCopy
    
    
    cmp ebx, 3600
    jge doneCopy
    
    mov al, [esi]
    
   
    cmp al, 0Ah
    je skipChar
    cmp al, 0Dh
    je skipChar
    
    
    mov [edi], al
    inc edi
    inc ebx
    
skipChar:
    inc esi
    dec ecx                 
    jmp copyLoop

doneCopy:
popad
ret
initializeMap ENDP

;========================================== Map Drawing 

drawMap PROC
    pushad
    mov esi, offset gameGrid
    mov ecx, 120*30
    mov ebx , 0
    
L1:
    mov dl, [esi]           ; Load current character
   

    
    cmp dl, '0'
    jne notSky
    mov eax, 16             ; blue color background
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp skipDraw
    
notSky:
    cmp dl, 's'
    jne notSoil
    mov eax, brown*16       ; Brown color
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp skipDraw
    
notSoil:
    cmp dl, 'g'
    jne notGrass
    mov eax, green*16
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp skipDraw
    
notGrass:
    cmp dl, 'p'
    jne notPole
    mov eax, 10*16          ; Light Green color background
    call SetTextColor
    mov edx, offset pole
    call WriteString
    jmp skipDraw
    
notPole:
    cmp dl, 'b'
    jne notStair
    mov eax, brown*16
    call SetTextColor
    mov edx, offset stair
    call WriteString
    jmp skipDraw
    
notStair:
   cmp dl , 'c'
   jne notCoin
    cmp bossLevel , 1
    je blackbg
    mov eax,  yellow + (blue * 16)
    jmp skipDrawbg
    blackbg:
     mov eax,  yellow + (black * 16)
     skipDrawbg:
    call SetTextColor
    mov edx, offset coin
    call WriteString
    jmp skipDraw


notCoin:
   cmp dl , 'l'
   jne notCloud
    mov eax, (white * 16)
    call SetTextColor
    mov edx, offset spc
    call WriteString
    jmp skipDraw

 
notCloud:
   cmp dl , 'f'
   jne notFlag
    mov eax, (white * 16)
    call SetTextColor
    mov edx, offset flag
    call WriteString
    jmp skipDraw

notFlag:
   cmp dl , 'G'
   jne notGoomba
   mov eax , brown + (blue * 16)
   call SetTextColor
   mov edx , offset goomba
   call writeString
  
   jmp skipDraw

notGoomba:
   cmp dl , 'K'
   jne notKoopa
   mov eax , green + (blue * 16)
   call SetTextColor
   mov edx , offset koopa
   call writeString
  
   jmp skipDraw

notKoopa:
  cmp dl , 'S'
  jne notStone
  mov eax , gray * 16
  call SetTextColor
  mov edx , offset spc
  call writeString

  jmp skipDraw

  notStone:
  cmp dl , 'B'
  jne notBG
  mov eax , black * 16
  call SetTextColor
  mov edx , offset spc
  call writeString

  jmp skipDraw

  notBG:
  cmp dl , 'F'
  jne notLava
  mov eax , red*16
  call setTextColor
   mov edx , offset spc
  call writeString
  
  jmp skipDraw

  notLava:
  cmp dl , 'R'
  jne notRod
  mov eax , red*16
  call setTextColor
  mov edx , offset spc
  call writeString
  jmp skipDraw

  notRod:
  cmp dl , 'M'
  jne notMushroom
  mov eax , red*16
  call setTextColor
  mov edx , offset mushRoom
  call writeString
  jmp skipDraw



  notMushroom:
  


skipDraw:
    inc esi
    dec ecx
    jnz L1
    
    popad
    ret
drawMap ENDP




 ; ==========================> Game's Menu Proc here <==========================
gameMenu PROC
    call Clrscr    
    
     INVOKE PlaySound, OFFSET bgMusicFile, NULL, SND_ASYNC OR SND_LOOP
    
    mov eax, green + (black * 16)
    call SetTextColor

    
   
    mov dl, 55 
    mov dh, 2
    call Gotoxy
    mov edx, OFFSET myRollNum
    call WriteString
    
    
    mov dl, 54
    mov dh, 5
    call Gotoxy
    mov edx, OFFSET marioStr
    call WriteString
    
    
    mov dl, 55         
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET startStr
    call WriteString
    
    mov dl, 52           
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET scoreStr
    call WriteString

    mov dl , 52
    mov dh , 14
    call Gotoxy
    mWrite " Instructions" , 0
    
    mov dl, 55         
    mov dh, 16
    call Gotoxy
    mov edx, OFFSET exitStr
    call WriteString
    
   
    mov dl, 52
    mov dh, 10
    call Gotoxy
    mov al, '>'         
    call WriteChar
    
    mov choice, 1    
    
menuLoop:
   
    call ReadChar
    mov inputChar, al
    
   
    cmp inputChar, 'w'
    je moveUpMenu
    cmp inputChar, 's'
    je moveDownMenu
    cmp inputChar, 13 
    je selectOption
    
    jmp menuLoop
    
moveUpMenu:

    cmp choice, 1
    je menuLoop 
    

    call removechoiceIndicator
    
    dec choice
    call drawchoiceIndicator
    jmp menuLoop
    
moveDownMenu:
    
    cmp choice, 4
    je menuLoop
    
    
    call removechoiceIndicator
    
    inc choice
    call drawchoiceIndicator
    jmp menuLoop
    
selectOption:
    cmp choice, 1
    je startGame
    cmp choice, 2
    je viewScores
    cmp choice, 3
    je viewInstruction
    
startGame:
    call Clrscr         
    
    ; first takes the players name 
    mov eax, white + (blue * 16)
    call SetTextColor
    
    
    mov dl, 50          
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET playerNamePrompt
    call WriteString
    
    mov dl, 50
    mov dh, 12
    call Gotoxy

    mov eax, white + (Black * 16)
    call SetTextColor
    
   
    mov edx, OFFSET playerName
    mov ecx, SIZEOF playerName - 1  
    call ReadString
    mov nameLength, al 
    
    INVOKE PlaySound, NULL, NULL, 0
    ret
    
viewScores:
   
    jmp DisplayHighScores

viewInstruction:

    call Clrscr
    
    mov dl, 50
    mov dh, 10
    call Gotoxy
    mWrite "Press 'W' to Jump" , 0

    mov dl, 50
    mov dh, 12
    call Gotoxy
    mWrite "Press 'D' to move Forward" , 0

    mov dl, 50
    mov dh, 14
    call Gotoxy
    mWrite "Press 'S' to move Back" , 0

    mov dl, 50
    mov dh, 16
    call Gotoxy
    mWrite "Press 'C' to activate Coin Magnet" , 0

    mov dl, 50
    mov dh, 18
    call Gotoxy
    mWrite "G is Goomba" , 0

    mov dl, 50
    mov dh, 20
    call Gotoxy
    mWrite "K is Kroopa Troopa" , 0

    mov dl, 50
    mov dh, 22
    call Gotoxy
    mWrite "B is Bower ( Boss Level )" , 0

  
    mov dl, 50
    mov dh, 24
    call Gotoxy
    mWrite "Press 'X' to Return to Menu" , 0

   
waitForInput:
    call ReadChar      
    
    cmp al, 'x'         
    je gotoMenu
    cmp al, 'X'        
    je gotoMenu

    jmp waitForInput    

gotoMenu:
    jmp gameMenu        


 
   
exitFromMenu:
    INVOKE PlaySound, NULL, NULL, 0
    exit
    
gameMenu ENDP

removechoiceIndicator PROC
    push edx
    
   
    mov dl, 52
    mov dh, 8            
    add dh, choice
    add dh, choice    ; each opt after 2 row
    call Gotoxy
    
    mov al, ' '          ; each opt after 2 row
    call WriteChar
    
    pop edx
    ret
removechoiceIndicator ENDP

drawchoiceIndicator PROC
    push edx
    
    mov dl, 52
    mov dh, 8            
    add dh, choice
    add dh, choice    ; each opt after 2 row
    call Gotoxy
    
    mov al, '>'          
    call WriteChar
    
    pop edx
    ret
drawchoiceIndicator ENDP

; ================================= > Check Collision (Coin, Rod, Lava, Flag)
CheckCollision PROC
    pushad
    
   
    mov dl, xPos
    mov dh, yPos
    
    
    movzx eax, dh        
    mov bl, screenCol
    mul bl                
    movzx ebx, dl        
    add eax, ebx
    
    mov bl, gameGrid[eax] 
    
    ; Checking Coin Collision
    cmp bl, 'c'
    je coinCollected

    cmp bl, 'M'
    je mushroomCollected

    ; Checking if we have hit flag which means level is cleared
    cmp bl, 'f'
    je flagHit

    mov dl, xPos
    mov dh, yPos
    inc dh              ; Look 1 block down
    
    movzx eax, dh
    mov bl, screenCol
    mul bl
    movzx ebx, dl
    add eax, ebx
    
    cmp gameGrid[eax], 'F' ; Checking for lava in which we sink
    je lavaSinkSequence

   ; Checking Collision with fire rods which give damage

    mov dl, xPos
    inc dl
    mov dh, yPos
    
    movzx eax, dh
    mov bl, screenCol
    mul bl
    movzx ebx, dl
    add eax, ebx
    
    cmp gameGrid[eax], 'R'
    je rodHit


    mov dl, xPos
    cmp dl, 0
    jle SkipLeftCheck
    dec dl
    mov dh, yPos
    movzx eax, dh
    mov bl, screenCol
    mul bl
    movzx ebx, dl
    add eax, ebx
    cmp gameGrid[eax], 'R'
    je rodHit

SkipLeftCheck:
    popad
    mov al, 0
    ret



flagHit:
    ; 1. Check if this is the trigger for the Boss Level 
    cmp levelNum, 3
    jne notBossTrigger

    mov bossLevel, 1


    push eax    
    push edx    
    INVOKE playSound, OFFSET flagSound, NULL, SND_ASYNC OR SND_FILENAME
    pop edx     
    pop eax

    ; Time bonus calculation 
    mov eax, timeLeft   
    mov ebx, 50       
    mul ebx             
    add score, eax      
    
    mov timeLeft, 120   
    ; ============================================================

   
    mov esi, OFFSET bossMapName
    mov edi, OFFSET mapFileName
    mov ecx, 12         
    cld                 
    rep movsb


    call InitializeMap
    call LoadLevelEnemies 
    call drawMap

    ; ============================================================

    ; 5. Reset Player Position
    mov xPos, 2
    mov yPos, 26
    call DrawPlayer
    
    popad
    mov al, 0
    ret

notBossTrigger:
    popad
    mov al, 0
    ret

coinCollected:
     push eax    
     push edx    
     INVOKE PlaySound, OFFSET coinSound, NULL, SND_ASYNC OR SND_FILENAME
     pop edx     
     pop eax     

      

    inc coins
    add score , 300
    cmp bossLevel , 1
    je blackbg
    mov gameGrid[eax], '0'
    jmp skipB

    blackbg:
    mov gameGrid[eax], 'B'
     
    skipB:
    push edx
    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    cmp bossLevel , 1
    je blackbg1
    mov eax, 16
    jmp skipB1
    blackbg1:
    mov eax , black * 16
    skipB1:
    call SetTextColor
    mov edx, offset spc
    call WriteString
    pop edx
    
    popad
    mov al, 0
    ret

rodHit:
    push eax     
    push edx
    INVOKE PlaySound, OFFSET playerDieSound, NULL, SND_ASYNC OR SND_FILENAME

     


    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    mov eax, white + (red * 16) 
    call SetTextColor
    mov al, 'X'
    call WriteChar
    
    mov eax, 200
    call Delay

    pop edx
    pop eax

    dec lives
    dec yPos            
    call DrawPlayer     
    popad
    mov al, 0
    ret

lavaSinkSequence:
    pushad
    INVOKE PlaySound, OFFSET playerDieSound, NULL, SND_ASYNC OR SND_FILENAME

     

    mov eax, red + (red * 16)
    call SetTextColor
    mov ecx, 3
    SinkingLoop:
        mov dl, xPos
        mov dh, yPos
        call Gotoxy
        mov al, 'X'
        call WriteChar
        mov eax, 300
        call Delay
        mov dl, xPos
        mov dh, yPos
        call Gotoxy
        mov eax, red + (red * 16)
        call SetTextColor
        mov edx, offset spc
        call WriteString
        inc yPos
        loop SinkingLoop
    mov lives, 0        
    popad
    mov al, 0
    ret

mushroomCollected:
   
    push eax    
    push edx    
    INVOKE PlaySound, OFFSET powerUp, NULL, SND_ASYNC OR SND_FILENAME
    pop edx     
    pop eax     

   
    add lives, 2

   
    mov isPoweredUp, 1

   
    mov gameGrid[eax], '0' 

   
    push edx
    mov dl, xPos
    mov dh, yPos
    call Gotoxy
    mov eax, 16          
    call SetTextColor
    mov edx, offset spc
    call WriteString
    pop edx
    
    popad
    mov al, 0
    ret
        
CheckCollision ENDP

; Enemy Procedures 

; ==========================> Draw Enemies <==========================
DrawEnemies PROC
    pushad                  

    movzx ecx, enemyCount    
    cmp ecx, 0              
    je DoneDraw

    mov esi, 0          

DrawLoop:
    ; 1. Check if this specific enemy is alive
    cmp enemyActive[esi], 1 
    jne NextEnemy            

    mov al, enemyType[esi]
    
    cmp al, 'G'
    je DrawGoomba
    cmp al, 'K'
    je DrawKoopa
    cmp al, 'B'             ; Check for Bowser
    je DrawBowser
    
    jmp NextEnemy   
    
DrawBowser:
    ;  FIX: Draw Red on Black Background 
    mov eax, red + (black * 16) 
    call SetTextColor
      
    push edx
    mov dl, enemyCurrX[esi]
    mov dh, enemyCurrY[esi]
    call Gotoxy
    mov al, 'B'
    call WriteChar
    pop edx
    
    jmp NextEnemy 

DrawGoomba:
    mov eax, brown + (blue * 16) 
    call SetTextColor
    mov edx, OFFSET goomba  
    jmp RenderEnemy

DrawKoopa:
    mov eax, green + (blue * 16)
    call SetTextColor
    mov edx, OFFSET koopa

RenderEnemy:
    push edx                
    mov dl, enemyCurrX[esi] 
    mov dh, enemyCurrY[esi] 
    call Gotoxy
    pop edx                  
    call WriteString

NextEnemy:
    inc esi                 
    loop DrawLoop            
DoneDraw:
    popad                   
    ret
DrawEnemies ENDP

; ==========================> Update Enemies (Movement) <==========================
UpdateEnemies PROC
    pushad                  

    movzx ecx, enemyCount 
    cmp ecx, 0
    je DoneUpdate

    mov esi, 0              

UpdateLoop:
    cmp enemyActive[esi], 1
    jne NextEnemyUpdate      

    
    mov dl, enemyCurrX[esi]
    mov dh, enemyCurrY[esi]
    call Gotoxy

  
    cmp enemyType[esi], 'B'
    je EraseBowser

   
    mov eax, 16             
    call SetTextColor
    jmp DrawErasure

EraseBowser:
    
    mov eax, black * 16     ; Black Background
    call SetTextColor

DrawErasure:
    mov al, ' '              
    call WriteChar
    ; ========================================================

    ; 2. Check if this is Bowser Logic
    cmp enemyType[esi], 'B'
    jne StandardEnemyLogic
    jmp UpdateBowser        

    
StandardEnemyLogic:
    cmp enemyDirection[esi], 1
    je MoveRight

MoveLeft:
    dec enemyCurrX[esi]      
    mov al, enemyCurrX[esi]
    cmp al, enemyMinX[esi]  
    jg NextEnemyUpdate      
    mov enemyDirection[esi], 1 
    jmp NextEnemyUpdate

MoveRight:
    inc enemyCurrX[esi]      
    mov al, enemyCurrX[esi]
    cmp al, enemyMaxX[esi]  
    jl NextEnemyUpdate      
    mov enemyDirection[esi], 0
    jmp NextEnemyUpdate

; The following line create a zig zag movement of bowser
    
UpdateBowser:
    
    cmp enemyDirection[esi], 1
    je BowserRight


BowserLeft:
    dec enemyCurrX[esi]
    mov al, enemyCurrX[esi]
    cmp al, enemyMinX[esi]
    jg BowserVertical
    mov enemyDirection[esi], 1 
    jmp BowserVertical

BowserRight:
    inc enemyCurrX[esi]
    mov al, enemyCurrX[esi]
    cmp al, enemyMaxX[esi]
    jl BowserVertical
    mov enemyDirection[esi], 0 

BowserVertical:
    
    cmp bowserDirY, 0
    je BowserUp

BowserDown:
    inc enemyCurrY[esi]        
    cmp enemyCurrY[esi], BOWSER_MAX_Y
    jl NextEnemyUpdate
    mov bowserDirY, 0          
    jmp NextEnemyUpdate

BowserUp:
    dec enemyCurrY[esi]        
    cmp enemyCurrY[esi], BOWSER_MIN_Y
    jg NextEnemyUpdate
    mov bowserDirY, 1          
    jmp NextEnemyUpdate

NextEnemyUpdate:
    inc esi              
    
    dec ecx             
    jnz UpdateLoop      

DoneUpdate:
    popad
    ret
UpdateEnemies ENDP
; ==========================> Check Enemy Collision <==========================
; we will pass an argument to it usinge ebx if ebx = 1, jumping else running

CheckEnemyCollision PROC
    pushad
    
    movzx ecx, enemyCount   
    cmp ecx, 0
    je NoCollisionDetected

    mov esi, 0

CollisionLoop:
   
    cmp enemyActive[esi], 1
    jne NextCollisionCheck

   
    mov al, xPos
    cmp al, enemyCurrX[esi]
    jne NextCollisionCheck

    
    mov al, yPos
    cmp al, enemyCurrY[esi]
    jne NextCollisionCheck

    cmp isPoweredUp, 1      
    je ConsumePowerUp      

 
    cmp bx, 1                  
    je EnemyDie                 
    jmp MarioDie                

    
ConsumePowerUp:
    mov isPoweredUp, 0      
    jmp EnemyDie            ; Enemy dies in both states when power up is active 
    

EnemyDie:
    push eax    
    push edx    
    INVOKE PlaySound, OFFSET enemyDieSound, NULL, SND_ASYNC
    pop edx     
    pop eax 

    
    cmp enemyType[esi], 'B'
    je BowserHit

   
    mov enemyActive[esi], 0    
    
   
    mov dl, enemyCurrX[esi]
    mov dh, enemyCurrY[esi]
    call Gotoxy
    mov eax, 16                  
    call SetTextColor
    mov al, ' '
    call WriteChar

   
    cmp enemyType[esi], 'G'
    je ScoreGoomba
    add score, 150
    jmp FinishCollision

BowserHit:
    add score, 5000
    mov enemyActive[esi], 0 
    
   
    call Clrscr
    mov dh, 15          
    mov dl, 30         
    call Gotoxy
    mWrite "YOU WOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOON", 0
    
  
    jmp FinishCollision

ScoreGoomba:
    add score, 100
    jmp FinishCollision

MarioDie:
    push eax     
    push edx
    INVOKE PlaySound, OFFSET playerDieSound, NULL, SND_ASYNC
    pop edx
    pop eax

    dec lives

    call DrawPlayer         
    
    mov eax, 250
    call Delay
    
    jmp FinishCollision

NextCollisionCheck:
    inc esi
    dec ecx             
    jnz CollisionLoop  

FinishCollision:

NoCollisionDetected:
    popad
    ret
CheckEnemyCollision ENDP


LoadLevelEnemies PROC
    pushad

    cmp bossLevel, 1
    je LoadBossEnemies

   
    cmp levelNum, 1
    je LoadL1
    cmp levelNum, 2
    je LoadL2
    cmp levelNum, 3
    je LoadL3
    jmp DoneLoad 

  
  LoadBossEnemies:
    
    mov enemyCount, 1   
    
   
    mov edi, 0
    
    mov enemyCurrX[edi], 100   
    mov enemyCurrY[edi], 9    
    mov enemyType[edi], 'B'     
    mov enemyActive[edi], 1     
    
  
    mov enemyMinX[edi], 100      
    mov enemyMaxX[edi], 119     

   
    mov enemyDirection[edi], 0  
    mov bowserDirY, 0         
    
    jmp DoneLoad

LoadL1:

    mov al, L1_Count
    mov enemyCount, al       
    mov esi, OFFSET L1_X     
    mov ebx, OFFSET L1_Y     
    mov edx, OFFSET L1_Type  
    jmp StartCopy

LoadL2:
    mov al, L2_Count
    mov enemyCount, al
    mov esi, OFFSET L2_X
    mov ebx, OFFSET L2_Y
    mov edx, OFFSET L2_Type
    jmp StartCopy

LoadL3:
    mov al, L3_Count
    mov enemyCount, al
    mov esi, OFFSET L3_X
    mov ebx, OFFSET L3_Y
    mov edx, OFFSET L3_Type
    jmp StartCopy

StartCopy:
    mov ecx, 0
    mov cl, enemyCount
    mov edi, 0 

CopyLoop:
    mov al, [esi]
    mov enemyCurrX[edi], al
    inc esi

    mov al, [ebx]
    mov enemyCurrY[edi], al
    inc ebx

    mov al, [edx]
    mov enemyType[edi], al
    inc edx

    mov enemyActive[edi], 1      
    mov enemyDirection[edi], 1   

    push esi 
    
    cmp levelNum, 1
    je CopyL1Bounds
    cmp levelNum, 2
    je CopyL2Bounds
    jmp CopyL3Bounds

CopyL1Bounds:
    mov esi, OFFSET L1_MinX
    add esi, edi             
    mov al, [esi]
    mov enemyMinX[edi], al
    mov esi, OFFSET L1_MaxX
    add esi, edi
    mov al, [esi]
    mov enemyMaxX[edi], al
    jmp FinishBounds

CopyL2Bounds:
    mov esi, OFFSET L2_MinX
    add esi, edi
    mov al, [esi]
    mov enemyMinX[edi], al
    mov esi, OFFSET L2_MaxX
    add esi, edi
    mov al, [esi]
    mov enemyMaxX[edi], al
    jmp FinishBounds

CopyL3Bounds:
    mov esi, OFFSET L3_MinX
    add esi, edi
    mov al, [esi]
    mov enemyMinX[edi], al
    mov esi, OFFSET L3_MaxX
    add esi, edi
    mov al, [esi]
    mov enemyMaxX[edi], al

FinishBounds:
    pop esi 
    inc edi
    dec cl
    jnz CopyLoop

DoneLoad:
    popad
    ret
LoadLevelEnemies ENDP

;--------------------------- High score PROC ------------------------

DisplayHighScores PROC
    call Clrscr

    mov dl, 45
    mov dh, 3
    call Gotoxy
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET hsTitle
    call WriteString

    
    mov edx, OFFSET scoreFileName
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je FileError

    mov scoreFileHandle, eax

    ; 3. Read File
    mov eax, scoreFileHandle
    mov edx, OFFSET scoreBuffer
    mov ecx, SIZEOF scoreBuffer
    call ReadFromFile
    
    mov scoreBuffer[eax], 0         ;  null terminator
    mov bytesReadScore, eax


    mov eax, scoreFileHandle
    call CloseFile

    
    
    mov eax, white + (black * 16)
    call SetTextColor

    
    mov dl, startX
    mov dh, startY
    call Gotoxy

    mov esi, OFFSET scoreBuffer

PrintLoop:
    mov al, [esi]           
    cmp al, 0               
    je DonePrinting

    
    cmp al, 0Ah 
    je NewLineFound

    cmp al, 0Dh
    je SkipChar


    call WriteChar
    jmp SkipChar

NewLineFound:
    inc dh                  
    mov dl, startX         
    call Gotoxy
    
SkipChar:
    inc esi                 
    jmp PrintLoop

DonePrinting:
    jmp DrawBackButton
    

FileError:
    mov dl, 48
    mov dh, 8
    call Gotoxy
    mov eax, red + (black * 16)
    call SetTextColor
    mov edx, OFFSET noScoreFileMsg
    call WriteString

DrawBackButton:
    mov dl, 48
    mov dh, 25
    call Gotoxy
    mov eax, white + (black * 16)
    call SetTextColor
    mov edx, OFFSET backMsg
    call WriteString

WaitForKey:
    call ReadChar
    cmp al, 'x'
    je GoBack
    cmp al, 'X'
    je GoBack
    jmp WaitForKey

GoBack:
    jmp gameMenu

DisplayHighScores ENDP

;==========================================> Score Scoring is done here <==========================================

SaveScoreReadWrite PROC
    pushad

    ; reads the already existing Data
    mov edx, OFFSET scoreFileName
    call OpenInputFile
    
    cmp eax, INVALID_HANDLE_VALUE
    je FileNotExist
    
    mov fileHandle, eax

    ; Read content into scoreBuffer
    mov edx, OFFSET scoreSaveBuffer
    mov ecx, SIZEOF scoreSaveBuffer
    call ReadFromFile
    
    mov totalBytes, eax          
    
    mov eax, fileHandle
    call CloseFile
    jmp PrepareAppend

FileNotExist:
    mov totalBytes, 0            

PrepareAppend:

    mov edi, OFFSET scoreSaveBuffer
    add edi, totalBytes          ; to point at the end of the string 

    
    mov esi, OFFSET playerName

CopyNameLoop:
    mov al, [esi]
    cmp al, 0                    ; Stop when we reach the end of the string 
    je DoneName
    mov [edi], al                
    inc esi
    inc edi
    inc totalBytes              
    jmp CopyNameLoop

DoneName:

    mov al, ':'
    mov [edi], al
    inc edi
    inc totalBytes

    mov al, ' '
    mov [edi], al
    inc edi
    inc totalBytes

    mov eax, score
    
    ; If score is 0, just write '0'
    cmp eax, 0
    jne SetupConversion
    mov byte ptr [edi], '0'
    inc edi
    inc totalBytes
    jmp AddNewLine

SetupConversion:
    ; divding the score by 10 inorder to extract each digit for conversion 
   
    mov ecx, 0                  
    mov ebx, 10                  ; Divisor

DivideLoop:
    mov edx, 0
    div ebx                      ; Remainder in DL
    push dx                      
    inc ecx                    
    test eax, eax          
    jnz DivideLoop

    
PopLoop:
    pop dx
    add dl, '0'                  ; Converting the score into characters to be written into the file
    mov [edi], dl
    inc edi
    inc totalBytes
    loop PopLoop

    
AddNewLine:
    mov al, 0Dh
    mov [edi], al
    inc edi
    inc totalBytes

    mov al, 0Ah 
    mov [edi], al
    inc edi
    inc totalBytes

    ; Now writing everthing back into the file 
    
    mov edx, OFFSET scoreFileName
    call CreateOutputFile
    mov fileHandle, eax

    
    mov edx, OFFSET scoreSaveBuffer
    mov ecx, totalBytes       
    call WriteToFile

    mov eax, fileHandle
    call CloseFile

    popad
    ret
SaveScoreReadWrite ENDP

;========================================> Magnet Coin <==========================================

UpdateMagnetEffect PROC
    pushad

    cmp magnetActive, 1
    jne ExitMagnet


    inc magnetTimer
    cmp magnetTimer, MAGNET_DURATION
    jg TurnOffMagnet


   
    mov cl, -3              ; Y Offset

ScanRowLoop:
    cmp cl, 4
    jge DoneScanning

    mov ch, -3              ; X Offset

ScanColLoop:
    cmp ch, 4              
    jge NextRow

    mov dl, xPos
    add dl, ch              ; dl = PlayerX + OffsetX
    
   
    cmp dl, 0
    jl NextCol
    cmp dl, 119
    jg NextCol

    mov dh, yPos
    add dh, cl              ; dh = PlayerY + OffsetY
    
    ; Boundary Check Y
    cmp dh, 0
    jl NextCol
    cmp dh, 29
    jg NextCol

   
    push edx        

    movzx eax, dh
    movzx ebx, screenCol
    mul ebx          
    

    pop edx             

    movzx ebx, dl     
    add eax, ebx  


    cmp gameGrid[eax], 'c'  
    jne NextCol

    ; when coin is found in our next 3 blocks
    inc coins
    add score, 300
    mov gameGrid[eax], '0' 

     push eax    
     push edx    
     INVOKE PlaySound, OFFSET coinSound, NULL, SND_ASYNC OR SND_FILENAME
     pop edx     
     pop eax    

    push edx           
    call Gotoxy     
    cmp bossLevel , 1
    je blackM
    mov eax, 16 
    jmp skipM ; Re drawing sky as coin is removed
    blackM:
    mov eax, black * 16 
    skipM:
    call SetTextColor
    mov al, ' '
    call WriteChar
    pop edx             

NextCol:
    inc ch
    jmp ScanColLoop

NextRow:
    inc cl
    jmp ScanRowLoop

TurnOffMagnet:
    mov magnetActive, 0
    mov magnetTimer, 0
   


DoneScanning:
ExitMagnet:
    popad
    ret
UpdateMagnetEffect ENDP

;=================================>            Pause Game

PauseGame PROC
    pushad

    INVOKE PlaySound, NULL, NULL, 0

    mov eax, white + (red * 16)
    call SetTextColor

    mov dl, 0
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET blankLine
    call WriteString

    mov dl, 30
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET pauseMsg
    call WriteString

    mov dl, 60
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET pauseOpt
    call WriteString

PauseLoop:
    call ReadChar        
    
    cmp al, 'r'          
    je ResumeGame

    cmp al, 'x'          
    je ExitGameFromPause

    jmp PauseLoop        

ExitGameFromPause:
    popad
    exit                 

ResumeGame:
   
    INVOKE PlaySound, OFFSET bgMusicFile, NULL, SND_ASYNC OR SND_LOOP
    
    popad
    ret
PauseGame ENDP
;==================================== Time Logic
UpdateTimer PROC
    pushad

    inc timerCounter
    
    ; In game loop, everytime its called and its value increments. So when i reaches 10 we say 1 sec has passed
    cmp timerCounter, 10    
    jl SkipTimerUpdate

  
    dec timeLeft
    mov timerCounter, 0     

    cmp timeLeft, 0
    jg SkipTimerUpdate
    
   ; If given time is Up, Mario dies
    mov lives, 0
    popad
  
    ret

SkipTimerUpdate:
    popad
    ret
UpdateTimer ENDP

end main