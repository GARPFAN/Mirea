using HorizonSideFix

struct HorizonAngle
    side::NTuple{2,HorizonSide}
    function HorizonAngle(side)
        @assert side in ((Nord,Ost),(Nord,West),(Sud,Ost),(Sud,West))
        return new(side)
    end
end

left_side(side::HorizonSide) = HorizonSide((Int(side) + 1) % 4)
right_side(side::HorizonSide) = HorizonSide((Int(side) + 3) % 4)

function try_move!(robot, side::HorizonSide)
    if !isborder(robot, side)
        move!(robot, side)
        return true
    end
    return false
end

function try_move!(robot, direct::HorizonAngle)
    if try_move!(robot, direct.side[1])
        if try_move!(robot, direct.side[2])
            return true
        else
            try_move!(robot, inverse_side(direct.side[1]))
        end
    end
    return false
end

function moven!(robot, side::HorizonSide, steps::Int)
    for _ in 1:steps
        move!(robot, side)
    end
end

function move_obhod!(robot, side::HorizonSide)
    offset = 0
    if !try_move!(robot, side)
        while isborder(robot, side)
            if isborder(robot, side) && isborder(robot, left_side(side))
                moven!(robot, right_side(side), offset)
                return false
            end
            move!(robot, left_side(side))
            offset += 1
        end
        move!(robot, side)
        moven!(robot, right_side(side), offset)
    end
    return true
end

function move_obhod!(robot, angle::HorizonAngle)
    # Пытаемся сделать шаг по первому направлению с обходом
    if move_obhod!(robot, angle.side[1])
        # Если получилось, пытаемся сделать шаг по второму направлению с обходом
        if move_obhod!(robot, angle.side[2])
            return true
        else
            # Если второе не получилось, откатываем первое с обходом
            move_obhod!(robot, inverse_side(angle.side[1]))
        end
    end
    return false
end

inverse_side(side::HorizonSide) = HorizonSide((Int(side) + 2) % 4)
inverse_angle(a::HorizonAngle) = HorizonAngle((inverse_side(a.side[1]), inverse_side(a.side[2])))

HorizonSideFix.move!(robot, a::HorizonAngle) = (move!(robot, a.side[1]); move!(robot, a.side[2]))

HorizonSideFix.isborder(robot, a::HorizonAngle) = isborder(robot, a.side[1]) || isborder(robot, a.side[2])

move_back!(robot, side::HorizonSide) = move!(robot, inverse_side(side))
move_back!(robot, a::HorizonAngle) = (move!(robot, inverse_side(a.side[2])); move!(robot, inverse_side(a.side[1])))


function trace_ray!(robot, side; putmarks::Bool)
    steps = 0
    if side isa HorizonSide
        while move_obhod!(robot, side)
            putmarks && putmarker!(robot)
            steps += 1
        end
        # Возврат для HorizonSide через move_obhod! с обратным направлением
        for _ in 1:steps
            move_obhod!(robot, inverse_side(side))
        end
    elseif side isa HorizonAngle
        # Для диагоналей используем move_obhod! с обходом препятствий
        while move_obhod!(robot, side)
            putmarks && putmarker!(robot)
            steps += 1
        end
        # Возврат для HorizonAngle через move_obhod! с обратным направлением
        inverse_ang = inverse_angle(side)
        for _ in 1:steps
            move_obhod!(robot, inverse_ang)
        end
    end
    return steps
end


function trace_kross!(robot, ray_directs::Tuple; putmarks::Bool=true)
    steps = 0
    for direct in ray_directs
        steps += trace_ray!(robot, direct; putmarks=putmarks)
    end
    return steps
end

# Частные случаи через обобщённую функцию
mark_cross!(robot) = trace_kross!(robot, (Nord, Sud, West, Ost); putmarks=true)
mark_x_cross!(robot) = trace_kross!(
    robot,
    (HorizonAngle((Nord,Ost)),
     HorizonAngle((Nord,West)),
     HorizonAngle((Sud,Ost)), 
     HorizonAngle((Sud,West)));
    putmarks=true
)
mark_star_cross!(robot) = trace_kross!(
    robot,
    (Nord, Sud, West, Ost,
     HorizonAngle((Nord,Ost)),
     HorizonAngle((Nord,West)),
     HorizonAngle((Sud,Ost)), 
     HorizonAngle((Sud,West)));
    putmarks=true
)


# r=Robot("32.sit",animate=true)
#mark_cross!(r)
#mark_star_cross!(r)
#steps=mark_x_cross!(r)
#print("steps: $steps")