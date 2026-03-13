#Final Project Jayden Berard

# Memory mapped addresses of device fields.
.eqv kbInCtl 0xFFFF0000		# 0xFFFF0000 rcv contrl
.eqv kbInData 0xFFFF0004	# 0xFFFF0004 rcv data
.eqv dispOutCtl 0xFFFF0008	# 0xFFFF0008 tx contrl
.eqv dispOutData 0xFFFF000C	# 0xFFFF000c tx data
	
# buffer address in $a0
# number of characters to output in $a1

.globl commandTable

.data 

#resetI: .word 0


.text

commandTable:		

	la      $t1, dispOutCtl		# Load address of output control word into $t1
	la	$t5, dispOutData	# Load address of output data word into $t5
	li	$t2, 0			# Initialize counter
	

loop:
	#lw	$t3, 0($t1)		# Read control word
	#andi	$t3, $t3, 0x0001  	# Extract ready bit 
	#beq	$t3, $0, loop 		# Poll till ready for next character
	
	#add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	#lbu	$t6, 0($t4)		# Load character into $t6
	#addi 	$t2, $t2, 1		# Increment counter       
exitLoop:
	# Poll input
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, exitLoop 		# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	
	# $t8, $s0, $t9 are refreshed for each CommandLLoop
	# Loop char for exit command
	add   $t8, $s0, $t7
	lbu   $t9, 0($t8)
	
	beq $t6, 0x0a, exitCommand
	
	bne $t6, $t9, echoRefresh
	
	addi $s0, $s0, 1  # move to next char ( t --> e --> s ---> t)
		
	j exitLoop
echoRefresh:
	#Refresh registers and loop again
	li    $s0, 0
	li    $t8, 0
	li    $t9, 0
	li    $t2, 0
	li    $t6, 0
echoLoop:	
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, echoLoop 		# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	#Loop each byte one by one
	add   $t8, $s0, $s1
	lbu   $t9, 0($t8)
	
	#if all char are equal and space at the end (0x02) go to Command
	beq $t6, 0x020, echoCommand
	#if the char are not equal go to next command
	bne $t6, $t9, helpRefresh
	
	addi $s0, $s0, 1  # move to next char ( t --> e --> s ---> t)
	
	j echoLoop
	
helpRefresh:
	#Refresh
	li    $s0, 0
	li    $t8, 0
	li    $t9, 0
	li    $t2, 0
	li    $t6, 0
helpLoop:	
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, helpLoop 	# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	#Compare
	add   $t8, $s0, $s2
	lbu   $t9, 0($t8)

	#if all char are equal and null at the end(0x0a) go to Command
	beq $t6, 0x0a, helpCommandRefresh
 	
 	bne $t6, $t9, setDateRefresh
 	
 	addi $s0, $s0, 1 # move to next char ( t --> e --> s ---> t)
	
	j helpLoop # Loop Command again till equal or moved to next in the table
setDateRefresh:
	li    $s0, 0
	li    $t8, 0
	li    $t9, 0
	li    $t2, 0
	li    $t6, 0

setDateLoop:
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, setDateLoop 		# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	#Compare
	add   $t8, $s0, $s3
	lbu   $t9, 0($t8)

	#if all char are equal and null at the end(0x0a) go to Command
	beq $t6, 0x0a, setDateCommand
 	
 	bne $t6, $t9, notePadRefresh
 	
 	addi $s0, $s0, 1 # move to next char ( t --> e --> s ---> t)
	
	j setDateLoop # Loop Command again till equal or moved to next in the table
	
#dateLoop:

notePadRefresh:
li    $s0, 0
li    $t8, 0
li    $t9, 0
li    $t2, 0
li    $t6, 0

notePadLoop:
	
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, notePadLoop 	# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	#Compare
	add   $t8, $s0, $s6
	lbu   $t9, 0($t8)

	#if all char are equal and null at the end(0x0a) go to Command
	beq $t6, 0x0a, notePadCommandRefresh
 	
 	bne $t6, $t9, verisonRefresh
 	
 	addi $s0, $s0, 1 # move to next char ( t --> e --> s ---> t)
	
	j notePadLoop # Loop Command again till equal or moved to next in the table



verisonRefresh:
li    $s0, 0
li    $t8, 0
li    $t9, 0
li    $t2, 0
li    $t6, 0

verisonLoop:

	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, verisonLoop 	# Poll till ready for next character
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	addi 	$t2, $t2, 1		# Increment counter
	
	#Compare
	add   $t8, $s0, $s5
	lbu   $t9, 0($t8)

	#if all char are equal and null at the end(0x0a) go to Command
	beq $t6, 0x0a, verisonCommandRefresh
 	
 	bne $t6, $t9, errorCode
 	
 	addi $s0, $s0, 1 # move to next char ( t --> e --> s ---> t)
	
	j verisonLoop # Loop Command again till equal or moved to next in the 

