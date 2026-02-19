build:
	odin.exe build . -out:bin/binary.exe   # produces ./my_binary

start:
	odin.exe run . -out:bin/binary.exe

watch:
	fd -e .odin | entr -c odin.exe run . -out:bin/binary.exe && clear
	# fd -e .odin | entr -c clear && make start && clear
