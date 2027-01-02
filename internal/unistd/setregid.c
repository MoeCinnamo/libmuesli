#include <unistd.h>
#include "syscall/syscall.h"
#include "core/libc.h"

int setregid(gid_t rgid, gid_t egid)
{
	return __setxid(SYS_setregid, rgid, egid, 0);
}
