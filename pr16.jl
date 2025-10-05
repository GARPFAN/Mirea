using HorizonSideFix
function task6()
    r  = Robot("16.sit",animate = true)
    function paintAll(r)
        if !ismarker(r)
            putmarker!(r)
        end
        for dir in 0:3
            side = HorizonSide(dir)
            if !isborder(r, side)
                move!(r, side)
                if !ismarker(r)
                    paintAll(r)
                end
                back = HorizonSide(mod(dir+2, 4))
                move!(r, back)
            end
        end
    end
    paintAll(r)
end
task6()