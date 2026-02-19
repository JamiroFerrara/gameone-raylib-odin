build:
	odin.exe build . -out:bin/app.exe   # produces ./my_binary

start:
	odin.exe run . -out:bin/app.exe

watch:
	fd -e .odin | entr -c odin.exe run . -out:bin/app.exe && clear
	# fd -e .odin | entr -c clear && make start && clear
