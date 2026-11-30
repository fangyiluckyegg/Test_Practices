/*
# P5718 【深基4.例2】找最小值
## 题目描述
给出n和n个整数a_i，求这n个整数中最小值是什么。
## 输入格式
第一行输入一个正整数n，表示数字个数。
第二行输入n个非负整数，表示a_1,a_2....a_n，以空格隔开。
## 输出格式
输出一个非负整数，表示这n个非负整数中的最小值。

## 输入输出样例 #1
### 输入 #1
```
5
5 7 4 2 6
```
### 输出 #1
```
2
```
## 说明/提示
数据保证，$n\le100$ 且 $0\le a_i \le 1000$。 
*/

//Java版本
import java.util.Scanner;
//作用：引入输入输出流库
public class Yyrm05_P5718 {
//文件名编写标准：Java类名必须和文件名一致-Yyrm_P5718.java）
    public static void main(String[] args) {
    //主函数编写标准：public static void main(String args[])
        Scanner x_sc = new Scanner(System.in);
        //输入输出类标准写法：Scanner sc = new Scanner(System.in);
        int n = x_sc.nextInt();
        //作用：读取一个整数，自动跳过空格、回车、Tab，返回 int 值
        int min = x_sc.nextInt();
        //作用：读取第一个整数，作为初始最小值
        for (int i = 1; i < n; i++) {
        //作用：循环从1到n-1，读取剩余的n-1个整数
            int a = x_sc.nextInt();
            //作用：读取一个整数，自动跳过空格、回车、Tab，返回 int 值
            if (a < min) {
            //作用：如果当前读取的整数a小于min，则更新min为a
                min = a;
            }
        }
        System.out.println(min);
        //作用：输出最小值min
        x_sc.close();
        //作用：关闭 Scanner，释放输入资源
    }
}

//Python版本
/*
n = int(input())
#作用：读取一个整数，表示数字个数
min_val = int(input())
#作用：读取第一个整数，作为初始最小值
for i in range(1, n): 
#作用：循环从1到n-1，读取剩余的n-1个整数
    a = int(input()) 
    #作用：读取一个整数
    if a < min_val:
    #作用：如果当前读取的整数a小于min_val，则更新min_val为a
        min_val = a
print(min_val)
#作用：输出最小值min_val
*/

//C++版本
/* 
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
*/

/*
# C++是编译型语言，不是解释型Python/Java不一样：
- Python：解释器直接读 `.py` 源码，逐行解释执行，**不需要先打包成独立 exe**
- Java：`javac` 先编译成 `.class`（字节码），再由 JVM 跑 class，不是直接给操作系统跑
- C++：**源码不能直接给 CPU 执行**，必须经过：cpp源码 → 编译（翻译成汇编→机器码）→ 链接 → 可执行文件`
*/