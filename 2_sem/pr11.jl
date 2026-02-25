#I(b,k,p): b^k * p = а^n = const - инвариант цикла
function fast_step(a, n)
    b = a
    k = n
    p = 1
    while k>0
        if k%2 != 0
            k = k - 1
            p = p * b
        else
            b = b * b
            k = div(k, 2)
        end
    end
    return p
end
println(fast_step(4, 3))

#(a^y)*(z^t) = c = const - инвариант цикла
function fast_log(x, a, eps)
    y = 0
    z = x
    t = 1
    while abs(t) > eps || z <= 1/a || z >= a
        if z >= a
            z = z / a
            y = y + t
        elseif z <= 1/a
            z = z * a
            y = y - t
        else
            z = z * z
            t = t / 2
        end
    end
    return y
end
print(fast_log(2, 4, 0.0001))

#нахождение n-го члена последовательности фибоначи формулой Бине. Корень не сделан через fast_ste[]
function Bine_formule(n)
    k = 5 ^ 0.5
    return round(abs(fast_step((1 + k)/2, n) - fast_step((1 - k)/2, n))/k)
end

for i in range(1, 100)
    println(Bine_formule(i), " ", i)
end
#нахождение n-го члена последовательности фибоначи через возведение матрицы ((1, 1), (1, 0))