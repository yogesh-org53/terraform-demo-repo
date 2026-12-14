variable "project" {
  type = string
}
variable "cidr" {
  type = string
}
variable "public_sub" {
  type = map(string)
}
variable "private_sub" {
  type = map(string)
}
variable "image_id" {
  type = string
}
variable "instance_type" {
  type = string
}
