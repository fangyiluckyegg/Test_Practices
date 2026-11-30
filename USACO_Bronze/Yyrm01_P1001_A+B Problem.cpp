//C++版本
#include <iostream>
//作用：引入输入输出流库
using namespace std;
//作用：使用标准命名空间，避免每次使用 cout、cin 时都要加 std::

int main() {
    int a, b;
    cin >> a >> b;
    cout << a + b << endl;
    return 0;
    //作用:放在 `int main()` 的最后一行：告诉操作系统：程序正常结束，没有出错
}
