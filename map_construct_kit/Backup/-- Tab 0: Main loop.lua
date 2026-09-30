-- tab 0: main loop

function _init()


    poke(0x5f56, 0x80)  -- Sets map to 0x80 mem
    poke(0x5f57, 0)     -- Sets map to 256 x 128 cels
    poke(0x5f2d, 1)   -- Allows devkit mode


    packet_keys = {'s1','bl','s2'}

    shape_keys = {'l','f','d'}

    dirs = {'l','r','u','d'}

    stone1 = split'76,77,78,79,92,93,94,95,77'
    stone2 = {}
    for s2 = 1,9 do add(stone2,68) end
    tblank = {}
    for b = 1,9 do add(tblank,0) end
    tile_packets = {s1=stone1, s2=stone2, bl=tblank}

    --[[
    tile packets: packet consists of 1:block, 2:top, 3:side, 4:end
                                    5:hat, 6:corner, 7:tube-h, 8:tube-v, 9:fill
    ]]--

    tile_sigs_table =  {{0b0000},                                -- block
                        {0b1011,0b0000,0b0111},            -- top
                        {0b1110,0b1101},                      -- side (1=l, 2=r)
                        {0b0010,0b0001},                      -- end
                        {0b1000,0b0000,0b0100},            -- hat
                        {0b1010,0b1001,0b0110,0b0101},  -- corner
                        {0b0011},                                -- tube-h
                        {0b1100},                                -- tube-v
                        {0b1111}}                                -- fill
    --[[
    nb: some of the above sigs have "false" tables because testing function involves
        counting how many tables before match - this number then determines flip value.
        ]]--

    l_sig = 0b0001
    r_sig = 0b0010
    u_sig = 0b0100
    d_sig = 0b1000



    flip_sig_table = {{false,false},{true,false},{false,true},{true,true}}  -- keeps mem use down to reference this for tile flip


    shape_funcs = {l=line, f=fill, d=dot}

    

    level_transition = true
    current_level = 1

	map_object = {
		ent_type='map_object', genre='',
		celx=0, cely=0, width=1, height=1,
		flip_h=false, flip_v=false,
		base_sprite=0, frame=0, last_frame=0,
		object_id=0, state_table={static}}

    foreground_entities = {}
    midground_entities = {}
    background_entities = {}
    entities_tables = {back=background_entities,mid=midground_entities,fore=foreground_entities}

    mask_table = {back={},mid={},fore={}}     -- table containing sprite1/sprite2/scrxpos/scrypos/flip/flip sextuples, for masking sprites for map sprite "flipping":
                        -- sprite2 is sprite at corresponding position on background, drawn on top of masked position using spr()
    object_count = 0

    map_anim_count = 0

    dev_list_shapes = {}

    palt(0, false)
    palt(14, true)

    pseudo_table = split('2,19,15,9,10,13,6,5,18,20,1,4,3,17,8,16,7,12,11,14')
    pseudo_tracker = 0

    devcamx = 0
    devcamy = 0

    mousex = 0
    mousey = 0
    mcelx = 0
    mcely = 0
--[[
    map_array = {}

    for x = 1, 124 do       -- expand map array to 124 by 80
        add(map_array, {0})
        for y = 1,80 do add(map_array[x], 0) end
    end
]]--
    background_shape_set = {{'d','d','s2',4,4,5},{'l','l','s2',10,4,5}}
    midground_shape_set = {}
    foreground_shape_set = {}

    grounds_list = {back=background_shape_set,mid=midground_shape_set,fore=foreground_shape_set}
    grounds_strings = {'back','mid','fore'}

    reps_list = {}
    for r = 1,9 do add(reps_list,r) end

    menu_select = 1
    menu_items = {{0,grounds_strings},{1,shape_keys},{1,packet_keys},{1,dirs},{1,reps_list}}

    --[[

 shape data format: d       r          s1           123    123      (4)                       |                  @
              (shape)  (direction) (tile packet) (celx) (cely) (repeats - optional)      break for object   break for level

shapes: d = dot, f = fill, l - line

map_object types: hea = heart; cor = corner; wfl = waterfall

]]--


    midground_data_complete = 'd,0,s1,14,4|l,r,s1,4,4|l,u,s1,4,14|l,l,s1,14,14|l,d,s1,14,5|f,d,s1,8,8@d,s1,14,4'
    mask_hide = false

