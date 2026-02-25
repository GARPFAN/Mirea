"""include <math.h>
include <iostream>
"""

class Complex
{
private:
    double real;
    double image;
public:
// конструктор complex x
    Complex() {real = 0; image = 0;}
    Complex(double r, double im) {real = r; image = im;}
    Complex(double r) {real = r; image = 0;}

    void print()
    {
        if (image == 0)
        {
            cout <<real<<"+"<<image;
        }
    }

//бинарные операции
    Complex operator+(Complex z) //особое название
    {
        Complex result;
        result.real = real + z.real;
        result.image = image + z.image;
        return result;
    }
    Complex operator+(double d)
    {
        Complex result;
        result.real = real + d;
        result.image = image;
        return result;
    }

    friend Complex operator+(double d, Complex x);

//унарные операции
    Complex operator-()
    {
        Complex result;
        result.image = -image;
        result.real = -real;
        return result;
    }

    Complex operator-(Complex z)
    {
        Complex result;
        result.real = real - z.real;
        result.image = image - z.image;
        return result;
    }

    Complex operator+()
    {
        Complex result;
        result.image = image;
        result.real = real;
        return result;
    }

    bool operator==(Complex z)
    {
        if (fabs(real - z.real) <0.01 && fabs(image - z.image)<0.01)
            return true;
        return false;
    }

    bool operator==(double d)
    {
        if (fabs(real - d) <0.01 && fabs(image)<0.01)
            return true;
        return false;
    }

// геттеры и сеттеры
    double getreal() {return real;}
    double getimage() {return image;}

    void setreal(double value) {real = value;}
    void setimage(double value) {image = value;}

    double module() {return sqrt(real*real + image*image);}

};

Complex operator+(double d, Complex z)
{
    Complex result;
    result.real = d + z.real;
    result.image = z.image;
    return result
}

Complex operator-(double d, Complex z)
{
    Complex result;
    result.setreal(d + z.getreal())
    result.setimage(z.getimage())
    return result
}

int main()
{
    z = Complex(1, 1)
    print(z)
}