#include <iostream>
using namespace std;

int main() {
    double a, b, c, d;
    cin >> a >> b >> c >> d;
    double lc_jl = a * b + c * d;
    double averageSpeed = lc_jl / (b + d);
    printf("%.1f\n", lc_jl);
    printf("%.1f\n", averageSpeed);
    return 0;   
}