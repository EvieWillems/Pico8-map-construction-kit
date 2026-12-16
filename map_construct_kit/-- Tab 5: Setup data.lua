-- Tab 5: setup data, multi-split

function setup_data()


    packet_keys = {'s1','s2','s3','bl','ld'}

    shape_keys = {'l','d'}

    dirs = {'l','r','u','d'}

    stone1 = split'76,77,78,92,93,94,95,77,79'
    stone2 = {}
    stone3 = split'64,65,66,67,80,81,82,83,79'
    tblank = {}
    ladder = {}

    for t = 1,9 do
        add(stone2,68)
        add(tblank,0)
        add(ladder,91)
    end
    
    tile_packets = {s1=stone1, s2=stone2, s3=stone3, bl=tblank, ld=ladder}
    for k,v in pairs(tile_packets) do   -- Makes tile_packets bi-directional
        tile_packets[v] = k
    end




    packet_mask_data={s1={block={96,32},tube_h={112,40},tube_v={120,40},fill={104,32}},
                        s2={block={32,32},tube_h={32,32},tube_v={32,32},fill={32,32}},
                        s3={block={0,32},tube_h={8,40},tube_v={16,40},fill={24,40}},
                        bl={block={120,32},tube_h={120,32},tube_v={120,32},fill={120,32}},
                        ld={block={120,32},tube_h={120,32},tube_v={120,32},fill={120,32}}}  -- table gives the pixel locations on the spritesheet for the
                                                                                            -- mask tiles for each packet, so sspr can grab them

    --[[
    tile packets: packet consists of 1:block, 2:top, 3:bottom, 4:side-l
                                    5:side-r, 6:tube-h, 7:tube-v, 8:fill, 9:blank
    ]]--

    tile_sigs_table =  {0b0000,         -- block
                        0b1011,         -- top
                        0b0111,         -- bottom  
                        0b1110,         -- side l
                        0b1101,         -- side r             
                        0b0011,         -- tube-h
                        0b1100,         -- tube-v
                        0b1111}         -- fill
                        
    
    mask_sigs_table = {{0b0010,0b0001,0b1000,0b1010,0b1001},    -- end l, end r, top hat, corner u-l, corner u-r -- (mset: block)
                        {0b0100,0b0110,0b0101}}       -- bottom hat, corner d-l, corner d-r -- (mset: blank)

    mask_keys_table = multi_split('tube_h,4,0,4,8*tube_h,0,0,4,8*tube_v,0,4,8,4*tube_v,0,4,4,4|tube_h,4,0,4,4|fill,4,4,4,4*tube_v,4,4,4,4|tube_h,0,0,4,4|fill,0,4,4,4#tube_v,0,0,8,4|block,0,4,8,4*fill,4,0,4,4|tube_h,4,4,4,4|tube_v,0,0,4,4|block,0,4,4,4*fill,0,0,4,4|tube_h,0,4,4,4|tube_v,4,0,4,4|block,4,4,4,4', 4)
                        

