# Resilient & Secure AWS 3-Tier Infrastructure

Production-style AWS 3-tier infrastructure with high availability, automated scaling and recovery, layered security, observability, and policy-enforced CI/CD using Terraform and GitHub Actions.

## Business Problem

A growing company depends on its website to attract customers and receive inquiries. Increasing demand, unexpected service disruptions, limited operational visibility, and inefficient infrastructure management threaten its ability to operate reliably.

The company needs secure, scalable, and resilient infrastructure that provides greater operational visibility and enables efficient, controlled infrastructure changes without excessive cost or operational overhead.

### Solution

A production-oriented AWS 3-tier architecture with private application and database tiers, multi-AZ availability, automated elastic scaling and failure recovery, layered security, and centralized observability.

Infrastructure provisioning and delivery are automated through Terraform and GitHub Actions. Identity and access controls restrict deployment to a policy-enforced pipeline, ensuring strict deployment compliance with established engineering and security standards.

Infrastructure is organized into independent lifecycle boundaries to protect persistent resources and support repeatable, maintainable deployments.

---

## Architecture

![Resilient Application Infrastructure Architecture](assets/architecture.svg)

*Route 53 directs users to an HTTPS Application Load Balancer protected by AWS WAF. The load balancer distributes requests across EC2 instances in private subnets spanning two Availability Zones, backed by a private RDS MySQL database. Auto Scaling maintains application capacity, CloudWatch provides monitoring and alerts, and Terraform with GitHub Actions manages infrastructure provisioning and delivery.*

Detailed architectural decisions and considerations are documented in [DECISIONS.md](DECISIONS.md).

<details>
<summary><h3> Technologies & Services</h3></summary>

- **Amazon VPC** — Provides isolated public, application, and database subnets across two Availability Zones.
- **Amazon Route 53** — Routes the application's domain to the public-facing load balancer.
- **VPC Flow Logs** — Captures accepted and rejected network traffic to support connectivity troubleshooting and security investigations.
- **Regional NAT Gateway** — Provides highly available outbound internet connectivity with AWS-managed AZ coverage.
- **Application Load Balancer (ALB)** — Distributes HTTPS requests across healthy application instances and monitors their health.
- **Amazon EC2 & Auto Scaling** — Hosts the application, automatically replaces unhealthy instances, and adjusts capacity based on demand.
- **Amazon RDS MySQL** — Stores application data in private database subnets, with Multi-AZ failover support.
- **AWS IAM & Security Groups** — Restrict service permissions and control network access between infrastructure tiers.
- **AWS WAF** — Protects the application through managed security rules and request rate limiting.
- **AWS Certificate Manager (ACM)** — Provides the TLS certificate used for HTTPS connections.
- **AWS Secrets Manager** — Securely stores and provides database credentials to authorized workloads.
- **AWS Systems Manager** — Enables private instance administration and centralized monitoring configuration.
- **Amazon CloudWatch** — Collects application logs and infrastructure metrics, monitors system health, and triggers operational alarms.
- **Amazon SNS** — Delivers notifications when monitored conditions require attention.
- **Amazon S3** — Stores encrypted, versioned Terraform state with state locking.
- **Terraform** — Defines and provisions the infrastructure as code, supporting configurable deployments and reproducible rebuilds.
- **TFLint & Trivy** — Enforce established Terraform quality and security standards through linting, misconfiguration scanning, and secret detection.
- **Open Policy Agent (OPA) & Conftest** — Enforce custom infrastructure governance policies defined in Rego (policy-as-code).
- **GitHub Actions & AWS OIDC** — Automates infrastructure checks, planning, and controlled deployments using temporary AWS credentials.

</details>

---

## Constraints, Controls & Governance

**Application availability must not depend on individual servers or manual recovery.**

Individual server failures and fluctuating demand should not compromise service availability. Load balancing and Auto Scaling distribute traffic, adjust capacity, and replace unhealthy instances across Availability Zones, while RDS Multi-AZ provides database failover capability.

**System behavior must be observable and operational failures actionable.**

Effective troubleshooting requires visibility across application, infrastructure, and network behavior. CloudWatch and VPC Flow Logs provide centralized observability, while automated alarms and SNS notifications enable proactive detection and response.

**Infrastructure and sensitive data must be protected by layered security.**

No single security boundary adequately protects an application. Network segmentation, restrictive security groups, least-privilege IAM, and managed secrets limit exposure and access. Session Manager enables private administration, while HTTPS and AWS WAF protect public application traffic.

**Infrastructure changes must comply with established governance standards.**

Governance standards provide limited assurance if their enforcement can be bypassed. Identity and access controls restrict deployments to a pipeline that enforces engineering and security standards through automated validation, security scanning, and policy-as-code. Reviewable plans and deployment approvals maintain oversight, while OIDC eliminates long-lived deployment credentials.

**Infrastructure must be reproducible without compromising persistent resources.**

Rebuilding environments should not require manual reconstruction or jeopardize essential dependencies. Independent Terraform lifecycle boundaries support repeatable, cost-efficient deployments, while protected remote state and lifecycle policies safeguard persistent resources.

---
<!--
## Results & Validation

---

## Troubleshooting

---

## Step-by-step Deployment 

---

## Teardown

---

## Key Lessons

---
-->
## Let's Connect
<!--markdownlint-disable-->
**David Rodriguez | Cloud With David**

[Portfolio](https://cloudwithdavid.com/#contact) | [LinkedIn](https://www.linkedin.com/in/cloudwithdavid/)
