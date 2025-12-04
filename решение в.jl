using HorizonSideRobots

struct Coords
    x::Int
    y::Int
end

function move(coords::Coords, side::HorizonSide)::Coords
    x, y = coords.x, coords.y
    if side == Ost
        x += 1
    elseif side == West
        x -= 1
    elseif side == Nord
        y += 1
    elseif side == Sud
        y -= 1
    end
    return Coords(x,y)
end

mutable struct RobotCoords
    robot::Robot
    coords::Coords
end

function HorizonSideRobots.move!(robot::RobotCoords, side)
    move!(robot.robot, side)
    robot.coords = move(robot.coords, side)
end

HorizonSideRobots.isborder(robot::RobotCoords, side) = isborder(robot.robot, side)
HorizonSideRobots.putmarker!(robot::RobotCoords) = putmarker!(robot.robot)
get_coords(robot::RobotCoords) = robot.coords

struct ChessRobot{N}
    robot::RobotCoords
end

function ChessRobot{N}(robot::Robot) where N
    return ChessRobot{N}(RobotCoords(robot, Coords(0,0)))
end

HorizonSideRobots.move!(robot::ChessRobot, side) = move!(robot.robot, side)
HorizonSideRobots.isborder(robot::ChessRobot, side) = isborder(robot.robot, side)

function HorizonSideRobots.putmarker!(robot::ChessRobot{N}) where N
    coords = get_coords(robot.robot)
    x, y = coords.x, coords.y
    x_mod = mod(x, 2N)
    y_mod = mod(y, 2N)
    if (x_mod < N && y_mod < N) || (x_mod >= N && y_mod >= N)
        putmarker!(robot.robot)
    end
end

function inverse_side(side::HorizonSide)
    return HorizonSide((Int(side) + 2) % 4)
end

function move_to_border(robot, side)
    steps = 0
    while !isborder(robot, side)
        move!(robot, side)
        steps += 1
    end
    return steps
end

function mark_to_border(robot, side)
    steps = 0
    while !isborder(robot, side)
        move!(robot, side)
        putmarker!(robot)
        steps += 1
    end
    return steps
end

function move_to_left_down(robot)
    x = move_to_border(robot, West)
    y = move_to_border(robot, Sud)
    return x, y
end

function move_steps(robot, side, steps)
    for i in 1:steps
        move!(robot, side)
    end
end 

function move_back(robot, x, y)
    move_steps(robot, Ost, x)
    move_steps(robot, Nord, y)
end

function mark_all(robot)
    x, y = move_to_left_down(robot)
    side = Ost
    putmarker!(robot)
    
    while true
        mark_to_border(robot, side)
        if isborder(robot, Nord)
            break
        end
        move!(robot, Nord)
        putmarker!(robot) 
        side = inverse_side(side)
    end
    
    move_to_left_down(robot)
    move_back(robot, x, y)
end

chess_robot = ChessRobot{3}(r)
#mark_all(chess_robot)
#mark_all(r)