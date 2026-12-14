variable "project" {
    description = "Project Name"
    type = string
}
variable "vpc_id" {
    type = string
}
variable "public_subnet_ids" {
    type = list(string)
}
variable "private_subnet_ids" {
    type = list(string)
}
variable "image_id" {
    type = string
}
variable "instance_type" {
    type = string
}
variable "user_data" {
    description = "User data script content (plain text, module handles base64)"
    type =string
    default = null
}

