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

    if level_transition then

        for _ground in all(grounds_strings) do
            map_setup(_ground)
            setup_map_entities(_ground)
        end

        level_transition = false
        
    end
    
    dev_controls()

end


function _draw()

    cls(12)
    map(128, 0, map_ref_x, map_ref_y)  -- draw background   
    print(map_anim_count)
    
   
    for _ground in all(grounds_strings) do
        if (_ground == 'mid' ) map(0, 0, map_ref_x, map_ref_y)    -- draw midground
        for mask in all(mask_table[_ground]) do draw_mask(mask) end
        for object in all(entities_tables[_ground]) do object.draw_func(object) end
    end

    for x = 1,16 do
        for y = 1,16 do
            print('+',map_ref_x+(x*32-1),map_ref_y+(y*32-2))
        end
    end

    map_anim_count+=1
    if (map_anim_count == 16) map_anim_count = 0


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


    if menu == 3 then
        local shapes = grounds_list[selected(menu_items.ground)][shape_obj_switch]
        if #shapes > 0 then
            
            for s = 1,#shapes do
                local colour = s == menu_items.shape[1] and 8 or 7
                if shape_obj_switch == 2 then
                    local map_obj = shapes[s]
                    print(s,map_obj[3]*8+map_ref_x,map_obj[4]*8+map_ref_y,colour)
                else
                    print(s,shapes[s][4]*8+map_ref_x,shapes[s][5]*8+map_ref_y,colour)
                end
            end
            color()
        end
    end

    if menu == 1 then
        spr(tile_packets[selected(menu_items.tile)][1],mcelx*8+map_ref_x,mcely*8+map_ref_y)
    elseif menu == 2 then
        spr(selected(menu_items.sprite),mcelx*8+map_ref_x,mcely*8+map_ref_y)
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
        if (menu != 3) shape_obj_switch = menu
    end

    if btn(0) then
        map_ref_x += 4
    elseif btn(1) then
        map_ref_x -= 4
    elseif btn(2) then
        map_ref_y += 4
    elseif btn(3) then
        map_ref_y -= 4
    end

    if mask_hide and btnp(5,1) then     -- press 'a' to toggle tilemasks
        mask_hide = false
    elseif btnp(5,1) then
        mask_hide = true
    end


    mcelx = flr((stat(32)-map_ref_x)/8)
    mcely = flr((stat(33)-map_ref_y)/8)
    menu_items.mousex = mcelx
    menu_items.mousey = mcely

    if btnp(4) then                                     -- If btn1 or btn2 pushed, cycle through options for presently selected item
        local key = menu_keys[menu_select]              -- Keys stored in separate table, created in order;
        if is_table(menu_items[key]) then
            menu_items[key][1] += 1                     -- Lua doesn't like mixing keys and indices
            if menu_items[key][1] > #menu_items[key][2] then
                if menu == 3 then
                    if shape_obj_switch == 1 then
                        shape_obj_switch = 2
                    else
                        shape_obj_switch = 1
                    end
                    menu_items = create_menu_object()
                end
                menu_items[key][1] = 1
            end
                if is_in(key, {genre=0,type=0}) then
                local grab_field = menu_items[key]
                menu_items = create_menu_object()
                menu_items[key] = grab_field
                set_cursor_sprite()
            end
            if (menu == 3) zoom_to_shape()
        end
        if (is_in(key,{tile=0,genre=0,sprite=0})) set_cursor_sprite()
    elseif btnp(5) then
        local key = menu_keys[menu_select]
        if is_table(menu_items[key]) then
            menu_items[key][1] -= 1
            if menu_items[key][1] < 1 then
                if menu == 3 then
                    if shape_obj_switch == 1 then
                        shape_obj_switch = 2
                    else
                        shape_obj_switch = 1
                    end                    
                    menu_items = create_menu_object()
                end
                menu_items[key][1] = #menu_items[key][2]
            end
            if is_in(key, {genre=0,type=0}) then
                local grab_field = menu_items[key]
                menu_items = create_menu_object()
                menu_items[key] = grab_field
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
        add_to_shape_list()
        level_transition = true
    end

    if (btnp(0,1)) copy_to_clipboard()           -- Press s to save to clipboard


    if btnp(3,1) and menu == 3 then           -- 'd' to delete currently selected shape
        local shape_set = grounds_list[selected(menu_items.ground)][shape_obj_switch]
        deli(shape_set,menu_items.shape[1])
        level_transition = true
        if (menu_items.shape[1] > #shape_set) menu_items.shape[1] = #shape_set
    end

end

function zoom_to_shape()

    local shape = selected(menu_items.shape)

    local key1 = 'celx'
    local key2 = 'cely'

    if shape_obj_switch == 1 then
        key1 = 4
        key2 = 5
    end

    map_ref_x = (shape[key1]*-8)+64
    map_ref_y = (shape[key2]*-8)+64

end

function shape_info(shape)
    local row = 0
    for k,v in pairs(shape) do
        row += 1
        local val = v
        if (is_table(v)) val = selected(v)
        print(k..': '..val, 80,row*8)
    end
end