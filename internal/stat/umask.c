#include <sys/stat.h>
#include "syscall/syscall.h"

mode_t umask(mode_t mode)
{
	return syscall(SYS_umask, mode);
}
