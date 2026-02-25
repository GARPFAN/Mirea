using HorizonSideFix
r=Robot("27.sit", animate=true)
include("biblio.jl")
function spiral_ninja(r)
    n=1
    side=Sud
    while true
        for j in 0:1
            for i in 1:n
                move_ninja!(r,side)
                if ismarker(r)
                    return false
                end
            end
            side=left(side)
        end
        n+=1
    end
end
spiral_ninja(r)

        