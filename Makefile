FONTE := $(wildcard tarefa3-Grupo*.asm)

tarefa3: tarefa3.o
	ld -o $@ $<

tarefa3.o: $(FONTE)
	nasm -f elf64 -o $@ $<

.PHONY: clean
clean:
	rm -f tarefa3.o tarefa3
