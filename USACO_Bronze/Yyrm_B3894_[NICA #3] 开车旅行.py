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