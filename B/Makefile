CC = cc
LDLIBS = -lpcap

SRCS = main.c input.c sniffing.c
OBJS = main.o input.o sniffing.o

TARGET = cshark

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) -o $@ $(OBJS) $(LDLIBS)

.SUFFIXES: .c .o

.c.o:
	$(CC) -c -o $@ $<

clean:
	rm -f $(TARGET) $(OBJS)