# CommandTable Here  
#	|
#	|
#	V

echoCommand:
	#poll the word that is being echoed ( echo ---> "test")
			
	lw	$t3, 0($t1)		# Read control word
	andi	$t3, $t3, 0x0001  	# Extract ready bit 
	beq	$t3, $0, echoCommand	# Poll till ready for next character
	
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	sw	$t6, 0($t5)		# Store character into output data word at the offset
	addi 	$t2, $t2, 1		# Increment counter
	bne 	$t6, 0x0a, echoCommand	#if newline end loop (if char == null)
	
	j main

helpCommandRefresh:
	#poll help info
	li    $s0, 0
	li    $t8, 0
	li    $t9, 0	
	li    $t6, 0
	li    $t2, 0
	#li    $t5, 0
	#la    $t5, dispOutData	# Load address of output data word into $t5	
helpCommand:	
	#lw	$t3, 0($t1)		# Read control word
	#andi	$t3, $t3, 0x0001  	# Extract ready bit 
	#beq	$t3, $0, helpCommand	# Poll till ready for next character
	
	#lb      $t8, $s7
	#add 	$t5, $a0, $t2		# Get stored address of character, offset from base buffer address
	#sb     $s7, 0($t5)
	add 	$t8, $s0, $s7	
	lbu	$t6, 0($t8)		# Load character into $t6
	sw	$t6, 0($t5)		# Store character into output data word at the offset
	addi    $s0, $s0, 1
	#add     $t8, $a0, $t2
	#lbu     $t6, 0($s7)
	#sw      $t6, 0($t5)	
	#addi 	$t2, $t2, 1		# Increment counter
	
	bne 	$t6, 0x020, helpCommand	#if newline end loop (if char == null)
		
	j main

exitCommand:
	# Just exit.....
	li $v0, 10				# Load code for exit syscall into $v0
	syscall					# Syscall

setDateCommand:
	li $v0, 10				# Load code for exit syscall into $v0
	syscall					# Syscall
notePadCommandRefresh:	
	li    $t2, 0
	li    $t6, 0
	li    $t1, 0
	li    $t4, 0
	li    $t5, 0
	li    $t9, 0
	la    $t1, kbInCtl
        la    $t5, dispOutData	# Load address of output data word into $t5
        la    $t9, dispOutCtl	
notePadCommand:	
		
	lw	$t3, 0($t1)	        # Read control word
	andi	$t3, $t3, 0x0001	# Extract ready bit
	beq	$t3, $0, notePadCommand	# Keep polling till ready
	
	lb	$t4, kbInData		# Read character into temporary register from input data word
	add	$t5, $a0, $t2		# Get store address of character, offset from base buffer address
	sb 	$t4, 0($t5)		# Store the byte into the buffer at the offset
		
	lw	$t3, 0($t9)	        # Read control word
	andi	$t3, $t3, 0x0001	# Extract ready bit
	beq	$t3, $0, loop		# Keep polling till ready
		
	add 	$t4, $a0, $t2		# Get stored address of character, offset from base buffer address
	lbu	$t6, 0($t4)		# Load character into $t6
	sw	$t6, 0($t5)		# Store character into output data word at the offset
		
	addi	$t2, $t2, 1		  # Increment counter	
	bne 	$t6, 0x0a, notePadCommand # if newline end loop (if char == null)	
	
	li $v0, 10				# Load code for exit syscall into $v0
	syscall					# Syscall


verisonCommandRefresh:
	li    $s0, 0
	li    $t8, 0	
	li    $t6, 0
	li    $t2, 0

verisonCommand:	
	
	add 	$t8, $s0, $t0	
	lbu	$t6, 0($t8)		# Load character into $t6
	sw	$t6, 0($t5)		# Store character into output data word at the offset
	addi    $s0, $s0, 1		
	bne 	$t6, 0x020, verisonCommand	#if newline end loop (if char == null)

	j main

errorCodeRefresh:
	li    $s0, 0
	li    $t8, 0	
	li    $t6, 0
	li    $t2, 0
errorCode:
	
	add 	$t8, $s0, $a2	
	lbu	$t6, 0($t8)		# Load character into $t6
	sw	$t6, 0($t5)		# Store character into output data word at the offset
	addi    $s0, $s0, 1
	#add     $t8, $a0, $t2
	#lbu     $t6, 0($s7)
	#sw      $t6, 0($t5)	
	#addi 	$t2, $t2, 1		# Increment counter
	
	bne 	$t6, 0x020, errorCode	#if newline end loop (if char == null)

	j main
