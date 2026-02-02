# Storage module - S3 data lake and IAM roles (us-east-1)
module "storage" {
  source = "./modules/storage"

  project_name           = var.project_name
  environment            = var.environment
  backend_bucket_name    = var.backend_bucket_name
  backend_dynamodb_table = var.backend_dynamodb_table
  data_lake_bucket_name  = var.data_lake_bucket_name
  enable_versioning      = var.enable_s3_versioning
  enable_encryption      = var.enable_s3_encryption
  s3_encryption_key_id   = var.s3_encryption_key_id
}

# Networking module - us-east-1
module "networking_us_east" {
  source = "./modules/networking"

  providers = {
    aws = aws
  }

  project_name        = var.project_name
  environment         = var.environment
  region              = var.regions["us_east"]
  vpc_cidr            = var.vpc_cidrs["us_east"]
  public_subnet_cidr  = var.public_subnet_cidrs["us_east"]
  availability_zone   = null
}

# Networking module - eu-west-1
module "networking_eu_west" {
  source = "./modules/networking"

  providers = {
    aws = aws.eu_west
  }

  project_name        = var.project_name
  environment         = var.environment
  region              = var.regions["eu_west"]
  vpc_cidr            = var.vpc_cidrs["eu_west"]
  public_subnet_cidr  = var.public_subnet_cidrs["eu_west"]
  availability_zone   = null
}

# Networking module - ap-southeast-1
module "networking_ap_southeast" {
  source = "./modules/networking"

  providers = {
    aws = aws.ap_southeast
  }

  project_name        = var.project_name
  environment         = var.environment
  region              = var.regions["ap_southeast"]
  vpc_cidr            = var.vpc_cidrs["ap_southeast"]
  public_subnet_cidr  = var.public_subnet_cidrs["ap_southeast"]
  availability_zone   = null
}

# Compute module - us-east-1
module "compute_us_east" {
  source = "./modules/compute"

  providers = {
    aws = aws
  }

  project_name          = var.project_name
  environment           = var.environment
  region                = var.regions["us_east"]
  instance_type         = var.instance_type
  subnet_id             = module.networking_us_east.public_subnet_id
  security_group_id     = module.networking_us_east.security_group_id
  iam_role_name         = module.storage.ec2_iam_role_name
  data_lake_bucket_name = module.storage.data_lake_bucket_name
  gaming_endpoints      = var.gaming_endpoints
  check_interval        = var.check_interval
  ssh_key_name          = var.ssh_key_name
}

# Compute module - eu-west-1
module "compute_eu_west" {
  source = "./modules/compute"

  providers = {
    aws = aws.eu_west
  }

  project_name          = var.project_name
  environment           = var.environment
  region                = var.regions["eu_west"]
  instance_type         = var.instance_type
  subnet_id             = module.networking_eu_west.public_subnet_id
  security_group_id     = module.networking_eu_west.security_group_id
  iam_role_name         = module.storage.ec2_iam_role_name
  data_lake_bucket_name = module.storage.data_lake_bucket_name
  gaming_endpoints      = var.gaming_endpoints
  check_interval        = var.check_interval
  ssh_key_name          = var.ssh_key_name
}

# Compute module - ap-southeast-1
module "compute_ap_southeast" {
  source = "./modules/compute"

  providers = {
    aws = aws.ap_southeast
  }

  project_name          = var.project_name
  environment           = var.environment
  region                = var.regions["ap_southeast"]
  instance_type         = var.instance_type
  subnet_id             = module.networking_ap_southeast.public_subnet_id
  security_group_id     = module.networking_ap_southeast.security_group_id
  iam_role_name         = module.storage.ec2_iam_role_name
  data_lake_bucket_name = module.storage.data_lake_bucket_name
  gaming_endpoints      = var.gaming_endpoints
  check_interval        = var.check_interval
  ssh_key_name          = var.ssh_key_name
}
