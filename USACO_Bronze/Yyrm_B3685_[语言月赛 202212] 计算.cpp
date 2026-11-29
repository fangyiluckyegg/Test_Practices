
#include <iostream>
using namespace std;

int main() {
    int num;
    cin >> num;
    int a = num / 100; //百位
    int b = (num / 10) % 10; //十位 
    int c = num % 10; //个位
    int sum = a + b + c;
    cout << sum << endl;
    cout << sum * sum << endl; 
    cout << sum * sum * sum << endl;
    return 0;
}
