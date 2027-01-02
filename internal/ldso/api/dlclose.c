#include <dlfcn.h>
#include "ldso/dynlink.h"

int dlclose(void *p)
{
	return __dl_invalid_handle(p);
}
