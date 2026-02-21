build:
	make copy_assets
	odin.exe build . -debug -subsystem:windows -out:bin/app.exe

build_release:
	make copy_assets
	odin.exe build . -o:speed -subsystem:windows -out:bin/app.exe

copy_assets:
	sudo rm -dfr ./bin/assets
	sudo cp -r ./assets ./bin

start:
	odin.exe run . -debug -out:bin/app.exe

watch:
	fd -e .odin | entr -c odin.exe run . -out:bin/app.exe && clear
	# fd -e .odin | entr -c clear && make start && clear
