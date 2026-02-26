terraform {
  required_version = ">= 1.5.0"
}

resource "null_resource" "test" {
  triggers = {
    hello = "world"
  }
}

output "ok" {
  value = "it ran"
}
