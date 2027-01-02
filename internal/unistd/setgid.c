#include <unistd.h>
#include "syscall/syscall.h"
#include "core/libc.h"

int setgid(gid_t gid)
{
	return __setxid(SYS_setgid, gid, 0, 0);
}
