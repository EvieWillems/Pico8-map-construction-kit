-- Tab 4: Draw funcs

function draw_mask(mask)

    if mask_hide == false then
        spr(mask[2],mask[3]+devcamx,mask[4]+devcamy,1,1)                        -- moving this to draw_mask(), implementing by-object draw funcs
        spr(mask[1],mask[3]+devcamx,mask[4]+devcamy,1,1,mask[5],mask[6])
        print('mask-hide = off',0,56)
    end

end