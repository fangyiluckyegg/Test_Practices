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