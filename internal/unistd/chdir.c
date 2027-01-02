#include <unistd.h>
#include "syscall/syscall.h"

int chdir(const char *path)
{
	return syscall(SYS_chdir, path);
}
