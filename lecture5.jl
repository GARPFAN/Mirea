using HorizonSideFix

struct pathelem
    side::HorizonSide
    num_steps::Int64
end
path_elem = pathelem(Sud,5)
path_elem.num_steps # это 5

# 1й вариант
struct HorizonAngle
    side::NTuple(2,HorizonSide)
    function HorizonAngle(side)
        @assert side in ((Nord,Ost),(Nord,West),(Sud,Ost),(Sud,West)) #проверка
        return new(side) #встроенная функция, которая создаёт объект, только для внутреннего конструкта
    end
end
side = HorizonAngle((Nord,Ost))

#2й вариант
struct HorizonAngle2
    side::NTuple(2,HorizonSide)
end
function HorizonAngle2(side1,side2)
    @assert (side1,side2) in ((Nord,Ost),(Nord,West),(Sud,Ost),(Sud,West)) #проверка
    return HorizonSide((side1,side2))
end
side = HorizonAngle((Nord,Ost))

#решение шахмат через конструкт
struct ChessRobot
    robot::Robot
    flag::Bool
end
function HorizonSideRobots.move!(robot::ChessRobot,side)
    move!(robot.robot,side)
    robot.flag = !robot.flag
end
function HorizonSideRobots.putmarker!(robot::ChessRobot,side)
    if robot.flag
        putmarker!(robot.robot)
    end
end
HorizonSideRobots.putmarker!(robot::ChessRobot) = putmarker!(robot.robot)
HorizonSideRobots.isborder(robot::ChessRobot,side) = isborder(robot.robot,side)
HorizonSideRobots.ismarker(robot::ChessRobot) = ismarker(robot.robot)
HorizonSideRobots.temperature(robot::ChessRobot) = temperature(robot.robot)

function mark_all!(robot)
    side=Ost
    mark_all!(robot,side)
    while !isborder(robot,Nord)
        move!(robot,Nord)
        side=inverse(side)
        mark_all!(robot,side)
    end
end
function mark_all!(robot,side)
    putmarker!(robot)
    while !isborder(robot,side)
        move!(robot,side)
        putmarker!(robot)
    end
end
r=Robot("16.sit",animate=true)
r1=ChessRobot(r,true) #как задать?
mark_all!(r1) #не сработало

#другой конструкт, считает кол-во маркеров на поле
mutable struct ContMarkersRobot
    robot::Robot
    num_markers::Int
end
function HorizonSideRobots.move!(robot::ContMarkersRobot,side)
    move!(robot.robot,side)
    ismarker(robot.robot) && robot.num_markers +=1
end
function HorizonSideRobots.putmarker!(robot::ContMarkersRobot,side)
    if robot.flag
        putmarker!(robot.robot)
    end
end
HorizonSideRobots.putmarker!(robot::ContMarkersRobot) = putmarker!(robot.robot)
HorizonSideRobots.isborder(robot::ContMarkersRobot,side) = isborder(robot.robot,side)
HorizonSideRobots.ismarker(robot::ContMarkersRobot) = ismarker(robot.robot)
HorizonSideRobots.temperature(robot::ContMarkersRobot) = temperature(robot.robot)

function mark_all!(robot)
    side=Ost
    mark_all!(robot,side)
    while !isborder(robot,Nord)
        move!(robot,Nord)
        side=inverse(side)
        mark_all!(robot,side)
    end
end
function mark_all!(robot,side)
    putmarker!(robot)
    while !isborder(robot,side)
        move!(robot,side)
        putmarker!(robot)
    end
end