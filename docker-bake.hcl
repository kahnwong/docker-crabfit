# Override with the NEXT_PUBLIC_API_URL environment variable when building.
variable "NEXT_PUBLIC_API_URL" {
  default = "http://localhost:3000"
}

group "default" {
  targets = ["backend", "frontend"]
}

target "backend" {
  context    = "./backend"
  dockerfile = "Dockerfile"
  contexts = {
    upstream = "https://github.com/GRA0007/crab.fit.git#628f9eefc300bf1ed3d6cc3323332c2ed9b8a350:api"
  }
  tags = ["backend"]
}

target "frontend" {
  context    = "./frontend"
  dockerfile = "Dockerfile"
  contexts = {
    upstream = "https://github.com/GRA0007/crab.fit.git#628f9eefc300bf1ed3d6cc3323332c2ed9b8a350:frontend"
  }
  tags = ["frontend"]

  args = {
    NEXT_PUBLIC_API_URL = NEXT_PUBLIC_API_URL
  }
}
