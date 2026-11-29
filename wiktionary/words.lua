#!/usr/bin/env gamecake 

local wstr=require("wetgenes.string")
local djon=require("djon")

local clean_word=function(word)
	if word == word:lower() then
		if #word>1 and word==word:match("[a-zA-Z]+") then
			return word
		end
	end
end

words={}
do
	local fp=io.open("page.html","r")
	for line in fp:lines() do
--		for word in line:gmatch("%>(.+)%<%/a%>") do
		for word in line:gmatch("[a-zA-Z]+") do
			word=clean_word(word)
			if word then
				words[word]=true
			end
		end
	end
end

do
	local list={}
	for word in pairs( words ) do
		list[#list+1]=word
	end
	table.sort(list)

	do
		local fp=io.open("pagewords.tsv","w")

		for _,word in ipairs(list) do
			fp:write( word.."\n" )
		end

		fp:close()
	end
end

do
	local list={}
	
	local fp=io.open("allwords.tsv","r")
	for line in fp:lines() do
		local word
		for w in line:gmatch("[a-zA-Z]+") do
			if not word then word=w end
		end
		if word then
			if words[word] then
				list[#list+1]=line
			end
		end
	end
	fp:close()
	table.sort(list)

	local fp=io.open("words.tsv","w")
	for _,line in ipairs(list) do
		fp:write( line.."\n" )
	end
	fp:close()
end