--[[
    mask_keys_table = {
                       {{{'tube_h',4,0,4,8}},                                       -- end l      -----
                        {{'tube_h',0,0,4,8}},                                       -- end r           |
                        {{'tube_v',0,4,8,4}},                                       -- top hat         |--mset: block
                        {{'tube_v',0,4,4,4},{'tube_h',4,0,4,4},{'fill',4,4,4,4}},   -- corner u-l      |
                        {{'tube_v',4,4,4,4},{'tube_h',0,0,4,4},{'fill',0,4,4,4}}},  -- corner u-r -----
                       {{{'tube_v',0,0,8,4},{'block',0,4,8,4}},                                     -- bottom hat -----
                        {{'fill',4,0,4,4},{'tube_h',4,4,4,4},{'tube_v',0,0,4,4},{'block',0,4,4,4}}, -- corner d-l      |--mset: blank
                        {{'fill',0,0,4,4},{'tube_h',0,4,4,4},{'tube_v',4,0,4,4},{'block',4,4,4,4}}},-- corner d-r -----
                        }

]]--
                    --key,x,y,width,height


    --[[Tile sigs gives bitfields corresponding to position of nearby tiles from the same tileset/packet.
    Position corresponds to sprite drawn.
    If field match can't be found in tile sigs, tile pass checks mask_sigs_table. Subtable corresponds to
    sprite actually drawn with mset: sub 1 draws block, sub 2 draws blank with appropriate flags.
    Position in subtable then determines masks to draw using sspr, with ref to mask_keys_table.]]--

        
    l_sig = 0b0001
    r_sig = 0b0010
    u_sig = 0b0100
    d_sig = 0b1000

    shape_funcs = {l=line, d=dot,mm=setup_map_mover,wp=setup_waypoint,tv=setup_trig_volume}

    level_transition = true
    current_level = 1

	proto_map_object = {
		ent_type='map_object', genre='',
		celx=0, cely=0, width=1, height=1,
		flip_h=false, flip_v=false, frame=0,
		object_id=0, state_table={static}}

    proto_map_object = {
		ent_type='map_object', genre='',
		celx=0, cely=0, celoffx=0, celoffy=0,
        height=1, width=1,
        flip=false, frame = 1,
		object_id=0}

    foreground_entities = {}
    midground_entities = {}
    background_entities = {}
    entities_tables = {back=background_entities,mid=midground_entities,fore=foreground_entities}

    mask_table = {back={},mid={},fore={}}
    object_count = 0

    map_anim_count = 0

    palt(0, false)
    palt(14, true)

    pseudo_table = split('2,19,15,9,10,13,6,5,18,20,1,4,3,17,8,16,7,12,11,14')
    pseudo_tracker = 0

    map_ref_x = 0
    map_ref_y = 0

    mousex = 0
    mousey = 0
    mcelx = 0
    mcely = 0
    mouse_held = false
    

    --background_shape_set = multi_split("d,l,s1,9,5,1|d,l,s1,9,6,1|l,l,s1,11,4,1|l,l,s1,12,7,1|l,d,s1,6,10,1|l,d,s1,21,10,1|l,l,s1,20,12,5|l,l,s1,20,26,5|l,d,s1,7,17,3|l,d,s1,18,17,3|d,d,s1,11,22,3|d,l,s1,12,20,3",2)
    background_shape_set = {{},{}}
    midground_shape_set = {{},{}}
    foreground_shape_set = {{},{}}

    grounds_list = {back=background_shape_set,mid=midground_shape_set,fore=foreground_shape_set}
    grounds_strings = {'back','mid','fore'}

    reps_list = {}
    for r = 1,50 do add(reps_list,r) end

    map_mover_funcs = {'static','moving_map_object_loop','moving_map_object_stop'}

    map_obj_genres = {'map_mover','waypoint','trig_volume','trig_switch','pickup','decoration'}

    map_ent_codes = {map_mover='mm',waypoint='wp',trig_volume='tv',trig_switch='ts',pickup='pk',decoration='dc',
                    static='st',moving_map_object_loop='mml',moving_map_object_stop='mms',
                    waterfall='wfl',heart='hrt'}

    for k,v in pairs(map_ent_codes) do      -- make codes bi-directional
        map_ent_codes[v] = k
    end

    map_ent_setup_funcs = {mm=setup_map_mover,wp=setup_waypoint,tv=setup_trig_volume,ts=setup_trig_switch,
                            pk=setup_pickup,dc=setup_decoration}        -- COMPLETE
    

    map_obj_sprites = {map_mover={64,68,69,76},   
                            trig_volume={0},
                            trig_switch={0},
                            pickup={0},
                            decoration={0},
                            waypoint={0}}


    map_obj_draw_funcs = {waypoint=draw_map_object,
                            map_mover=draw_map_object,
                            trig_volume=draw_map_object,
                            trig_switch=draw_map_object,
                            pickup=draw_map_object,
                            decoration=draw_map_object}


    proto_menu = {mousex=0,mousey=0,ground={1,grounds_strings}}

    proto_tile_menu = {shape={1,shape_keys},
                            tile={1,packet_keys},
                            dir={1,dirs},
                            reps={1,reps_list}}

    proto_map_obj_menu = {genre={1,map_obj_genres},
                            dir={1,dirs},
                            sprite={1,map_obj_sprites}}

    proto_view_delete_menu = {ground={1,grounds_strings},
                                shape={1,{0}}}      -- This is a dummy list for when there are no shapes added yet; create_sub_menu_object checks and creates the list of shapes

    sub_menu_keys = {'tiles','map_objs','view_delete'}

    sub_menus = {tiles={main=proto_tile_menu,key='tile'},
                    map_objs={main=proto_map_obj_menu,key='genre'},
                    view_delete={main=proto_view_delete_menu,key='shape'}}

    pickup_types = {'heart'}
    decoration_types = {'waterfall'}

    menu_specifics = {map_mover={sprite={1,map_obj_sprites.map_mover},width={1,reps_list},height={1,reps_list},move_func={1,map_mover_funcs}},    -- <--It's silly, but this references reps_list to preserve the schema
                            trig_volume={sprite={1,map_obj_sprites.trig_volume},pass_func={1,map_mover_funcs},width={1,reps_list},height={1,reps_list}},    -- params for specific ent_type looped through when adding to menu object
                            trig_switch={sprite={1,map_obj_sprites.trig_switch},pass_func={1,map_mover_funcs}},     -- format = table with index and ref table
                            pickup={sprite={1,map_obj_sprites.pickup},type={1,pickup_types}},
                            decoration={sprite={1,map_obj_sprites.decoration},type={1,decoration_types}},
                            waypoint={sprite={1,map_obj_sprites.waypoint}}}


    menu = 1
    menu_select = 1
    shape_obj_switch = 1        -- switch to determine which list we're working in: tile shapes (1) or map objects (2)

    order_list = {'shape','genre','dir','tile','mousex','mousey','celx','cely',
                    'width','height','type','sprite',
                    'pass_func','move_func','ground','reps'}  -- order list allows looping through menus and string output in correct order

    menu_items = create_menu_object()
    set_cursor_sprite()
    menu_keys = {}
    menu_hide = false

