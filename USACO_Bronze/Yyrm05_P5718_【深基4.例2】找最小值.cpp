//C++版本
#include <iostream>
//作用：引入输入输出流库
using namespace std;
//作用：使用标准命名空间，避免每次使用 cout、cin 时都要加 std::
int main() {
    int n;
    cin >> n;
    //作用：读取一个整数，表示数字个数
    int min_val;
    cin >> min_val;
    //作用：读取第一个整数，作为初始最小值
    for (int i = 1; i < n; i++) {
    //作用：循环从1到n-1，读取剩余的n-1个整数
        int a;
        cin >> a;
        //作用：读取一个整数
        if (a < min_val) {
            //作用：如果当前读取的整数a小于min_val，则更新min_val为a
            min_val = a;
        }
    }
    cout << min_val << endl;
    //作用：输出最小值min_val
    return 0;
    //作用:放在 `int main()` 的最后一行：告诉操作系统：程序正常结束，没有出错
}