CC = gcc

CFLAGS = -std=c99 \
  -D_POSIX_C_SOURCE=200809L \
  -D_XOPEN_SOURCE=700 \
  -Wall -Wextra -Werror \
  -Wno-unused-parameter \
  -fno-asm \
  -Iinclude


SRC = src/main.c src/prompt.c src/utilities.c src/tokenizer.c src/parser2.c src/execution.c src/hop.c src/reveal.c src/activities.c src/logs.c
OBJ = main.o prompt.o utilities.o tokenizer.o parser2.o execution.o hop.o reveal.o activities.o logs.o
TARGET = shell.out



all: $(TARGET)

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $(TARGET) $(OBJ)

main.o: src/main.c include/utilities.h include/libraries.h include/usrprompt.h include/tokenizer.h include/parser2.h include/execution.h include/hop.h include/reveal.h include/activities.h include/logs.h
	$(CC) $(CFLAGS) -c src/main.c

utilities.o :  src/utilities.c include/utilities.h 
	$(CC) $(CFLAGS) -c src/utilities.c

prompt.o: src/prompt.c include/usrprompt.h
	$(CC) $(CFLAGS) -c src/prompt.c

tokenizer.o: src/tokenizer.c include/tokenizer.h
	$(CC) $(CFLAGS) -c src/tokenizer.c

parser2.o: src/parser2.c include/parser2.h
	$(CC) $(CFLAGS) -c src/parser2.c

execution.o : src/execution.c include/execution.h
	$(CC) $(CFLAGS) -c src/execution.c

hop.o : src/hop.c include/hop.h
	$(CC) $(CFLAGS) -c src/hop.c

reveal.o : src/reveal.c include/reveal.h
		$(CC) $(CFLAGS) -c src/reveal.c

activities.o: src/activities.c include/activities.h
		$(CC) $(CFLAGS) -c src/activities.c

logs.o: src/logs.c include/logs.h
		$(CC) $(CFLAGS) -c src/logs.c

clean:
	rm -f $(OBJ) $(TARGET)

.PHONY: all clean