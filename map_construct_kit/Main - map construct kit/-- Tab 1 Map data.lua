-- tab 1: map data

function map_setup(_ground)


    --[[
        function populate_map takes a shape set (a list of the constructor shapes with positions) and unpacks them,
        returning a 2d array listing the tile packets at each location.

        it then passes this to tile_pass, which goes through and sets the specific tiles within the
        packets by context of their surroundings.

        this is then used to set the map for the correct _ground.
        ]]--
        
    local object_count = 0
    local pseudo_tracker = 0
    mask_table[_ground] = {}
    local map_array = populate_map(grounds_list[_ground])  
    --map_set_test(map_array)
    tile_pass(map_array, _ground)        -- tile_pass checks for specific contextual tile to set, or masks to apply, and sets map
    
end

--function map_set_test(map_array)

--    for x = 1,#map_array do
--        for y = 1,#map_array[1] do
--            if map_array[x][y] != 0 then
--                mset(x,y,tile_packets[map_array[x][y]][1])
--            end
--        end
--    end

--end



function populate_map(shape_set_list)

    local map_array = {}
    
    for x = 1, 128 do       -- expand map array to 128 x 128 -remember that background drawn from 129 to 256 on x axis
        add(map_array, {})
        for y = 1,128 do add(map_array[x], 0) end
    end

    for shape in all(shape_set_list) do
        local r = shape[6]
        local shape_function = shape_funcs[shape[1]]
        map_array = shape_function(shape, map_array, r)       -- performs the function keyed to shape_code in shape_funcs, passing in shape (table with data)
    end

    return map_array

end

function dot(shape, map_array, r)

    local tile_packet = shape[3]
    local xpos = shape[4]
    local ypos = shape[5]
    local dir = shape[2]

    map_array[xpos][ypos] = tile_packet

    if dir == 'l' or dir == 'r' then
        for reps = 1,r do
            map_array[xpos+(reps-1)][ypos] = tile_packet
        end
    else
        for reps = 1,r do
            map_array[xpos][ypos+(reps-1)] = tile_packet
        end
    end

    return map_array
    

end

function line(shape, map_array, r)

    local xpos = shape[4]
    local ypos = shape[5]
    local dir = shape[2]
    local xdir = 0
    local ydir = 0
    local r_offx = 1
    local r_offy = 1

    if shape[2] == 'l' then
        xdir = -1
        r_offy = r
    elseif shape[2] == 'r' then
        xdir = 1
        r_offy = r
    elseif shape[2] == 'u' then
        ydir = -1
        r_offx = r
    elseif shape[2] == 'd' then
        ydir = 1
        r_offx = r
    end

    for repsx = 1,r_offx do
        for repsy = 1,r_offy do
            xpos = shape[4]+(repsx-1)
            ypos = shape[5]+(repsy-1)
            repeat
                map_array[xpos][ypos] = shape[3]
                xpos += xdir
                ypos += ydir
            until xpos == #map_array or ypos == #map_array[1] or xpos == 0 or ypos == 0 or map_array[xpos][ypos] != 0
        end
    end

    return map_array

end
--[[
function fill(shape, map_array, r)

    local fill_table = {{shape[4],shape[5]}}
    local direct_table = {1,1,1,1}  -- essentially a bitfield, one direction zeroed out, depending on dir of fill.
                                    -- dirs correspond to bitfield flag for direction button.
    
    if shape[2] == 'l' then
        direct_table[3] = 0
    elseif shape[2] == 'r' then
        direct_table[4] = 0
    elseif shape[2] == 'u' then
        direct_table[1] = 0
    elseif shape[2] == 'd' then
        direct_table[2] = 0
    end

]]--
--    repeat
--        local xcheck = fill_table[1][1]
--        local ycheck = fill_table[1][2]
--        map_array[xcheck][ycheck] = shape[3]
--        if (xcheck-direct_table[4] >= 0 and map_array[xcheck-direct_table[4]][ycheck] == 0) add(fill_table, {xcheck-direct_table[4],ycheck})
--        if (xcheck+direct_table[3] <= #map_array and map_array[xcheck+direct_table[3]][ycheck] == 0) add(fill_table, {xcheck+direct_table[3],ycheck})
--        if (ycheck-direct_table[2] >= 0 and map_array[xcheck][ycheck-direct_table[2]] == 0) add(fill_table, {xcheck,ycheck-direct_table[2]})
--        if (ycheck+direct_table[1] <= #map_array[1] and map_array[xcheck][ycheck+direct_table[1]] == 0) add(fill_table, {xcheck,ycheck+direct_table[1]})
--        deli(fill_table, 1)
--    until #fill_table == 0

--    return map_array

--end