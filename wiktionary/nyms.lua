#!/usr/bin/env gamecake 

local wstr=require("wetgenes.string")
local djon=require("djon")

MAX_GLUMP=16

local wordmap_to_text=function(map)
	local list={}
	for w in pairs(map) do
		list[#list+1]=w
	end
	table.sort(list)
	return table.concat(list,"\t"),#list
end

local text_to_wordmap=function(text)
	local map={}
	for word in text:gmatch("[%!a-zA-Z]+") do
		map[word]=true
	end
	return map
end

local count_wordmap=function(map)
	local c=0
	for w in pairs(map) do
		c=c+1
	end
	return c
end

local compare_wordmaps=function(a,b)
	local ca,cb=0,0
	local ta,tb=0,0
	for w in pairs(a) do
		ta=ta+1
		if b[w] then ca=ca+1 end
	end
	for w in pairs(b) do
		tb=tb+1
		if a[w] then cb=cb+1 end
	end
	if ta>0 then ca=ca/ta end
	if tb>0 then cb=cb/tb end
	return ca,cb
end

local compare_invwordmaps=function(a,b)
	local ca,cb=0,0
	local ta,tb=0,0
	for ww in pairs(a) do
		local w=ww
		if w:sub(1,1)=="!" then w=w:sub(2) else w="!"..w end -- invert
		ta=ta+1
		if b[w] then ca=ca+1 end
	end
	for w in pairs(b) do
		tb=tb+1
		if a[w] then cb=cb+1 end
	end
	if ta>0 then ca=ca/ta end
	if tb>0 then cb=cb/tb end
	return ca,cb
end

valid_words={}
do
	local fp=io.open("words.tsv","r")
	for line in fp:lines() do
		word=line:match("[a-zA-Z]+")
		valid_words[word]=true
	end
	fp:close()
end


syns={}
do
	local fp=io.open("synonyms.tsv","r")
	for line in fp:lines() do
		local words=text_to_wordmap(line)
		for w in pairs(words) do
			if not valid_words[w] then -- remove bad words
				words[w]=nil
			end
		end
		local text,count=wordmap_to_text(words)
		if count>=2 then
			syns[text]=words
		end
	end
	fp:close()
end
do
	local fp=io.open("antonyms.tsv","r")
	for line in fp:lines() do
		local words=text_to_wordmap("!"..line) -- add not prefix to first word
		for w in pairs(words) do
			local ww=w
			if ww:sub(1,1)=="!" then ww=ww:sub(2) end -- trim not prefix
			if not valid_words[ww] then -- remove bad words
				words[w]=nil
			end
		end
		local text,count=wordmap_to_text(words)
		if count>=2 then
			syns[text]=words
		end
	end
	fp:close()
end

local mergemaps=function(frms)
	local toos={}
	local merged=false
	for _,words in ipairs( frms ) do

		local newmap=true

		local count=count_wordmap(words)
		if count<=MAX_GLUMP then 
			for _,words2 in ipairs( toos ) do
				if count_wordmap(words2)<=MAX_GLUMP then 
					local ca,cb=compare_wordmaps(words,words2)
					if ca>=0.5 or cb>=0.5 then
						for w in pairs(words) do -- merge
							words2[w]=true
						end
						newmap=false
						merged=true
						break
					end
					local ca,cb=compare_invwordmaps(words,words2)
					if ca>=0.5 or cb>=0.5 then
						for ww in pairs(words) do -- merge
							local w=ww
							if w:sub(1,1)=="!" then w=w:sub(2) else w="!"..w end -- invert
							words2[w]=true
						end
						newmap=false
						merged=true
						break
					end
				end
			end
		end
		
		if newmap then -- new glob, drop large lists
			local t={}
			for w in pairs(words) do -- merge
				t[w]=true
			end
			toos[#toos+1]=t
		end

	end

	return toos,merged
end

do -- force order so output is stable
	local ts={}
	for n,v in pairs(syns) do
		ts[#ts+1]=wordmap_to_text(v)
	end
	syns=ts
	table.sort(syns)
	for i,v in ipairs(syns) do
		syns[i]=text_to_wordmap(v)
	end
end

local i=0
repeat
	i=i+1
	print("merge",i)
	local n,b=mergemaps(syns)
	syns=n -- merged
until not b


-- this would save some space but loose info so lets not
--[[
do
	local extra_words={} -- add extrawords so we only need one file
	for n,v in pairs(valid_words) do
		extra_words[n]=true
	end
	for n,words in pairs(syns) do -- remove words we have
		for v in pairs(words) do
			local w=v
			if w:sub(1,1)=="!" then w=w:sub(2) end -- trim not prefix
			extra_words[w]=nil -- remove from map of words to add
		end
	end
	local count=1
	for n,v in pairs(extra_words) do
		count=count+1
		syns[#syns+1]={[n]=true} -- no syns just a single word
	end
	print("added",count,"single words")
end
]]

do
	local lines={}
	local maps={}
	for _,words in ipairs( syns ) do
		local ll={}
		for w in pairs( words ) do
			ll[#ll+1]=w
		end
		if #ll>0 then
			table.sort(ll)
			local s=table.concat(ll,"\t")
			maps[s]=true
		end
	end
	for map in pairs( maps ) do
		lines[#lines+1]=map
	end
	table.sort(lines)

	local fp=io.open("nyms.tsv","w")

	for _,line in ipairs(lines) do
		fp:write( line.."\n" )
	end

	fp:close()
end

