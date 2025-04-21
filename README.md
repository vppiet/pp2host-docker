# pp2host-docker

Container for Pro Pilkki 2

## Supported Architectures

- linux/amd64
- linux/arm64

### ARM64 Compatibility

Since Pro Pilkki 2 does not have an ARM 64-bit binary, 32-bit binary is used
instead. Verify that your ARM processor supports 32-bit instruction set.
The 32-bit binary uses a deprecated CP15 barrier instruction, which might be
aggressively logged by the kernel in *dmesg* as following:

`"pp2host" (1463538) uses deprecated CP15 Barrier instruction at 0x14e2c4`

You can try to execute this instruction natively by configuring the execution
as root user: `echo 2 > /proc/sys/abi/cp15_barrier`
([Linux kernel documentation](https://docs.kernel.org/arch/arm64/legacy_instructions.html)).
After the change, verify that the server behaves accordingly.

## Deployment

Use the included [Docker compose configuration](docker-compose.yaml)
for an easy deployment.

Setting PID to 1 is required in order to handle the communication between
Docker daemon and the game server process properly
(Docker documentation: [docker run --init](https://docs.docker.com/reference/cli/docker/container/run/#init)
and [Docker Compose](https://docs.docker.com/reference/compose-file/services/#init)).

## Server Configuration

During first creation, container will overwrite following configuration values
in *pp2host.conf*:

- `ADMIN_PASSWORD`
- `GAME_PASSWORD`
- `HELLO`
- `HOST_PASSWORD`

When using Docker volumes, configuration files need to be modified
in a container, which can be a bit unergonomic. To help this, a text editor
can be installed in the container or the volume can be mounted
into a separate container having a text editing feature.
