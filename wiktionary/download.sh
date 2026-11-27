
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
pv data.jsonl.gz | gzip -d > data.jsonl
fi


if [ -f "page.html" ]; then
echo " found page.html "
else
CURLOPTS=" --retry 12 --retry-all-errors "
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)"               -o page01.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/10001-20000"   -o page02.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/20001-30000"   -o page03.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/30001-40000"   -o page04.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/40001-50000"   -o page05.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/50001-60000"   -o page06.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/60001-70000"   -o page07.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/70001-80000"   -o page08.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/80001-90000"   -o page09.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/90001-100000"  -o page10.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/100001-110000" -o page11.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/110001-120000" -o page12.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/120001-130000" -o page13.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/130001-140000" -o page14.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/140001-150000" -o page15.html $CURLOPTS
curl -L "https://en.wiktionary.org/wiki/Wiktionary:Frequency_lists/English/Wikipedia_(2016)/150001-157000" -o page16.html $CURLOPTS

cat page01.html page02.html page03.html page04.html page05.html page06.html page07.html page08.html page09.html page10.html \
    page11.html page12.html page13.html page14.html page15.html page16.html > page.html

rm page01.html page02.html page03.html page04.html page05.html page06.html page07.html page08.html page09.html page10.html \
   page11.html page12.html page13.html page14.html page15.html page16.html

fi