end

function _update()

    if level_transition == true then


        --[[
        function populate_map takes a shape set (a list of the constructor shapes with positions) and unpacks them,
        returning a 2d array listing the tile packets at each location.

        it then passes this to tile_pass, which goes through and sets the specific tiles within the
        packets by context of their surroundings.

        this is then used to set the map for the correct _ground.
        ]]--
        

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

    --for x in all(mask_table) do
    --    spr(x[1],x[2]*8,x[3]*8)
    --end

    --for x = 1, #dev_list_shapes do
    --    print(dev_list_shapes[x],x*16,8)
    --end

    map_anim_count+=1
--[[
    for entity in all(background_entities) do
        draw_objects(entity)
    end

    for entity in all(midground_entities) do
    	draw_objects(entity)
	end
]]--
    if (map_anim_count == 16) map_anim_count = 0

    local selected_ground = menu_items[1][1]
    local selected_shape = menu_items[2][1]
    local selected_packet = menu_items[3][1]
    local selected_dir = menu_items[4][1]
    local selected_reps = menu_items[5][1]

    spr(tile_packets[packet_keys[selected_packet]][1],(mcelx*8)+devcamx,(mcely*8)+devcamy)
    print('<', 34,8+(8*menu_select))
    print('mx: '..mcelx,0,0)
    print('my: '..mcely,0,8)
    print('grn: '..grounds_strings[selected_ground],0,16)
    print('sha: '..shape_keys[selected_shape],0,24)
    print('pac: '..packet_keys[selected_packet],0,32)
    print('dir: '..dirs[selected_dir],0,40)
    print('rep: '..selected_reps,0,48)

    for _ground in all(grounds_strings) do
        for mask in all(mask_table[_ground]) do draw_mask(mask) end 
        for object in all(entities_tables[_ground]) do object.draw_function(object) end
    end

--[[
    local selected_ground = menu_items[1][1]
    grounds_list[selected_ground]
    if #grounds_list[selected_ground] > 0 then        -- prints last added
        for i = 1,#shape_set[#shape_set] do print(shape_set[#shape_set][i],6,48+(8*i)) end
    end
]]--
    rect(devcamx-1,devcamy-1,devcamx+(128*8)+1,devcamy+(128*8)+1)


end



function dev_controls()

    if mask_hide and btnp(5,1) then
        mask_hide = false
    elseif btnp(5,1) then
        mask_hide = true
    end

    if btn(0) then
        devcamx += 2
    elseif btn(1) then
        devcamx -= 2
    elseif btn(2) then
        devcamy += 2
    elseif btn(3) then
        devcamy -= 2
    end

    mousex = stat(32)-devcamx
    mousey = stat(33)-devcamy
    mcelx = flr(mousex/8)
    mcely = flr(mousey/8)

    if btnp(4) then
        menu_items[menu_select][1] += 1
        if (menu_items[menu_select][1] > #menu_items[menu_select][2]) menu_items[menu_select][1] = 1
    elseif btnp(5) then
        menu_items[menu_select][1] -= 1
        if (menu_items[menu_select][1] < 1) menu_items[menu_select][1] = #menu_items[menu_select][2]
    end

        --menu_items = {{1,grounds_list},{1,shape_keys},{1,dirs},{1,reps_list}}


    if stat(36) == -1 then
        menu_select += 1
        if (menu_select > #menu_items) menu_select = 1
    end

    if stat(36) == 1 then
        menu_select -= 1
        if (menu_select < 1) menu_select = #menu_items
    end

    if stat(34) != 0 then
        
        local selected_ground = menu_items[1][1]
        local selected_shape = menu_items[2][1]
        local selected_packet = menu_items[3][1]
        local selected_dir = menu_items[4][1]
        local selected_reps = menu_items[5][1]
        local shape_set = grounds_list[grounds_strings[selected_ground]]
        add(shape_set, {shape_keys[selected_shape],dirs[selected_dir],packet_keys[selected_packet], mcelx, mcely, selected_reps})
        grounds_list[grounds_strings[selected_ground]] = shape_set
        --level_transition = true
        mset(mcelx,mcely,tile_packets[packet_keys[selected_packet]][1])

    end

    if (btnp(4,1)) level_transition = true

end