end

function draw_map_object(object)        -- temp function to draw map_objs
    spr(0,map_ref_x+(object.celx*8),map_ref_y+(object.cely*8))
end

function create_menu_object()   -- create_menu_object draws from proto_menu, goes to create_sub_menu_object to compose menu for specific insert type.

    local sub_menu_obj = create_sub_menu_object(sub_menus[sub_menu_keys[menu]])    -- Pass the sub-menu corresponding to menu_keys at index == menu (variable, num)
    local menu_obj = create_instance(proto_menu, sub_menu_obj)
    return menu_obj
end

function create_sub_menu_object(sub_menu)       -- Parameter is an item in sub_menus

    
    local subtype = selected(sub_menu.main[sub_menu.key])       -- .main gives the category, e.g.: tiles, map_objs; .key gives the specific entry,
    local s_m_obj = create_instance({},sub_menu.main)           --  e.g.: map_mover. Important for map_objs that require different fields.

    if is_in(subtype, menu_specifics) then  -- Find the type of insert, loop through to see what specific menu options it needs
        s_m_obj = create_instance(s_m_obj, menu_specifics[subtype])
    end

    if menu == 3 then
        local _ground = grounds_list[selected(s_m_obj.ground)][shape_obj_switch]
        if (#_ground > 0) s_m_obj.shape={1,_ground}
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
    if table[key] != nil then
        return true
    else
        for i = 1,#table do
            if (table[i] == key) return true
        end
        return false
    end
end


function selected(table)
    return table[2][table[1]]
end

function multi_split(target,layers)

    if (layers == 0) return target
    local dividers = {',','|','*','#','$'}
    local meta_t = split(target,dividers[layers])
    
    local table_out = {}

    for s in all(meta_t) do
        local spl = multi_split(s,layers-1)
        if (spl != '') add(table_out, spl)
    end

    return table_out

end

function is_table(target)
    if (tostr(target) == '[table]') return true
    return false
end

function set_cursor_sprite()
    if is_in('tile',menu_items) then
        local key = selected(menu_items.tile)
        cursor_sprite = tile_packets[key][1]
    elseif is_in('genre',menu_items) then
        local key = selected(menu_items.genre)
        menu_items['sprite'] = menu_specifics[key]['sprite']
        cursor_sprite = selected(menu_items.sprite)
    end
end

function get_index(table, key)
    local i = 0
    for k,v in pairs(table) do
        i += 1
        if (k == key) return i
    end
end

function concat(tables_in)
    local table_out = {}
    for t in all(tables_in) do
        for i in all(t) do
            add(table_out,i)
        end
    end
    return table_out
end