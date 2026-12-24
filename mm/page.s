/*
 *  linux/mm/page.s
 *
 *  (C) 1991  Linus Torvalds
 */

/*
 * page.s contains the low-level page-exception code.
 * the real work is done in mm.c
 */

.globl _page_fault

//页异常中断
_page_fault:
	xchgl %eax,(%esp) //esp存放着硬件压入的错误码，与eax交换
	pushl %ecx
	pushl %edx
	push %ds
	push %es
	push %fs
	movl $0x10,%edx //进入内核态
	mov %dx,%ds
	mov %dx,%es
	mov %dx,%fs
	movl %cr2,%edx //cr2：异常线性地址
	pushl %edx
	pushl %eax
	testl $1,%eax
	jne 1f
	call _do_no_page //处理缺页中断
	jmp 2f
1:	call _do_wp_page //处理写保护异常，写时拷贝
2:	addl $8,%esp	 // 恢复现场
	pop %fs
	pop %es
	pop %ds
	popl %edx
	popl %ecx
	popl %eax
	iret
