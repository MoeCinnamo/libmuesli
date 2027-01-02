#include <unistd.h>
#include "core/libc.h"
#include "syscall/syscall.h"

int setegid(gid_t egid)
{
	return __setxid(SYS_setresgid, -1, egid, -1);
}
