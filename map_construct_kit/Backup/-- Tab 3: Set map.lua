-- tab 3: set map



function set_map(map_array, _ground)

    local offset = 0

    if (_ground == 'back') offset = 128

    
    if _ground != 'fore' then       -- foreground contains map objs only, does not use mset;
                                    -- this stops it setting everything to 0.

        for x = 0,128 do        -- resets map at _ground to zero
            for y = 0,128 do
                mset(x+offset, y, 0)
            end
        end

        for x = 1,#map_array do
            for y = 1,#map_array[1] do
                if type(map_array[x][y][1]) == 'string' then
                    local tile = map_array[x][y]
                    local sprite = tile_packets[tile[1]][tile[2]]
                    mset(x+offset,y,sprite)     -- note: map set even when mask drawn over, for flag purposes.
                    if tile[3] != 1 then
                       local flip_h = flip_sig_table[tile[3]][1]
                        local flip_v = flip_sig_table[tile[3]][2]
                        local mask = {sprite,mget(x+128,y),x*8,y*8,flip_h,flip_v}
                        mask.draw_function=draw_mask
                        add(mask_table[_ground], mask)
                    end
                --else
                    --if (_ground == 'back') mset(x+offset,y,68)      -- temp
                end
            end
        end


    end


end

function new_map_object()

    local map_obj = {}
    for m in all(map_object) do add(map_obj,m) end     -- copy from map object schema
    return(map_object)

end