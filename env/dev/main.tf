module "network" {
  source      = "../../modules/network"
  project     = var.project
  cidr        = var.cidr
  public_sub  = var.public_sub
  private_sub = var.private_sub

}
module "web" {
  source             = "../../modules/web"
  vpc_id             = module.network.vpc_id
  project            = var.project
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  image_id           = var.image_id
  instance_type      = var.instance_type
  user_data          = file("${path.module}/user_data.sh")
}
