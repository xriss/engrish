
echo " downloading wiktionary from kaikki.org "

if [ -f "data.jsonl.gz" ]; then
echo " found data.jsonl.gz "
else
echo " downloading data.jsonl.gz "
curl -L "https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz" -o data.jsonl.gz
fi


if [ -f "data.jsonl" ]; then
echo " data.jsonl "
else
echo " extracting data.jsonl "
pv data.jsonl.gz | gzip > data.jsonl
fi


