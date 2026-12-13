-- tab 2: tile pass

function tile_pass(map_array, _ground)

    local out_array = {}
    
    for x = 1,#map_array do         -- toy function for testing
        add(out_array,{})
        for y = 1,#map_array[1] do
            add(out_array[x],{})
            out_array[x][y][1] = map_array[x][y]    -- adds tile pack desig to cel on new array
        
            --if (map_array[x][y] != 0) mset(x,y,tile_packets[map_array[x][y]][1][1]) -- for testing

        end
            

    end
    
    local offset = 0

    if (_ground == 'back') offset = 128
    if (_ground == 'fore') return

    for x = 0,128 do        -- resets map at _ground to zero
        for y = 0,128 do
            mset(x+offset, y, 0)
        end
    end
    
    for x = 1,#out_array do

        local direct_table = {1,1,1,1}

        if x == 1 then              -- direct table works like bitfield, prevents out of bounds testing.
            direct_table[4] = 0
        elseif x == #out_array then
            direct_table[3] = 0
        end

        for y = 1,#out_array[1] do

            local packet = map_array[x][y]
            
            if type(packet) == 'string' then

                local test_sig = 0b0000

                if y == 1 or y == #out_array[1] then
                    if (y ==1) direct_table[2] = 0
                    if (y == #out_array[1]) direct_table[1] = 0
                else
                    direct_table[1] = 1
                    direct_table[2] = 1
                end

                if (direct_table[4] != 0 and map_array[x-1][y] == packet) test_sig = (test_sig | l_sig)
                if (direct_table[3] != 0 and map_array[x+1][y] == packet) test_sig = (test_sig | r_sig)
                if (direct_table[2] != 0 and map_array[x][y-1] == packet) test_sig = (test_sig | u_sig)
                if (direct_table[1] != 0 and map_array[x][y+1] == packet) test_sig = (test_sig | d_sig)

                local tile = test_tile_sigs(test_sig,packet,x,y,_ground)

                mset(x+offset,y,tile_packets[packet][tile])
            end
        end
    end

end

function test_tile_sigs(test_sig,packet_str,celx,cely,_ground)

    for t = 1,#tile_sigs_table do
        if (test_sig == tile_sigs_table[t]) return t
        
    end

    for t1 = 1,#mask_sigs_table do
        for t2 = 1,#mask_sigs_table[t1] do
            if test_sig == mask_sigs_table[t1][t2] then
                new_masks(t1,t2,packet_str,celx,cely,_ground)
                if t1 == 1 then
                    return 1
                else
                    return 9
                end
            end
        end
    end
    return 1
end

function new_masks(cat,tile,packet_str,celx,cely,_ground)

    local mask_data = packet_mask_data[packet_str]

    for t in all(mask_keys_table[cat][tile]) do

        add(mask_table[_ground], {mask_data[t[1]][1]+t[2],mask_data[t[1]][2]+t[3],
                        t[4],t[5], (celx*8)+t[2], (cely*8)+t[3]})        --x, y, width, height, drawx, drawy
    
    end


end