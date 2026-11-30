#!/usr/bin/env gamecake 

local wstr=require("wetgenes.string")
local djon=require("djon")

local words={}


local classes={
	["noun"]   = "n",
	["verb"]   = "v",
	["adj"]    = "j",
	["adv"]    = "a",
	["intj"]   = "o",
	["pron"]   = "i",
	["intj"]   = "o",
	["prep"]   = "c",
	["conj"]   = "p",
	["det"]    = "d", -- determiner
	["article"]= "t", -- article
	["particle"]= "t", -- particle
}

--[[
noun
verb
adj
adv
num
intj
name
character
symbol
prep
prefix
particle
article
pron
phrase
det
conj
suffix
prep_phrase
proverb
contraction
punct
infix
postp
interfix
circumfix
]]

local synonyms={}
local antonyms={}

local clean_word=function(word)
	word=word:lower()
	if #word>1 and word==word:match("[a-zA-Z]+") then
		return word
	end
end

local add_antonyms=function(base,ll)

	local list={}
	for i,word in ipairs(ll) do
		word=clean_word(word)
		if word then
			list[#list+1]=word
		end
	end
	if list[1] then
		antonyms[base]=list
	end
end

local add_synonyms=function(base,ll)

	local list={}
	for i,word in ipairs(ll) do
		word=clean_word(word)
		if word then
			list[#list+1]=word
		end
	end
	if list[1] then
		synonyms[base]=list
	end
end

local oldadd_synonyms=function(base,ll)

	local map={} -- build sane map
	for i,word in ipairs(ll) do
		word=clean_word(word)
		if word then
			map[word]=true
		end
	end

	local oldmap
	for word in pairs(map) do
		if synonyms[word] then
			if oldmap then
				if oldmap~=synonyms[word] then -- merge multiple maps
					for sword in pairs( synonyms[word] ) do
						oldmap[sword]=true
					end
				end
			else -- remmeber oldmap
				oldmap=synonyms[word]
			end
		end
	end
	if oldmap then -- add to oldmap
		for word in pairs(map) do oldmap[word]=true end
		map=oldmap
	end
	local count=0
	for word in pairs(map) do
		count=count+1
		if count>1 then break end
	end
	if count>1 then -- must be more than one
		for word in pairs(map) do
			synonyms[word]=map
		end
	end
end

local rawfreqs={}

local ptag={}

local prog=0
local wc=0
local gig=1024*1024*1024/10
local last=1
local fp=io.open("data.jsonl","r")
for data in fp:lines() do
	prog=prog+#data
	if prog>last*gig then
		print(wc.." words" , (last/10).." of 26 gig")
		last=last+1
--		if last>10 then break end
	end
	
	for word in data:gmatch("[a-zA-Z]+") do
		word=word:lower()
		if #word>1 then
			if not rawfreqs[word] then
				rawfreqs[word]=1
			else
				rawfreqs[word]=rawfreqs[word]+1
			end
		end
	end
	
	local line=djon.load(data)
	if line.lang_code == "en" then
	
		local word=line.word:lower()

--[[
		local oktag=true
		for _,sense in pairs(line.senses or {}) do
			oktag=true
			for _,tag in pairs(sense.tags or {}) do
				if not ptag[tag] then
					ptag[tag]=true
--					print(tag) 
				end
				if tag=="historical"
				or tag=="initialism"
				or tag=="abbreviation"
				or tag=="acronym"
				or tag=="symbol"
				or tag=="obsolete"
				or tag=="archaic" then
					oktag=false
				end
			end
			if oktag then break end -- one good sense is all we need
		end
]]

		if #word>1 and word==word:match("[a-zA-Z]+") then
			if line.pos then
				local code=classes[ line.pos ]
				if code then
					if not words[ word ] then
						words[ word ]=""
						wc=wc+1
					end
					if not words[ word ]:find( code ,1,true) then
						words[ word ]=words[ word ]..code
					end

					for _,sense in pairs(line.senses or {}) do
						local list={word}
						for _,syn in pairs( sense.synonyms or {} ) do
							list[#list+1]=clean_word(syn.word)
						end
						if list[2] then
							synonyms[#synonyms+1]=list
						end
					end

					for _,sense in pairs(line.senses or {}) do
						local list={word}
						for _,ant in pairs( sense.antonyms or {} ) do
							list[#list+1]=clean_word(ant.word)
						end
						if list[2] then
							antonyms[#antonyms+1]=list
						end
					end

				end
			end
		end
	end
end
fp:close()


local tab={}
for word,flags in pairs(words) do
	local freq=rawfreqs[word] or 1
	local weight=math.ceil(math.pow(freq,1/2))
	if weight>9 then weight=9 end
	if weight>0 then -- min weight
		local classes={}
		for i=1,#flags do
			classes[#classes+1]=flags:sub(i,i)
		end
		table.sort(classes)
		classes=table.concat(classes,"")
		tab[#tab+1]={word,weight,classes}
	else
		words[word]=nil -- forget
	end
end
table.sort(tab,function(a,b)
	if a[2] == b[2] then
		return a[1]<b[1]
	end
	return a[2]>b[2]
end)

local symsort=function(a,b)
	for i=1,#a+#b do
		if not a[i] and not a[i] then return false end
		if not a[i] then return true end
		if not b[i] then return false end
		if a[i]<b[i] then return true end
		if a[i]>b[i] then return false end
	end
	return false
end
table.sort(synonyms,symsort)
table.sort(antonyms,symsort)

do
	local fp=io.open("synonyms.tsv","w")
	for _,list in pairs( synonyms ) do
		fp:write( table.concat(list,"\t").."\n")
	end
	fp:close()
end

do
	local fp=io.open("antonyms.tsv","w")
	for _,list in pairs( antonyms ) do
		fp:write( table.concat(list,"\t").."\n")
	end
	fp:close()
end

do
	local fp=io.open("allwords.tsv","w")
	--fp:write("eng".."\t".."weight".."\t".."class".."\n")
	for i,v in ipairs(tab) do -- v[2] can be reconstructed
		fp:write(v[1])
		if v[3] ~= "" then
			fp:write("\t"..v[3])
		end
		fp:write("\n")
	end
	fp:close()
end
