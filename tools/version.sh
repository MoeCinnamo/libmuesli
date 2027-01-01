#!/bin/sh

if test -d .git ; then
if type git >/dev/null 2>&1 ; then
if git describe --exact-match --tags --match 'v[0-9]*' >/dev/null 2>&1 ; then
git describe --exact-match --tags --match 'v[0-9]*' 2>/dev/null \
| sed 's/^v//'
else
version=$(git describe --tags --match 'v[0-9]*' 2>/dev/null) || version=
if test -n "$version" ; then
printf '%s\n' "$version" | sed -e 's/^v//' -e 's/-/-git-/'
else
cat VERSION
fi
fi
fi
else
cat VERSION
fi
