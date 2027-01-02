#define _GNU_SOURCE
#include <unistd.h>
#include "thread/pthread_impl.h"

pid_t gettid(void)
{
	return __pthread_self()->tid;
}
