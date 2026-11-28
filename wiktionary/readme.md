
download data.jsonl and pages.html ( popular words ) from wiktionary

	./download.sh


basic process data.jsonl into allwords.tsv and synonyms.tsv / antonyms.tsv

	./process.lua


create words.tsv

	./words.lua


create nyms.tsv from pages.html and allwords.tsv

	./nyms.lua

