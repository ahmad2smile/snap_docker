docker build -t docker-snap .

docker run --rm --name docker-snap --privileged --security-opt apparmor=unconfined -v /sys/fs/cgroup:/sys/fs/cgroup:rw -v /sys/kernel/security:/sys/kernel/security --cgroupns=host docker-snap
