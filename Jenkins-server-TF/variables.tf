variable "vpc-name" {}
variable "igw-name" {}
variable "rt-name" {}
variable "subnet-name" {}
variable "sg-name" {}
variable "instance-name" {}
variable "key-name" {}
variable "iam-role" {}

variable "instance-type" {
  description = "t3.medium = max autorisé dans le sandbox. Si t3.large est permis : -var instance-type=t3.large"
  default     = "t3.medium"
}
