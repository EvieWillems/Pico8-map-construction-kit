-- Tab 5: setup data, multi-split

function setup_data()


    packet_keys = {'s1','s2','s3','bl'}

    shape_keys = {'l','d'}

    dirs = {'l','r','u','d'}

    stone1 = split'76,77,78,92,93,94,95,77,79'
    stone2 = {}
    for s2 = 1,9 do add(stone2,68) end
    stone3 = split'64,65,66,67,80,81,82,83,79'
    tblank = {}
    for b = 1,9 do add(tblank,0) end
    tile_packets = {s1=stone1, s2=stone2, s3=stone3, bl=tblank}




    packet_mask_data={s1={block={96,32},tube_h={112,40},tube_v={120,40},fill={104,32}},
                        s2={block={32,32},tube_h={32,32},tube_v={32,32},fill={32,32}},
                        s3={block={0,32},tube_h={8,40},tube_v={16,40},fill={24,40}},
                        bl={block={120,32},tube_h={120,32},tube_v={120,32},fill={120,32}}}   -- block, tube-h, tube-v, fill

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

    shape_funcs = {l=line, d=dot}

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

    mask_table = {back={},mid={},fore={}}
    object_count = 0

    map_anim_count = 0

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
    mouse_held = false

    --background_shape_set = multi_split("d,l,s1,9,5,1|d,l,s1,9,6,1|l,l,s1,11,4,1|l,l,s1,12,7,1|l,d,s1,6,10,1|l,d,s1,21,10,1|l,l,s1,20,12,5|l,l,s1,20,26,5|l,d,s1,7,17,3|l,d,s1,18,17,3|d,d,s1,11,22,3|d,l,s1,12,20,3",2)
    background_shape_set = {}
    midground_shape_set = {}
    foreground_shape_set = {}

    grounds_list = {back=background_shape_set,mid=midground_shape_set,fore=foreground_shape_set}
    grounds_strings = {'back','mid','fore'}

    reps_list = {}
    for r = 1,50 do add(reps_list,r) end

    menu = 1
    menu_select = 1
    menu_items = {{0,grounds_strings},{1,shape_keys},{1,packet_keys},{1,dirs},{1,reps_list}}
    map_obj_menu = {{0,grounds_strings},{1,map_obj_types},{1,map_obj_genres},{1,dirs},{1,reps_list}}
    
    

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