#!/bin/sh
podman build --tag chunying/gnome -f Dockerfile \
	--build-arg _UID=$(id -u) \
	--build-arg _GID=$(id -g) \
	.
