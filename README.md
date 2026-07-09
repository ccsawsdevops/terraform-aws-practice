# Terraform AWS Infrastructure

Reusable Terraform modules for provisioning AWS infrastructure, with remote state management using S3 and DynamoDB locking.

## Architecture
terraform apply
↓
modules/network    ← VPC, Subnet, IGW, Route Table, Security Group
modules/ec2        ← EC2 Instance (t2.micro, Amazon Linux)
↓
Remote State → S3 bucket (encrypted + versioned)
State Locking → DynamoDB table
## Modules

### network module
Provisions the full networking stack:
| Resource | Description |
|----------|-------------|
| aws_vpc | Virtual Private Cloud with custom CIDR |
| aws_subnet | Public subnet with auto-assign public IP |
| aws_internet_gateway | Internet access for public subnet |
| aws_route_table | Routes traffic to internet gateway |
| aws_security_group | Allows HTTP (80) and SSH (22) inbound |

### ec2 module
Provisions the compute layer:
| Resource | Description |
|----------|-------------|
| aws_instance | t2.micro EC2 with Apache web server |

## Remote State

State is stored remotely in AWS S3 with the following configuration:
- **Bucket:** versioning enabled, AES256 encryption
- **Key path:** `dev/terraform.tfstate`
- **Locking:** DynamoDB table prevents concurrent applies

```hcl
backend "s3" {
  bucket         = "terraform-state-ccsawsdevops-2026"
  key            = "dev/terraform.tfstate"
  region         = "us-east-1"
  dynamodb_table = "terraform-state-lock"
  encrypt        = true
}
```

## Module Composition

Modules are composed through outputs/inputs:
```hcl
module "ec2" {
  subnet_id         = module.network.subnet_id
  security_group_id = module.network.security_group_id
}
```

## Repository Structure

├── main.tf              # Root module - calls network and ec2 modules
├── variables.tf         # Input variables
├── outputs.tf           # Output values (VPC ID, EC2 IP, app URL)
├── terraform.tfvars     # Environment-specific values (gitignored)
└── modules/
├── network/
│   ├── main.tf      # VPC, subnet, IGW, route table, security group
│   ├── variables.tf # Network input variables
│   └── outputs.tf   # VPC ID, subnet ID, security group ID
└── ec2/
├── main.tf      # EC2 instance with user data
├── variables.tf # EC2 input variables
└── outputs.tf   # Instance ID, public IP, public DNS


## Usage

```bash
# Initialize with remote backend
terraform init

# Preview changes
terraform plan

# Apply infrastructure
terraform apply

# Destroy when done
terraform destroy
```

## Key Learnings

- Built reusable modules that can be called with different variables per environment
- Configured remote state in S3 with versioning and encryption
- Implemented DynamoDB state locking to prevent concurrent apply conflicts
- Fixed git history to remove accidentally committed .terraform binaries
- Used outputs to compose modules — network outputs feed into EC2 inputs
