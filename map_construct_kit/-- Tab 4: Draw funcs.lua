-- Tab 4: Draw funcs

function draw_mask(mask)

    if mask_hide == false then
        sspr(mask[1],mask[2],mask[3],mask[4],map_ref_x+mask[5],map_ref_y+mask[6])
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
			spr(object.draw_table[x][y], xpos+(8*(x-1)), ypos+(8*(y-1)))
		end
	end
	-- for m = 1,#object.mantle_points do print(object.mantle_points[m],16,16+(8*m)) end

end

function draw_waypoint(object)

    spr(object.sprite, map_ref_x+(object.celx*8)+object.celoffx, map_ref_y+(object.cely*8)+object.celoffy)
    print(object.ent_type,map_ref_x+(object.celx*8)+object.celoffx, map_ref_y+(object.cely*8)+object.celoffy)
end

function draw_trig_volume(object)

    for w = 1,#object.waypoints do
        local a = object.waypoints[w]
        if w != #object.waypoints then
            local b = object.waypoints[w+1]
            line(map_ref_x+(a.celx*8)+a.celoffx,map_ref_y+(a.cely*8)+a.celoffy,map_ref_x+(b.celx*8)+b.celoffx,map_ref_y+(b.cely*8)+b.celoffy)
        else
            line(map_ref_x+(a.celx*8)+a.celoffx,map_ref_y+(a.cely*8)+a.celoffy,map_ref_x+(object.celx*8)+object.celoffx,map_ref_y+(object.cely*8)+object.celoffy)
        end
    end

    local target = object.target

    line(map_ref_x+(target.celx*8)+target.celoffx,map_ref_y+(target.cely*8)+target.celoffy,map_ref_x+(object.celx*8)+object.celoffx,map_ref_y+(object.cely*8)+object.celoffy)
end