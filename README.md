# Forgejo Hub

[![Deploy Forgejo](https://github.com/mohesham88/forgejo-hub/actions/workflows/deploy-forgejo.yml/badge.svg)](https://github.com/mohesham88/forgejo-hub/actions/workflows/deploy-forgejo.yml)

**Making Forgejo cloud-ready on AWS.**

Forgejo Hub is an infrastructure and operations project for running
[Forgejo](https://forgejo.org/), the self-hosted Git collaboration platform, on
AWS.

The goal is to make a Forgejo deployment reproducible and operable in the
cloud, with an affordable staging environment for development and a more
resilient production design.

<img width="2506" height="2600" alt="Forgejo Hub architecture" src="https://github.com/user-attachments/assets/b84bc858-0dc0-4a8a-b5d0-1ecd1fbd6abe" />

## Environments

The repository defines two isolated Terraform environments:

| Environment    | Purpose                                                    |
| -------------- | ---------------------------------------------------------- |
| **Staging**    | Active environment for development and verification.       |
| **Production** | Higher-resilience target for a production Forgejo service. |

Both environments have their own VPC, EKS cluster, database, EFS filesystem,
S3 bucket, and IAM roles in the Terraform configuration. Production's
infrastructure is intentionally more resilient—and more expensive—than
staging. Avoid applying production Terraform or running its deployment until
you intend to operate and pay for that environment.

## Architecture and AWS services

Forgejo runs as a workload in EKS. Its repository data is mounted from EFS at
`/data`; Git LFS objects use S3; application metadata is stored in PostgreSQL.
EKS worker nodes use EBS for their operating system and container storage, not
as Forgejo's repository volume.

The table gives the current project-wide deployment status. Staging is the
environment I currently operate; production describes the more resilient
Terraform design and is not part of my current cost-conscious staging routine.

| AWS service                       | How Forgejo Hub uses it                                                                                                           | Current deployment status                                                                                                                              |
| --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Amazon VPC**                    | Isolated public/private subnets, routing, internet gateway, and NAT gateway for cluster networking and outbound access.           | Staging VPC is deployed. Production VPC is defined in Terraform but is not currently operated.                                                         |
| **Amazon EKS**                    | Runs the Kubernetes control plane and Forgejo workload; worker nodes run in private subnets.                                      | Staging cluster is deployed and Forgejo is running. Production cluster is defined in Terraform; deployment is manual.                                  |
| **Amazon EC2 / EBS**              | EC2 instances provide EKS worker nodes; EBS provides node operating-system and container-runtime storage.                         | Deployed for staging nodes. Production node groups are defined in Terraform.                                                                           |
| **Amazon EFS**                    | Persistent shared storage for Forgejo repository/application files, mounted into the pod at `/data`.                              | Staging EFS is deployed and mounted (One Zone). Production Regional EFS and automatic backups are defined in Terraform.                                |
| **Amazon S3**                     | Stores Forgejo Git LFS objects. Buckets use encryption, versioning, and restricted public access.                                 | Staging bucket is deployed and used. Production bucket is defined in Terraform.                                                                        |
| **Amazon RDS for PostgreSQL**     | Stores Forgejo application metadata; Forgejo connects with a dedicated PostgreSQL application role.                               | Staging database is deployed (single-AZ). Production Multi-AZ, longer backups, and deletion protection are defined in Terraform.                       |
| **AWS Secrets Manager**           | Stores database credentials synchronized into Kubernetes for Forgejo and the database bootstrap job.                              | Used by staging. Production secrets are defined in Terraform.                                                                                          |
| **AWS IAM / OIDC**                | Provides short-lived AWS credentials to GitHub Actions and workload roles to Kubernetes service accounts.                         | Staging roles are configured and used. Production roles are defined for its manual deployment path.                                                    |
| **Elastic Load Balancing**        | Exposes Forgejo's HTTP service publicly; SSH remains cluster-internal.                                                            | Staging ELB is deployed and serving Forgejo. Production ELB will be created when Forgejo is deployed there.                                            |
| **Amazon CloudFront**             | Planned edge endpoint for HTTPS and caching static Forgejo `/assets/*` files; dynamic and authenticated requests remain uncached. | Terraform is configured, but AWS account verification currently blocks distribution creation. Custom-domain setup is also pending domain registration. |
| **Amazon Route 53**               | Will host DNS records for a stable Forgejo domain.                                                                                | Not deployed; waiting for domain registration/selection.                                                                                               |
| **AWS Certificate Manager (ACM)** | Will provide a TLS certificate for the custom CloudFront domain (CloudFront certificates must be requested in `us-east-1`).       | Not deployed; waiting for a domain.                                                                                                                    |

> **Temporary access:** The custom domain is not configured yet. Until it is available, access the staging Forgejo instance over HTTP through the staging load balancer: [http://afdae971a8dcd4b439e0ae1edc6a4868-1838948721.eu-north-1.elb.amazonaws.com:3000/](http://afdae971a8dcd4b439e0ae1edc6a4868-1838948721.eu-north-1.elb.amazonaws.com:3000/)
