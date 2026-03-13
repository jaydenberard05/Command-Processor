#Final Project Jayden Berard

#SimpleCL Command Processor

.globl main 

.data

echo: .asciiz  "echo"

help: .asciiz  "help"
						
exit: .asciiz  "exit"

verison: .asciiz "verison"

setdate: .asciiz "setdate"

date: .asciiz "date"

notePad: .asciiz "notepad"

touch: .asciiz "touch"

error: .asciiz "Command-not-Found "

verisonInfo: .asciiz "CommandLine-Verison-1.0.0 "

helpInfo: .asciiz "echo:echoes-a-text|exit:-exit-the-commandline|help:shows-commands|version:shows-command-processor-verison|touch:simple-file-command(need-output.txt)|setdate:set-todays-date|date:shows-todays-date "

buffer:	.space	1024	# Space for MMIO



.text
startupMusic:
	
	li $v0, 33         # Synchronous MIDI call
	li $a0, 50       # A higher pitch
	li $a1, 5000       # A longer duration (in milliseconds)
	li $a2, 10       # The desired instrument
	li $a3, 550         # A higher volume
	syscall

	li $a0, 0       
	li $a1, 0      
	li $a2, 0      
	li $a3, 0         
main: 
		
	la	$a0, buffer	# Load the address of the memory buffer into $a0
	li	$a1, 1024	# Load the maximum amount of character to get into $a1
	
	# Load Commands
	la	$s1, echo	# Load the echo command
	la	$s2, help	# Load the help command
	#la	$s3, setdate    # Load the setdate command
	#la	$s4, date 	# Load the date command
	la	$s5, verison	# Load the verison command
	#la	$s6, notePad	# Load the notepad command
	la 	$s6, touch      # Load the touch command
	la	$s7, helpInfo   # Load the helpInfo
	la      $t0, verisonInfo # Load the verisonInfo
	la	$a2, error	# Error
	la	$t7, exit	# Load the exit command
	jal 	readCommand

	la	$a0, buffer	# Load the address of the memory buffer into $a0
	li	$a1, 1024	# Load the number of character to put into $a1
	jal	commandTable	


