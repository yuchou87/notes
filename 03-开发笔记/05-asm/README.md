# 汇编语言

## 示例

### 代码

```c
#include <stdio.h>
#include <stdlib.h>
int main()
{
  printf("Hello, world!\n");
  exit(0);
}
```

### 编译

```bash
# 直接编译成目标程序
> gcc -o hello hello.c

# 生成汇编语言代码
> gcc -S hello.c

# 生成调试可执行程序
> gcc -gstabs -o hello hello.c
```

### 汇编器(as)

```bash
> as -o hello.o hello.s
```

### 连接器(ld)

```bash
> ld -o hello hello.o
```

### 调试(gdb)

```bash
# 生成调试目标程序
> gcc -gstabs -o hello hello.c
> gdb hello
Reading symbols from hello...
(gdb) list
1       #include <stdio.h>
2       #include <stdlib.h>
3       int main()
4       {
5         printf("Hello, world!\n");
6         exit(0);
7       }
(gdb) break main
Breakpoint 1 at 0x1169: file hello.c, line 4.
(gdb) run
Starting program: /home/yuchou/study/c/hello 

Breakpoint 1, main () at hello.c:4
4       {
(gdb) next
5         printf("Hello, world!\n");
(gdb) next
Hello, world!
6         exit(0);
(gdb) quit
```

### 分析程序指令(objdump)

```bash
> gcc -c hello.c
# 反汇编目标程序执行部分内容
> objdump -d hello.o
# 反汇编目标程序所有内容
> objdump -D hello.o
```

### hello.s

```asm
        .file   "hello.c"
        .text
        .section        .rodata
.LC0:
        .string "Hello, world!"
        .text
        .globl  main
        .type   main, @function
main:
.LFB6:
        .cfi_startproc
        endbr64
        pushq   %rbp
        .cfi_def_cfa_offset 16
        .cfi_offset 6, -16
        movq    %rsp, %rbp
        .cfi_def_cfa_register 6
        leaq    .LC0(%rip), %rdi
        call    puts@PLT
        movl    $0, %edi
        call    exit@PLT
        .cfi_endproc
.LFE6:
        .size   main, .-main
        .ident  "GCC: (Ubuntu 9.4.0-1ubuntu1~20.04.1) 9.4.0"
        .section        .note.GNU-stack,"",@progbits
        .section        .note.gnu.property,"a"
        .align 8
        .long    1f - 0f
        .long    4f - 1f
        .long    5
0:
        .string  "GNU"
1:
        .align 8
        .long    0xc0000002
        .long    3f - 2f
2:
        .long    0x3
3:
        .align 8
4:
```
