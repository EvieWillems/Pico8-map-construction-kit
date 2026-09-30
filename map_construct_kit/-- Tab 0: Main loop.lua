-- tab 0: main loop

function _init()


    poke(0x5f56, 0x80)  -- Sets map to 0x80 mem
    poke(0x5f57, 0)     -- Sets map to 256 x 128 cels
    poke(0x5f2d, 1)   -- Allows devkit mode

    in_setup = true


    mask_hide = false

end

function _update()

    if in_setup then
		setup_data()
		in_setup = false
	end

    if level_transition == true then

        

        if menu_items[1][1] == 0 then       -- initial setup
            for _g = 1,#grounds_strings do map_setup(grounds_strings[_g]) end     -- For game engine
            menu_items[1][1] = 1
        else
            map_setup(grounds_strings[menu_items[1][1]])    -- just setting current ground saves time
        end



        
        
        level_transition = false
        
    end

    dev_controls()

end


function _draw()

    cls(12)
    map(128, 0, devcamx, devcamy)  -- draw background
    map(0, 0, devcamx, devcamy)    -- draw midground

    map_anim_count+=1

    if (map_anim_count == 16) map_anim_count = 0

    local selected_ground = menu_items[1][1]
    local selected_shape = menu_items[2][1]
    local selected_packet = menu_items[3][1]
    local selected_dir = menu_items[4][1]
    local selected_reps = menu_items[5][1]

    

    for _ground in all(grounds_strings) do
        for mask in all(mask_table[_ground]) do draw_mask(mask) end 
        for object in all(entities_tables[_ground]) do object.draw_function(object) end
    end

    rect(devcamx-1,devcamy-1,devcamx+(128*8)+1,devcamy+(128*8)+1)

    if menu == 1 then

        spr(tile_packets[packet_keys[selected_packet]][1],(mcelx*8)+devcamx,(mcely*8)+devcamy)
        print('<', 34,8+(8*menu_select))
        print('mx: '..mcelx,0,0)
        print('my: '..mcely,0,8)
        print('grn: '..grounds_strings[selected_ground],0,16)
        print('sha: '..shape_keys[selected_shape],0,24)
        print('pac: '..packet_keys[selected_packet],0,32)
        print('dir: '..dirs[selected_dir],0,40)
        print('rep: '..selected_reps,0,48)
        if (mask_hide) print('mask_hide = on',0,54)

    elseif menu == 2 then

        print('<', 34,8+(8*menu_select))
        print('mx: '..mcelx,0,0)
        print('my: '..mcely,0,8)
        print('grn: '..grounds_strings[selected_ground],0,16)


    elseif menu == 3 then

        local shapes = grounds_list[grounds_strings[selected_ground]]
        for sh = 1,#shapes do

            print(sh,devcamx+(shapes[sh][4]*8),devcamy+(shapes[sh][5]*8),7)
            if (menu_select == sh) print(sh,devcamx+(shapes[sh][4]*8),devcamy+(shapes[sh][5]*8),8)
            print('',0,0,7)
        end

    end

end



function dev_controls()

    local selected_ground = menu_items[1][1]
    local selected_shape = menu_items[2][1]
    local selected_packet = menu_items[3][1]
    local selected_dir = menu_items[4][1]
    local selected_reps = menu_items[5][1]
    local shape_set = grounds_list[grounds_strings[selected_ground]]

    if mask_hide and btnp(5,1) then
        mask_hide = false
    elseif btnp(5,1) then
        mask_hide = true
    end

    if btn(0) then
        devcamx += 4
    elseif btn(1) then
        devcamx -= 4
    elseif btn(2) then
        devcamy += 4
    elseif btn(3) then
        devcamy -= 4
    end

    mousex = stat(32)-devcamx
    mousey = stat(33)-devcamy
    mcelx = flr(mousex/8)
    mcely = flr(mousey/8)

    if btnp(4,1) then       -- tab to change menus
        menu += 1
        if (menu > 2) menu = 1
        menu_select = 1
    end

    if menu == 1 then
        if btnp(4) then
            menu_items[menu_select][1] += 1
            if (menu_items[menu_select][1] > #menu_items[menu_select][2]) menu_items[menu_select][1] = 1
        elseif btnp(5) then
            menu_items[menu_select][1] -= 1
            if (menu_items[menu_select][1] < 1) menu_items[menu_select][1] = #menu_items[menu_select][2]
        end
    elseif menu == 2 then
        --;;;;;;;;;;;;;;;;;;;;
    elseif menu == 3 then
        local selected_ground = menu_items[1][1]
        local shapes = grounds_list[grounds_strings[selected_ground]]
        if btnp(4) then             -- While in shape select menu, 'c' to zoom to selected shape
            devcamx = (shapes[menu_select][4]*-8)+64
            devcamy = (shapes[menu_select][5]*-8)+64
        end
        if btnp(3,1) then           -- 'd' to delete currently selected shape
            deli(shapes,menu_select)
            level_transition = true
            if (menu_select > #shapes) menu_select = #shapes
        end
    end


    if stat(36) == -1 then
        menu_select += 1
        if menu == 1 then
            if (menu_select > #menu_items) menu_select = 1
        elseif menu == 2 then
            if (menu_select > #grounds_list[grounds_strings[selected_ground]]) menu_select = 1
        end
    end

    if stat(36) == 1 then
        menu_select -= 1
        if menu == 1 then
            if (menu_select < 1) menu_select = #menu_items
        elseif menu == 2 then
            if (menu_select < 1) menu_select = #grounds_list[grounds_strings[selected_ground]]
        end
    end

    if stat(34) != 0 and mouse_held != true then
        
        
        add(shape_set, {shape_keys[selected_shape],dirs[selected_dir],packet_keys[selected_packet], mcelx, mcely, selected_reps})
        grounds_list[grounds_strings[selected_ground]] = shape_set
        
        local offset = 0
        if (selected_ground == 1) offset = 128
        mset(mcelx+offset,mcely,tile_packets[packet_keys[selected_packet]][1])
        mouse_held = true
        level_transition = true
    end

    if (stat(34) == 0) mouse_held = false

    --if (btnp(4,1)) level_transition = true
    
    if btnp(0,1) then           -- Press s to save to clipboard
        local shape_set = grounds_list[grounds_strings[menu_items[1][1]]]
        local string_out = ''
        for shape in all(shape_set) do
            for num,chunk in ipairs(shape) do
                if num == 1 then
                    string_out = string_out..chunk
                elseif type(chunk) == 'string' then
                    string_out = string_out..','..tostr(chunk)
                else
                    string_out = string_out..','..tostr(chunk)
                end
                if (num == #shape) string_out = string_out..'|'
            end 
        end
        printh(string_out, '@clip')
    end


end
