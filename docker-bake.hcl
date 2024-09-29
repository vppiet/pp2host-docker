target "pp2host" {
  args = {
    "USER_NAME" = "pp2host"
  }
  dockerfile = "Dockerfile"
  tags = ["vppiet/pp2host:latest"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
