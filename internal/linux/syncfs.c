#define _GNU_SOURCE
#include <unistd.h>
#include "syscall/syscall.h"

int syncfs(int fd)
{
	return syscall(SYS_syncfs, fd);
}
