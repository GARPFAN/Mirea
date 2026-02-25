using HorizonSideFix
import HorizonSideFix: temperature
include("pr31.jl")
include("biblio.jl")

mutable struct RobotState
    robot
    x::Int
    y::Int
end

RobotState(robot) = RobotState(robot, 0, 0)

function try_move!(state::RobotState, side::HorizonSide)
    if try_move!(state.robot, side)
        if side == Nord
            state.y += 1
        elseif side == Sud
            state.y -= 1
        elseif side == Ost
            state.x += 1
        elseif side == West
            state.x -= 1
        end
        return true
    end
    return false
end

HorizonSideFix.isborder(state::RobotState, side::HorizonSide) = isborder(state.robot, side)
HorizonSideFix.putmarker!(state::RobotState) = putmarker!(state.robot)
HorizonSideFix.ismarker(state::RobotState) = ismarker(state.robot)
HorizonSideFix.temperature(state::RobotState) = temperature(state.robot)

function go_to_southwest!(robot)
    while try_move!(robot, West)
    end
    while try_move!(robot, Sud)
    end
end

function go_to_start!(robot, start_x, start_y)
    go_to_southwest!(robot)
    for _ in 1:start_x
        try_move!(robot, Ost)
    end
    for _ in 1:start_y
        try_move!(robot, Nord)
    end
end


function trace_all!(robot, action!::Function)
    start_x = 0
    start_y = 0
    while try_move!(robot, West)
        start_x += 1
    end
    while try_move!(robot, Sud)
        start_y += 1
    end
    
    direction = Ost
    
    while true
        action!(robot)
        moved = false
        while try_move!(robot, direction)
            action!(robot)
            moved = true
        end
        if !moved && isborder(robot, direction)
            break
        end
        if !try_move!(robot, Nord)
            break
        end
        direction = inverse_side(direction)
    end
    go_to_start!(robot, start_x, start_y)
end

function trace_all!(state::RobotState, action!::Function)
    start_x = 0
    start_y = 0
    while try_move!(state, West)
        start_x += 1
    end
    while try_move!(state, Sud)
        start_y += 1
    end

    direction = Ost

    while true
        action!(state)
        moved = false
        while try_move!(state, direction)
            action!(state)
            moved = true
        end

        if !moved && isborder(state, direction)
            break
        end

        if !try_move!(state, Nord)
            break
        end
        direction = inverse_side(direction)
    end
    go_to_start!(state, start_x, start_y)
end

# 2.1. Расстановка маркеров на всем поле
function mark_all!(robot)
    trace_all!(robot, r -> putmarker!(r))
end

# 2.2. Расстановка маркеров в шахматном порядке
function mark_chess!(robot)
    state = RobotState(robot)
    
    function mark_chess_cell(s::RobotState)
        if (s.x + s.y) % 2 == 0
            putmarker!(s)
        end
    end
    
    trace_all!(state, mark_chess_cell)
    putmarker!(state)
end

# 2.3. Максимальная температура клеток поля
function max_temperature(robot)
    state = RobotState(robot)
    max_temp = Ref(-Inf)
    
    function update_max(s::RobotState)
        temp = temperature(s)
        if temp > max_temp[]
            max_temp[] = temp
        end
    end
    
    trace_all!(state, update_max)
    return max_temp[]
end

# 2.4. Средняя температура клеток с маркерами
function average_temperature_markers(robot)
    state = RobotState(robot)
    total_temp = Ref(0.0)
    count = Ref(0)
    
    function update_average(s::RobotState)
        if ismarker(s)
            total_temp[] += temperature(s)
            count[] += 1
        end
    end
    
    trace_all!(state, update_average)
    
    return count[] > 0 ? total_temp[] / count[] : 0.0
end

# 2.5. Расстановка маркеров в шахматном порядке клетками N × N
function mark_chess_NxN!(robot, N::Int)
    state = RobotState(robot)
    
    function mark_chess_block(s::RobotState)
        x_mod = mod(s.x, 2N)
        y_mod = mod(s.y, 2N)
        if (x_mod < N && y_mod < N) || (x_mod >= N && y_mod >= N)
            putmarker!(s)
        end
    end
    
    trace_all!(state, mark_chess_block)
    # trace_all! уже возвращает робота в исходное положение (0,0)
end
# Функция-пустышка, которая ничего не делает
function skip(r)
    # ничего не делаем
end

r = Robot("no_bord.sit", animate=true)
#mark_all!(r)
#mark_chess!(r)
#max_temperature(r)
#average_temperature_markers(r)
mark_chess_NxN!(r, 3)
