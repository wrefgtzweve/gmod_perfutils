local state
local red = Color( 255, 0, 0 )
local fileColor = Color( 58, 150, 221 )
local darkGray = Color( 100, 100, 100 )
local softWhite = Color( 205, 205, 205 )
local lineNumGreen = Color( 19, 161, 14 )
local foundRed = Color( 231, 72, 86 )
local pink = Color( 235, 52, 137 )

local next = next
local MsgC = MsgC
local ipairs = ipairs
local unpack = unpack
local SysTime = SysTime
local file_Find = file.Find
local string_gsub = string.gsub
local string_find = string.find
local table_insert = table.insert
local string_Split = string.Split
local string_Explode = string.Explode
local coroutine_yield = coroutine.yield
local coroutine_resume = coroutine.resume
local string_GetExtensionFromFilename = string.GetExtensionFromFilename

if CLIENT then state = "lcl" end
if SERVER then state = "lsv" end

local function findFiles( path, foundFiles )
    if not path then path = "" end
    if not foundFiles then foundFiles = {} end

    local fils, dirs = file_Find( path .. "*", state )

    if fils and next( fils ) ~= 0 then
        for _, fil in ipairs( fils ) do
            if string_GetExtensionFromFilename( fil ) == "lua" then
                table_insert( foundFiles, path .. fil )
            end
        end
    end

    if dirs and next( dirs ) ~= 0 then
        for _, dir in ipairs( dirs ) do
            local searchPath = path .. dir .. "/"
            coroutine_yield()
            findFiles( searchPath, foundFiles )
        end
    end

    return foundFiles
end

local function formatLine( i, line, stringToFind )
    coroutine_yield()
    line = string_gsub( line, "    ", "" )
    line = string_gsub( line, "\t", "" )

    local varargTable = { lineNumGreen, i, darkGray, ": ", softWhite }

    local split = string_Split( line, stringToFind )
    for splitnum, part in ipairs( split ) do
        table_insert( varargTable, part )
        if splitnum == #split then break end
        table_insert( varargTable, foundRed )
        table_insert( varargTable, stringToFind )
        table_insert( varargTable, softWhite )
    end

    table_insert( varargTable, "\n" )

    return unpack( varargTable )
end

local function scanFile( path, content, stringToFind )
    if not string_find( content, stringToFind ) then return end
    coroutine_yield()

    MsgC( "\n", fileColor, path, "\n" )
    local lines = string_Explode( "\n", content )
    coroutine_yield()
    for i, line in ipairs( lines ) do
        coroutine_yield()
        if string_find( line, stringToFind ) then
            MsgC( formatLine( i, line, stringToFind ) )
        end
    end
end

local function searchString( stringToFind )
    local allFiles = findFiles( "" ) -- Finds all files.

    for _, path in ipairs( allFiles ) do
        local content = file.Read( path, state )
        if content then
            scanFile( path, content, stringToFind )
        else
            MsgC( red, "Could not read ", path, "\n" )
        end
    end
end

local function startSearch( str )
    local co = coroutine.create( function()
        searchString( str )
        coroutine_yield( "done" )
    end )

    hook.Add( "Think", "grepCoroutineHook", function()
        local max = SysTime() + 0.0005
        while SysTime() < max do
            local ran, done = coroutine_resume( co )
            if not ran or done == "done" then
                hook.Remove( "Think", "grepCoroutineHook" )
                MsgC( pink, "Done!\n" )
            end
        end
    end )
end

concommand.Add( "grep", function( ply, _, _, str )
    if IsValid( ply ) and not ply:IsSuperAdmin() then
        return MsgC( pink, "No permission.\n" )
    end
    if not str or str == "" or #str < 3 then
        return MsgC( pink, "Please enter a string, strings have to be a minimum of 3 characters long!\n" )
    end

    startSearch( str )
    MsgC( pink, "Started grep search...\n" )
end )
