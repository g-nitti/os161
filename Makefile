TOOLCHAIN_IMAGE ?= os161-toolchain
TOOLCHAIN_BUILD_DIR ?= hack/toolchain
KERNEL_BUILD_DIR ?= hack/kernel
CONF ?= DUMBVM

SRC_DIR ?= $(CURDIR)/src
ROOT_DIR ?= $(CURDIR)/.os161/root

HOST_UID := $(shell id -u)
HOST_GID := $(shell id -g)
DOCKER_FLAGS ?= --rm -it

DOCKER_RUN = docker run $(DOCKER_FLAGS) \
	--user $(HOST_UID):$(HOST_GID) \
	-e HOME=/tmp \
	-v "$(SRC_DIR):/work/src" \
	-v "$(ROOT_DIR):/work/root" \
	-w /work \
	$(TOOLCHAIN_IMAGE) bash -lc

.PHONY: help toolchain shell root disks userland config kernel build run debug debug-sim gdb clean-root clean-kernel

help:
	@printf "%s\n" \
		"OS/161 Docker workflow" \
		"" \
		"Targets:" \
		"  toolchain     Build the Docker image containing the OS/161 toolchain" \
		"  shell         Open a shell in the toolchain container" \
		"  root          Prepare the local OS/161 root directory and disk images" \
		"  userland      Build and install OS/161 userland into ROOT_DIR" \
		"  kernel        Configure, build, and install the kernel selected by CONF" \
		"  build         Build userland and kernel" \
		"  run           Run the installed kernel with sys161" \
		"  run-debug	 Run sys161 waiting for GDB" \
		"  debug         Attach mips-harvard-os161-gdb" \
		"" \
		"Variables:" \
		"  CONF=$(CONF)" \
		"  TOOLCHAIN_IMAGE=$(TOOLCHAIN_IMAGE)" \
		"  ROOT_DIR=$(ROOT_DIR)"

toolchain:
	docker build -t "$(TOOLCHAIN_IMAGE)" -f "$(TOOLCHAIN_BUILD_DIR)/Dockerfile" toolchain

shell: root
	$(DOCKER_RUN) 'exec bash'

root:
	mkdir -p "$(ROOT_DIR)"
	$(DOCKER_RUN) 'set -e; \
		cp -n /usr/local/os161/share/examples/sys161/sys161.conf.sample /work/root/sys161.conf; \
		test -f /work/root/LHD0.img || disk161 create /work/root/LHD0.img 5M; \
		test -f /work/root/LHD1.img || disk161 create /work/root/LHD1.img 5M'

disks: root

userland: root
	$(DOCKER_RUN) 'set -e; \
		cd /work/src; \
		./configure --ostree=/work/root; \
		bmake -j"$$(nproc)"; \
		bmake install'

config:
	$(DOCKER_RUN) 'set -e; \
		cd /work/src/kern/conf; \
		./config "$(CONF)"'

kernel: config
	$(DOCKER_RUN) 'set -e; \
		cd /work/src/kern/compile/"$(CONF)"; \
		bmake depend; \
		bmake -j"$$(nproc)"; \
		bmake install'

build: userland kernel

run: root
	$(DOCKER_RUN) 'set -e; cd /work/root; sys161 kernel'

run-debug: root
	$(DOCKER_RUN) 'set -e; cd /work/root; trap "rm -rf .sockets" EXIT; rm -rf .sockets; sys161 -w kernel'

debug: root
	$(DOCKER_RUN) 'set -e; mips-harvard-os161-gdb ./root/kernel -ex "dir src/kern/compile/$(CONF)" -ex "target remote unix:root/.sockets/gdb"'

clean-root:
	rm -rf "$(ROOT_DIR)"

clean-kernel:
	$(DOCKER_RUN) 'set -e; rm -rf /work/src/kern/compile/"$(CONF)"'
