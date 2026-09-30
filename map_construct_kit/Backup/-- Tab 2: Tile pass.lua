-- tab 2: tile pass

function tile_pass(map_array)

    local out_array = {}
    
    for x = 1,#map_array do         -- toy function for testing
        add(out_array,{})
        for y = 1,#map_array[1] do
            add(out_array[x],{})
            out_array[x][y][1] = map_array[x][y]    -- adds tile pack desig to cel on new array
        
            --if (map_array[x][y] != 0) mset(x,y,tile_packets[map_array[x][y]][1][1]) -- for testing

        end
            

    end

    for x = 1,#out_array do     -- out_array format: 1: tile packet code, 2: specific tile, 3: flip bool

        for y = 1,#out_array[1] do

            local direct_table = {1,1,1,1}
            local test_sig = 0b0000

            if x == 1 then              -- direct table works like bitfield, prevents out of bounds testing.
                direct_table[4] = 0
            elseif x == #out_array then
                direct_table[3] = 0
            end

            if y == 1 then
                direct_table[2] = 0
            elseif y == #out_array[1] then
                direct_table[1] = 0
            end

            if (map_array[x-direct_table[4]][y] == map_array[x][y]) test_sig = (test_sig | l_sig)
            if (map_array[x+direct_table[3]][y] == map_array[x][y]) test_sig = (test_sig | r_sig)
            if (map_array[x][y-direct_table[2]] == map_array[x][y]) test_sig = (test_sig | u_sig)
            if (map_array[x][y+direct_table[1]] == map_array[x][y]) test_sig = (test_sig | d_sig)

            local tile = test_tile_sigs(test_sig)

            add(out_array[x][y], tile[1])       -- adds tile num and flip field to map_array
            add(out_array[x][y], tile[2])       -- map_array now consists of [1]str: tile pack, [2]int: tilen num, [3]:int: flip field


            --if (map_array[x][y] != 0) mset(x,y,tile_packets[map_array[x][y]][1][1])
        end
    end

    return(out_array)

end

function test_tile_sigs(test_sig)

    local match_found = true

    for t1 = 1,#tile_sigs_table do
        for t2 = 1,#tile_sigs_table[t1] do
            if (test_sig == tile_sigs_table[t1][t2]) return({t1,t2})   -- return tile match num and appropriate flip field num
        end
    end

    return({1,1})                      -- if not match found, returns base tile (all corners) and no flips

end