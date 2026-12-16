-- Tab 7: map obj data



function setup_map_entities(_ground)

    local map_obj_list_data = grounds_list[_ground][2]    -- NOTE: Each shape set contains two lists: a tile list, and a map_ents list.
 
    entities_tables[_ground] = {}

    object_count = 0

    for map_obj_data in all(map_obj_list_data) do

        local setup_func = map_ent_setup_funcs[map_obj_data[1]]
        print(map_obj_data[1],32,0)
        local map_obj = setup_func(map_obj_data)

        map_obj['ent_type'] = map_ent_codes[map_obj_data[1]]
        map_obj['object_id'] = object_count
        object_count += 1

        add(entities_tables[_ground],map_obj)       -- Need to sort out which table(s) to add to re collision

        if map_obj.ent_type == 'trig_volume' or map_obj.ent_type == 'trig_switch' then
            local waypoint_data = set_trigger_waypoints(entities_tables[_ground])       -- This needs doing here as function is called with list when trigger is last item added
            map_obj['target'] = waypoint_data.target
            map_obj['waypoints'] = waypoint_data.waypoints
        end
    
    end

end


function setup_map_mover(object)

    local object_out = {
        dir=object[2],
        celx=object[3],cely=object[4],
        width=object[5],height=object[6],
        celoffx=0,celoffy=0,
        sprite=object[7],-- sprite to become tile packet
        frame=1,draw_func=draw_map_mover,
        move_func=object[8],                
        position=1,speed=1      -- NOTE: Need to add field to map-mover for variable speed
    }

    local tile_array = {}

    for x = 1,object_out.width do
        add(tile_array,{})
        for y = 1,object_out.height do
            add(tile_array[x],object_out.sprite)
        end
    end

    object_out['draw_table'] = tile_array

    return object_out     

end


function setup_waypoint(object)
    local obj_out = {
        dir=object[2], celx=object[3], cely=object[4],
        celoffx=0,celoffy=0,
        sprite=object[5], frame=1, draw_func=draw_waypoint
    }
    return obj_out
end


function setup_trig_volume(object)
    local obj_out = {
        dir=object[2], celx=object[3], cely=object[4],
        celoffx=0,celoffy=0,
        width=object[5], height=object[6],
        sprite=object[7], frame=1, draw_func=draw_trig_volume,                  -- sprite to become sprite packet, for animations
        pass_func=map_ent_codes[object[8]]
    }
    return obj_out
end

function set_trigger_waypoints(map_obj_list)            -- triggers look back to waypoints until they find something that isn't a waypoint


    local waypoint_list = {}
    local target_pos = #map_obj_list - 1
    
    while target_pos > 1 and map_obj_list[target_pos]['ent_type'] == 'waypoint' do      -- count backwards in map_obj_list from just-added trigger,
        add(waypoint_list,map_obj_list[target_pos])                                     -- adding waypoints, until non-waypoint found.
        target_pos -= 1
    end

    local trigger_target = map_obj_list[target_pos]

    return {waypoints=waypoint_list,target=trigger_target}

end

-- *wp,l,1,1,0|tv,l,2,1,1,1,0,st
-- *mm,l,10,4,1,1,64,st


