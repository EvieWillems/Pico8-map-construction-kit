-- Tab 6: Add to shape list
    

function add_to_shape_list()

    if (menu == 3 or (menu == 1 and selected(menu_items.ground) == 'fore')) return       -- little guard to catch misclicks on view/delete menu, adding tiles to foreground

    local menu_buffer = create_instance({},menu_items)

    menu_buffer.ground = nil
    menu_buffer['celx'] = menu_buffer.mousex      -- set xpos and ypos keys, then delete mousex and mousey keys
    menu_buffer['cely'] = menu_buffer.mousey
    menu_buffer.mousex = nil
    menu_buffer.mousey = nil

    local shape_out = {}


        for key in all(order_list) do
            if is_in(key,menu_buffer) then
                if is_table(menu_buffer[key]) then
                    if key == 'genre' or key == 'trig_func' then
                        add(shape_out,map_ent_codes[selected(menu_buffer[key])])
                    else
                        add(shape_out,selected(menu_buffer[key]))
                    end
                else
                    add(shape_out,menu_buffer[key])     -- xpos and ypos do not use selected(), so need adding directly
                end
            end
        end

    if menu == 1 then
        add(grounds_list[selected(menu_items.ground)][1],shape_out)    -- add to _ground list
    else
        add(grounds_list[selected(menu_items.ground)][2],shape_out)     -- add to map_obj list for _ground
    end



end


function copy_to_clipboard()

    local string_out = ''

    for x = 1,2 do
    
        local shape_set = grounds_list[selected(menu_items.ground)][x]
    
        for shape in all(shape_set) do      -- loop through all the shapes in the selected _ground list
            for num,chunk in ipairs(shape) do
                if num == 1 then
                    string_out = string_out..chunk
                else
                    string_out = string_out..','..tostr(chunk)
                end
            end
            string_out = string_out..'|'
        end
        
        string_out = sub(string_out,1,-2)
        
        if (x == 1) string_out = sub(string_out,1,-2)..'*'        -- separate shapes from map objs
    
    end

    printh(string_out, '@clip')     -- copy to clipboard
    
end