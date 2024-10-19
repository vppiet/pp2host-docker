target "pp2host" {
  args = {
    "USER_NAME" = "pp2host"
  }
  dockerfile = "Dockerfile"
  tags = ["vppiet/pp2host:1.9.3-2024.10.1"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
