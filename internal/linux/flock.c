#include <sys/file.h>
#include "syscall/syscall.h"

int flock(int fd, int op)
{
	return syscall(SYS_flock, fd, op);
}
