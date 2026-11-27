#!/usr/bin/env gamecake 

local wstr=require("wetgenes.string")
local djon=require("djon")

syns={}
do
	local fp=io.open("synonyms.tsv","r")
	for line in fp:lines() do
		local words={}
		local base
		for word in line:gmatch("[a-zA-Z]+") do
			if not base then
				base=word
			else
				words[word]=true
			end
		end
		if base then
			syns[base]=words
		end
	end
	fp:close()
end

local syn2=syns

--[=[
for base,words in pairs( syns ) do

	local mutuals={[base]=true}
	for w in pairs( words ) do
		if syns[w] then
--			if syns[w][base] then
				mutuals[w]=true
--			end
		end
	end
	local nm={}
	for w in pairs(mutuals) do -- merge
		nm[w]=true
		for n in pairs( syn2[w] or {} ) do
			nm[n]=true
		end
	end
	for w in pairs(nm) do -- remember
		syn2[w]=nm
	end

--	if mutuals then -- new group
--		syn2[base]=mutuals
--	end
--[[
	local merge=function(a,b)
		for w in pairs( b ) do
			a[w]=true
		end
	end
	local ws={}
	for w in pairs( words ) do -- single level merge
		local n={[base]=true}
		merge(n,words)
		local ww=syns[w]
		if ww then
--			merge(n,ww)
		end
		syn2[base]=n
	end
]]

end
]=]

local lines={}
local maps={}
for base,words in pairs( syn2 ) do

	local ll={}
	for w in pairs( words ) do
		ll[#ll+1]=w
	end
	if #ll>1 then
		table.sort(ll)
		local s=table.concat(ll,"\t").."\n"
		maps[s]=true
	end
end
for map in pairs( maps ) do
	lines[#lines+1]=map
end
table.sort(lines)

do
	local fp=io.open("synonymsfix.tsv","w")

	for _,line in ipairs(lines) do
		fp:write( line )
	end

	fp:close()
end

