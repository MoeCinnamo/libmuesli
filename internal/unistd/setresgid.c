#define _GNU_SOURCE
#include <unistd.h>
#include "syscall/syscall.h"
#include "core/libc.h"

int setresgid(gid_t rgid, gid_t egid, gid_t sgid)
{
	return __setxid(SYS_setresgid, rgid, egid, sgid);
}
