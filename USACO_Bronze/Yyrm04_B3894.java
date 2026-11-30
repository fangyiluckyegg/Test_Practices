/* 
题目描述:
Aya 的学校组织了一场春游，春游的目的地是滨江森林公园。由于路途遥远，他们的行程会经过高速和地面道路。
学校所承包的大巴，在高速上是以a千米/小时的速度匀速行驶，高速上一共行驶了b小时；在地面上是以c千米/小时的速度匀速行驶，
地面上一共行驶了 d 小时。
Aya 想知道以下两个问题的答案：
学校到滨江森林公园的路程有多长？
这辆大巴在旅途中的平均速度是多少？
输入格式
输入一行，四个实数 a,b,c,d。
输出格式
输出两行两个实数，均保留到小数点后一位。
第一行一个实数，表示学校到滨江森林公园的路程有多长。
第二行一个实数，表示这辆大巴在旅途中的平均速度是多少。
只要你的答案与标准答案的差距不超过 0.1，就被判作正确回答。
*/

//Java版本
import java.util.Scanner;
//作用：引入输入输出流库
public class Yyrm04_B3894 {
    //文件名编写标准：Java类名必须和文件名一致-Yyrm_B3894.java）
    public static void main(String args[]) {
        Scanner cin = new Scanner(System.in);
        //输入输出类标准写法：Scanner num = new Scanner(System.in);
        double a = cin.nextDouble();
        double b = cin.nextDouble();
        double c = cin.nextDouble();
        double d = cin.nextDouble();
        //作用：读取一个浮点数，自动跳过空格、回车、Tab，返回 double 值  
        double lc_jl = a * b + c * d;
        double averageSpeed = lc_jl / (b + d);
        System.out.printf("%.1f\n", lc_jl);
        //作用：输出总路程，%.1f保留一位小数，\n换行
        System.out.printf("%.1f\n", averageSpeed);

        cin.close();
        //作用：关闭 Scanner，释放输入资源
    }
    
}



/*Python版本
a, b, c, d = map(float, input().split())
#作用：读取一行输入，按空格分割，转成四个实数，分别赋值给a、b、c、d
#- `input()`：读取一行键盘输入（读到回车为止）
#- `.split()`：把这一行字符串，按空格切开，得到字符串列表
#- `map(float, ...)`：把列表里每一个字符串转成浮点数
#- `a, b, c, d = ...`：解包，依次放进变量 a、b、c、d 
lc_jl = a * b + c * d
averageSpeed = lc_jl / (b + d)
print("%.1f" % lc_jl)
print("%.1f" % averageSpeed)
*/


/*C++版本
#include <iostream>
//作用：引入输入输出流库
using namespace std;
//作用：使用标准命名空间，避免每次使用 cout、cin 时都要加 std::

int main() {
    double a, b, c, d;
    //作用：定义四个 double 类型的变量 a、b、c、d
    cin >> a >> b >> c >> d;
    //作用：读取四个实数，自动跳过空格、回车、Tab，返回 double 值
    double lc_jl = a * b + c * d;
    double averageSpeed = lc_jl / (b + d);
    printf("%.1f\n", lc_jl);
    printf("%.1f\n", averageSpeed);
    return 0;   
}
*/

/*
#C++是编译型语言，不是解释型Python/Java不一样：
- Python：解释器直接读 `.py` 源码，逐行解释执行，**不需要先打包成独立 exe**
- Java：`javac` 先编译成 `.class`（字节码），再由 JVM 跑 class，不是直接给操作系统跑
- C++：**源码不能直接给 CPU 执行**，必须经过：
`cpp源码 → 编译（翻译成汇编→机器码）→ 链接 → 可执行文件`
*/