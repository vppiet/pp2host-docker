target "pp2host" {
  args = {
    "USER_NAME" = "pp2host"
  }
  dockerfile = "Dockerfile"
  tags = ["vppiet/pp2host:2.0.5-2025.4.1"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
