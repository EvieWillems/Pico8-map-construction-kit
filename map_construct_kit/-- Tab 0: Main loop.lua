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

        for _ground in all(grounds_strings) do
            map_setup(_ground)
        end

        level_transition = false
        
    end
    
    dev_controls()

end


function _draw()

    cls(12)
    map(128, 0, devcamx, devcamy)  -- draw background   
    print(map_anim_count)
    
    for ent in all(background_entities) do
        map_obj_draw_funcs[ent[1]](ent)
    end

    map(0, 0, devcamx, devcamy)    -- draw midground
   
    for x = 1,16 do
        for y = 1,16 do
            if (x%2 == 0 and y%2 == 0) print('+',devcamx+(x*16),devcamy+(y*16))
        end
    end

    map_anim_count+=1
    if (map_anim_count == 16) map_anim_count = 0

    for ent in all(midground_entities) do
        map_obj_draw_funcs[ent[1]](ent)
    end

    menu_keys = {}


    if menu_hide == false then
        local draw_row = 0
        local end_list = {}
        for index = 1,#order_list do    -- Draw prioritised lines in order, then move on to lines specific to objs
            local key = order_list[index]
            if is_in(key,menu_items) then
                add(menu_keys,key)
                draw_row += 1
                local item = menu_items[key]
                if is_table(item) then   -- Check if menu item is indexable
                    -- local selection = selected(item)
                    print(key..': '..selected(item),4,8*draw_row)
                else
                    print(key..': '..item,4,8*draw_row)   -- If not indexable, print key: value
                end
            end
        end
        for k,v in pairs(menu_items) do
            if is_in(k,menu_keys) == false then
                add(menu_keys,k)
                draw_row += 1
                print(k..': '..selected(v),4,8*draw_row)
            end
        end
        print('>',0,8*menu_select)
    end

    if menu == 1 then
        spr(tile_packets[selected(menu_items.tile)][1],mcelx*8,mcely*8)
    elseif menu == 2 then
        spr(selected(menu_items.sprite),mcelx*8,mcely*8)
    end

    local g_list = grounds_list[selected(menu_items.ground)]
    if #g_list > 0 then
        local shape = g_list[#g_list]
        for i = 1,#shape do
            print(shape[i],64,8*i)
        end
    end

    -----------------------------

    -- if menu == 1 then
    --     local menu_items = tile_menu
    -- elseif menu == 2 then
    --     local menu_items = map_obj_menu
    -- end

    -- if menu == 1 then
    --     local selected_ground = menu_items[1][1]
    --     local selected_shape = menu_items[2][1]
    --     local selected_packet = menu_items[3][1]
    --     local selected_dir = menu_items[4][1]
    --     local selected_reps = menu_items[5][1]
    --     local selected_map_obj = map_obj_menu[1][1]
    -- elseif menu == 2 then
    --     local selected_ground = menu_items[1][1]
    --     local selected_map_obj = menu_items[2][1]
    --     local selected_dir = menu_items[3][1]
    --     menu_items[4][2] = map_obj_genres[selected_map_obj]
    --     local selected_param = menu_items[4][1]
    -- end

    -- for _ground in all(grounds_strings) do
    --     for mask in all(mask_table[_ground]) do draw_mask(mask) end 
    --     for object in all(entities_tables[_ground]) do object.draw_function(object) end
    -- end

    -- rect(devcamx-1,devcamy-1,devcamx+(128*8)+1,devcamy+(128*8)+1)

    -- print('<', 34,8+(8*menu_select))
    -- print('mx: '..mcelx,0,0)
    -- print('my: '..mcely,0,8)
    -- print('grn: '..grounds_strings[selected_ground],0,16)

    -- if menu == 1 then

    --     spr(tile_packets[packet_keys[selected_packet]][1],(mcelx*8)+devcamx,(mcely*8)+devcamy)
    --     --print('<', 34,8+(8*menu_select))
    --     --print('mx: '..mcelx,0,0)
    --     --print('my: '..mcely,0,8)
    --     --print('grn: '..grounds_strings[selected_ground],0,16)
    --     print('sha: '..shape_keys[selected_shape],0,24)
    --     print('pac: '..packet_keys[selected_packet],0,32)
    --     print('dir: '..dirs[selected_dir],0,40)
    --     print('rep: '..selected_reps,0,48)
    --     if (mask_hide) print('mask_hide = on',0,54)

    -- elseif menu == 2 then
    --     spr(236,(mcelx*8)+devcamx,(mcely*8)+devcamy)
    --     local s_dir = map_obj_menu[2][1]
    --     local s_reps = map_obj_menu[3][1]
    --     print('gen: '..map_obj_genres[selected_map_obj],0,24)
    --     print('dir: '..dirs[s_dir],0,32)


    -- elseif menu == 3 then

    --     local shapes = grounds_list[grounds_strings[selected_ground]]
    --     for sh = 1,#shapes do

    --         print(sh,devcamx+(shapes[sh][4]*8),devcamy+(shapes[sh][5]*8),7)
    --         if (menu_select == sh) print(sh,devcamx+(shapes[sh][4]*8),devcamy+(shapes[sh][5]*8),8)
    --         print('',0,0,7)
    --     end

    -- end



end



function dev_controls()


    -- If in setup or tab pressed, run create_menu_object to generate specific sub-menu
    
    if btnp(4,1) then       -- tab to change menus
        menu += 1
        if (menu > #sub_menu_keys) menu = 1
        menu_select = 1
        menu_items = create_menu_object()
        set_cursor_sprite()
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

    if mask_hide and btnp(5,1) then
        mask_hide = false
    elseif btnp(5,1) then
        mask_hide = true
    end

    -- mousex = stat(32)-devcamx
    -- mousey = stat(33)-devcamy
    mcelx = flr((stat(32)-devcamx)/8)
    mcely = flr((stat(33)-devcamy)/8)
    menu_items.mousex = mcelx
    menu_items.mousey = mcely

    if btnp(4) then     -- If btn1 or btn2 pushed, cycle through options for presently selected item
        local key = menu_keys[menu_select]  -- Keys stored in separate table, created in order;
        if is_table(menu_items[key]) then
            menu_items[key][1] += 1             -- Lua doesn't like mixing keys and indices
            if (menu_items[key][1] > #menu_items[key][2]) menu_items[key][1] = 1
            --if is_in(selected(menu_items[key]),menu_specifics) then
            if is_in(key, {genre=0,type=0}) then
                local grab_field = menu_items[key]
                menu_items = create_menu_object()
                menu_items[key] = grab_field
                -- menu_select = get_index(key,menu_items)
                set_cursor_sprite()
            end
        end
        if (is_in(key,{tile=0,genre=0,sprite=0})) set_cursor_sprite()
    elseif btnp(5) then
        local key = menu_keys[menu_select]
        if is_table(menu_items[key]) then
            menu_items[key][1] -= 1
            if (menu_items[key][1] < 1) menu_items[key][1] = #menu_items[key][2]
            -- if is_in(selected(menu_items[key]),menu_specifics) then
            if is_in(key, {genre=0,type=0}) then
                local grab_field = menu_items[key]
                menu_items = create_menu_object()
                menu_items[key] = grab_field
                -- menu_select = get_index(key,menu_items)
                set_cursor_sprite()
            end
        end
        if (is_in(key,{tile=0,genre=0,sprite=0})) set_cursor_sprite()
    end

    if stat(36) == -1 then
        menu_select += 1
        if (menu_select > #menu_keys) menu_select = 1
    end

    if stat(36) == 1 then
        menu_select -= 1
        if (menu_select<1) menu_select = #menu_keys
    end

    if stat(34) != 0 and mouse_held != true then
        -- local menu_buffer = create_instance({},menu_items)
        add_to_shape_list()
        level_transition = true
    end

end

    ---------------------




--     if menu == 1 then
--         local menu_items = tile_menu
--     elseif menu == 2 then
--         local menu_items = map_obj_menu
--     end
--     print(menu_items)


--     if menu == 1 then
--         local selected_ground = menu_items[1][1]
--         local selected_shape = menu_items[2][1]
--         local selected_packet = menu_items[3][1]
--         local selected_dir = menu_items[4][1]
--         local selected_reps = menu_items[5][1]
--         local shape_set = grounds_list[grounds_strings[selected_ground]]
--     elseif menu == 2 then
--         local selected_ground = menu_items[1][1]
--         local selected_map_obj = menu_items[2][1]
--         local selected_dir = menu_items[3][1]
--         menu_items[4][2] = map_obj_genres[selected_map_obj]
--         local selected_param = menu_items[4][1]
--     end

    

--     if btnp(4,1) then       -- tab to change menus
--         menu += 1
--         if (menu > 3) menu = 1
--         menu_select = 1
--     end

--     if menu != 3 then
--         if btnp(4) then
--             menu_items[menu_select][1] += 1
--             if (menu_items[menu_select][1] > #menu_items[menu_select][2]) menu_items[menu_select][1] = 1
--         elseif btnp(5) then
--             menu_items[menu_select][1] -= 1
--             if (menu_items[menu_select][1] < 1) menu_items[menu_select][1] = #menu_items[menu_select][2]
--         end

--     else
--         local selected_ground = menu_items[1][1]
--         local shapes = grounds_list[grounds_strings[selected_ground]]
--         if btnp(4) then             -- While in shape select menu, 'c' to zoom to selected shape
--             devcamx = (shapes[menu_select][4]*-8)+64
--             devcamy = (shapes[menu_select][5]*-8)+64
--         end
--         if btnp(3,1) then           -- 'd' to delete currently selected shape
--             deli(shapes,menu_select)
--             level_transition = true
--             if (menu_select > #shapes) menu_select = #shapes
--         end
--     end


--     if stat(36) == -1 then
--         menu_select += 1
--         if menu == 1 then
--             if (menu_select > #menu_items) menu_select = 1
--         elseif menu == 3 then
--             if (menu_select > #grounds_list[grounds_strings[selected_ground]]) menu_select = 1
--         end
--     end

--     if stat(36) == 1 then
--         menu_select -= 1
--         if menu == 1 then
--             if (menu_select < 1) menu_select = #menu_items
--         elseif menu == 3 then
--             if (menu_select < 1) menu_select = #grounds_list[grounds_strings[selected_ground]]
--         end
--     end

--     if menu == 1 then
--         if stat(34) != 0 and mouse_held != true then
            
--             add(shape_set, {shape_keys[selected_shape],dirs[selected_dir],packet_keys[selected_packet], mcelx, mcely, selected_reps})
--             grounds_list[grounds_strings[selected_ground]] = shape_set
            
--             local offset = 0
--             if (selected_ground == 1) offset = 128
--             mset(mcelx+offset,mcely,tile_packets[packet_keys[selected_packet]][1])
--             mouse_held = true
--             level_transition = true
--         end
--     elseif menu == 2 then
--         if stat(34) != 0 and mouse_held != true then
--             local table = entities_tables[grounds_strings[selected_ground]]
--             add(table, {selected_map_obj,selected_dir,celx=mcelx,cely=mcely,celoffx=0,celoffy=0})
--             for k,v in pairs(map_obj_params[selected_map_obj]) do       -- add specific parameters to table after adding map_obj
--                 table[#table][k] = v
--             end
--         end
--     end


--     if (stat(34) == 0) mouse_held = false

--     --if (btnp(4,1)) level_transition = true
    
--     if btnp(0,1) then           -- Press s to save to clipboard
--         local shape_set = grounds_list[grounds_strings[menu_items[1][1]]]
--         local string_out = ''
--         for shape in all(shape_set) do
--             for num,chunk in ipairs(shape) do
--                 if num == 1 then
--                     string_out = string_out..chunk
--                 elseif type(chunk) == 'string' then
--                     string_out = string_out..','..tostr(chunk)
--                 else
--                     string_out = string_out..','..tostr(chunk)
--                 end
--                 if (num == #shape) string_out = string_out..'|'
--             end 
--         end
--         printh(string_out, '@clip')
--     end


-- end
