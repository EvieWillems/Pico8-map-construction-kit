-- Tab 6: Add to shape list
    

function add_to_shape_list()

    if (menu == 3) return       -- little guard to catch misclicks on view/delete menu

    local menu_buffer = create_instance({},menu_items)

    menu_buffer.ground = nil
    menu_buffer['xpos'] = menu_buffer.mousex      -- set xpos and ypos keys, then delete mousex and mousey keys
    menu_buffer['ypos'] = menu_buffer.mousey
    menu_buffer.mousex = nil
    menu_buffer.mousey = nil

    local shape_out = {}

    if menu == 1 then
        for key in all(order_list) do       -- tile shapes are indexed
            if is_in(key,menu_buffer) then
                if is_table(menu_buffer[key]) then
                    add(shape_out,selected(menu_buffer[key]))
                else
                    add(shape_out,menu_buffer[key])     -- xpos and ypos do not use selected(), so need adding directly
                end
            end
        end
        for k,v in pairs(menu_buffer) do
            if is_in(k,order_list) == false then
                if is_table(v) then
                    add(shape_out,selected(v))
                else
                    add(shape_out,v)
                end
            end
        end

        add(grounds_list[selected(menu_items.ground)],shape_out)    -- add to _ground list
    
    else

        for k,v in pairs(menu_buffer) do
            if is_table(menu_buffer[k]) then
                shape_out[k] = selected(v)
            else
                shape_out[k] = v
            end
        end

        add(entities_tables[selected(menu_items.ground)],shape_out)     -- add to map_obj list for _ground
    
    end


end


function copy_to_clipboard()

    local shape_set = grounds_list[selected(menu_items.ground)]
    
    local string_out = ''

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

    string_out = sub(string_out,1,-2)..'*'        -- separate shapes from map objs

    local map_objs_set = entities_tables[selected(menu_items.ground)]

    for map_obj in all(map_objs_set) do
        string_out = string_out..map_obj_codes[map_obj.genre]   -- first item is object genre, encoded to save characters
        for key in all(order_list) do
            if is_in(key,map_obj) and key != 'genre' then
                if is_in(map_obj[key],map_obj_codes) then
                    string_out = string_out..','..map_obj_codes[map_obj[key]]    -- string values are also encoded for space
                else
                    string_out = string_out..','..tostr(map_obj[key])
                end
            end
        end
        string_out = string_out..'|'
    end

    string_out = sub(string_out,1,-2)

    -- for map_obj in all(map_objs_set) do     -- loop through all map_objs for selected _ground
    --     for key,chunk in pairs(map_obj) do
    --         if key == 'genre' then                -- first item is object genre, encoded to save characters
    --             string_out = string_out..map_obj_codes[chunk]
    --         elseif key == 'pass_func' then     -- trigger pass funcs also encoded to save characters
    --             string_out = string_out..','..trigger_pass_func_codes[chunk]
    --         else
    --             string_out = string_out..','..tostr(chunk)
    --         end
    --     end
    --     string_out = string_out..'|'
    -- end


    printh(string_out, '@clip')     -- copy to clipboard
    
end