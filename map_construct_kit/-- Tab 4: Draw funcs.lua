-- Tab 4: Draw funcs

function draw_mask(mask)

    if mask_hide == false then
        sspr(mask[1],mask[2],mask[3],mask[4],devcamx+mask[5],devcamy+mask[6])
    end

end

function draw_map_object(object)

	local anim_table = object.anim_table
	spr(anim_table[object.state+1][object.frame], map_ref_x+(object.celx*8)+object.celoffx, map_ref_y+(object.cely*8)+object.celoffy, 1, 1, object.flip)	

end

function draw_map_mover(object)

	local xpos = map_ref_x+(object.celx*8)+object.celoffx
	local ypos = map_ref_y+(object.cely*8)+object.celoffy

	for x = 1,#object.draw_table do
		for y = 1,#object.draw_table[1] do
			if (object.draw_table[x][y] != 0) spr(object.base_sprite+object.draw_table[x][y], xpos+(8*(x-1)), ypos+(8*(y-1)))
		end
	end
	for m = 1,#object.mantle_points do print(object.mantle_points[m],16,16+(8*m)) end

end

function draw_waypoint(ents_list, list_position)

    local ent = ents_list[list_position]    -- Draw lines if waypoints adjacent in _ground entities list
    spr(0,map_ref_x+(ent[2]), ent[3])
    if list_position != 1 then
        if ents_list[list_position-1][1] == 'waypoint' then
            local wp = ents_list[list_position-1]
            line(ent[2],ent[3],wp[2],wp[3],8)
        end
    end
    if list_position != #ents_list then
        if ents_list[list_position+1][1] == 'waypoint' then
            local wp = ents_list[list_position+1]
            line(ent[2],ent[3],wp[2],wp[3],8)
        end
    end

end