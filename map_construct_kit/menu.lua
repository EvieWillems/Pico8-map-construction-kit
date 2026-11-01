
proto_menu = {mousex=0,mousey=0,ground={1,grounds_strings}}

proto_tile_menu = {shape={1,shape_keys},
                        tile={1,packet_keys},
                        dir={1,dirs},
                        reps={1,reps_list}}

proto_map_obj_menu = {genre={1,map_obj_genres},
                        dir={1,dirs}}

proto_view_delete_menu = {}     -- Not sure how this one will work

sub_menu_keys = {'tiles','map_objs','view_delete'}

sub_menus = {tiles={main=proto_tile_menu,key='tile'},
                map_objs={main=proto_map_obj_menu,key='genre'},
                view_delete={main=proto_view_delete_menu,key=''}}

menu_specifics = {map_mover={width={1,reps_list},height={1,reps_list}},    -- <--It's silly, but this references reps_list to preserve the schema
                        trig_volume={pass_func={1,trigger_pass_funcs}},    -- params for specific ent_type looped through when adding to menu object
                        trig_switch={pass_func={1,trigger_pass_funcs}},     -- format = table with index and ref table
                        pickup={type={1,pickup_types}},
                        decoration={type={1,decoration_types}}}


function create_menu_object()   -- create_menu_object draws from proto_menu, goes to create_sub_menu_object to compose menu for specific insert type.

        sub = create_sub_menu_object(sub_menus[sub_menu_keys[menu]])    -- Pass the sub-menu corresponding to menu_keys at index == menu (variable, num)
        local menu_obj = create_instance(proto_menu, sub)

        return menu_obj
end

function create_sub_menu_object(sub_menu)       -- Parameter is an item in sub_menus

        local s_m_obj = {}

        local subtype_key = sub_menu.main[sub_menu.key]
        local subtype = subtype_key[2][subtype_key[1]]
        s_m_obj['type'] = subtype

        if is_in(subtype, menu_specifics) then  -- Find the type of insert, loop through to see what specific menu options it needs
                s_m_object = create_instance(s_m_obj, menu_specifics[subtype])
        end
        
        return s_m_obj
end



function create_instance(template,specifics)

        local new_instance = {}

        for k,v in pairs(template) do
                new_instance[k] = v
        end

        for k,v in pairs(specifics) do
                new_instance[k] = v
        end

        return new_instance

end

function is_in(key,table)
        for k in all(table) do
                if (k == key) return true
        end
        return false
end

menu_items = create_menu_object()

menu_hide = false



function add_to_shape_list()

        local data_out = {type=menu_items.type}         -- shape, map_obj
        local order_list = {'dir','tile','mousex','mousey','reps'}
        local selected_ground = menu_items.ground[2][menu_items.ground[1]]

        for field in all(order_list) do
                if is_in(field,menu_items) then
                        local ff = menu_items[field][2]
                        local fs = menu_items[field][1]
                        data_out[field] = ff[fs]
                end
        end

        add(grounds_list[selected_ground],data_out)

end