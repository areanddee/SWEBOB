
#
# cnorm Makefile
# BOB Binary Output Norm Comparison 
#

CC = gcc

##############################################################################	

#
# Targets
#
all: cnorm

cnorm: cnorm.o 
	$(CC) -o cnorm cnorm.o -lm

# 
# Housekeeping Targets
#
clean: 
	rm cnorm *.o

##############################################################################	

#
# Suffixes
#
.SUFFIXES: 
.SUFFIXES: .c .o

#
# Implicit Targets
#
.c.o:
	$(CC) $(CFLAGS) -c $< -o $@

#
# Dependencies
#
cnorm.o: cnorm.c cnorm.h

