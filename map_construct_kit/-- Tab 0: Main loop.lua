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
    
    -- for ent in all(background_entities) do
    --     map_obj_draw_funcs[ent[1]](ent)
    -- end

    -- map(0, 0, devcamx, devcamy)    -- draw midground
   
    for _ground in all(grounds_strings) do
        if (_ground == 'mid' ) map(0, 0, devcamx, devcamy)    -- draw midground
        for mask in all(mask_table[_ground]) do draw_mask(mask) end
        for object in all(entities_tables[_ground]) do map_obj_draw_funcs[object.genre](object) end
    end

    for x = 1,16 do
        for y = 1,16 do
            print('+',devcamx+(x*32-1),devcamy+(y*32-2))
        end
    end

    map_anim_count+=1
    if (map_anim_count == 16) map_anim_count = 0

    -- for ent in all(midground_entities) do
    --     map_obj_draw_funcs[ent[1]](ent)
    -- end

    -- for ent in all(foreground_entities_entities) do
    --     map_obj_draw_funcs[ent[1]](ent)
    -- end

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
                if (menu == 3 and key == 'shape') item = menu_items.shape[1]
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
                if is_table(v) then
                    print(k..': '..selected(v),4,8*draw_row)
                else
                    print(k..': '..v,4,8*draw_row)   -- If not indexable, print key: value
                end
            end
        end
        print('>',0,8*menu_select)
    end



    -- for _ground in all(grounds_strings) do
    --     for mask in all(mask_table[_ground]) do draw_mask(mask) end 
    --     for object in all(entities_tables[_ground]) do object.draw_function(object) end
    -- end

    if menu == 3 then
        local shapes = grounds_list[selected(menu_items.ground)]
        if #shapes > 0 then
            
            for s = 1,#shapes do
                local colour = s == menu_items.shape[1] and 8 or 7
                print(s,shapes[s][4]*8+devcamx,shapes[s][5]*8+devcamy,colour)
            end
            color()
        end
    end

    if menu == 1 then
        spr(tile_packets[selected(menu_items.tile)][1],mcelx*8+devcamx,mcely*8+devcamy)
    elseif menu == 2 then
        spr(selected(menu_items.sprite),mcelx*8,mcely*8)
    end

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
            if (menu == 3) zoom_to_shape()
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
            if (menu == 3) zoom_to_shape()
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

    if (btnp(0,1)) copy_to_clipboard()           -- Press s to save to clipboard
    --     local shape_set = grounds_list[selected(menu_items.ground)]
    --     local string_out = ''
    --     for shape in all(shape_set) do
    --         for num,chunk in ipairs(shape) do
    --             if num == 1 then
    --                 string_out = string_out..chunk
    --             else
    --                 string_out = string_out..','..tostr(chunk)
    --             end
    --             if (num == #shape) string_out = string_out..'|'
    --         end 
    --     end
    --     printh(string_out, '@clip')
    -- end

    if btnp(3,1) and menu == 3 then           -- 'd' to delete currently selected shape
        local shape_set = grounds_list[selected(menu_items.ground)]
        deli(shape_set,menu_items.shape[1])
        level_transition = true
        if (menu_items.shape[1] > #shape_set) menu_items.shape[1] = #shape_set
    end

end

function zoom_to_shape()

    local shape = selected(menu_items.shape)

    devcamx = (shape[4]*-8)+64
    devcamy = (shape[5]*-8)+64

end