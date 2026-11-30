
#include <iostream>
using namespace std;
int main() {
    int y, m;
    cin >> y >> m;
    int m_days;
    if (m == 2) {
        if ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)) {
            m_days = 29;
        } else {
            m_days = 28;
        }
    } else if (m == 4 || m == 6 || m == 9 || m == 11) {
        m_days = 30;
    } else {
        m_days = 31;
    }
    cout << m_days << endl;
    return 0;
}

