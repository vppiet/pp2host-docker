target "pp2host" {
  context = "pp2host"
  dockerfile = "Dockerfile.pp2host"
  tags = ["vppiet/pp2host:latest"]
  platforms = ["linux/arm64"]
}