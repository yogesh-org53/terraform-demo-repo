variable "project" {
  type    = string
  default = "task"
}
variable "cidr" {
  description = "VPC CIDR"
  type        = string
}
variable "public_sub" {
  description = "List of Public subnet CIDR"
  type        = map(string)
}
variable "private_sub" {
  description = "List of Private subnet CIDR"
  type        = map(string)
}