# StartupCo IAM Security (AWS + Terraform)

Securing a startup's AWS account: locking down the root user, building least-privilege IAM groups, enforcing MFA and a strong password policy, then recreating the whole setup as Terraform code.

## The Problem
StartupCo, a fitness app, embraced their cloud environment without the forethought of securing it. The early excitement and rush of building the platform left their cloud infrastructure compromised. Currently the entire staff of 10 uses the "root" account to access its cloud services, and they have shared these credentials via a chat. It's fair to say that this compromises the cloud account, services, financials and, possibly the worst part, the entire application the company is built on. This situation needs immediate attention. Priorities are to amend access for the root account and create AWS IAM users for all employees using the "least privilege" principle. Account security is also a priority, so I'll be implementing Multi-Factor Authentication (MFA) and a strong password policy.

![Before: StartupCo's compromised infrastructure](images/before-architecture.png)

## What I Built
Redesigning StartupCo's IAM structure starts with two factors: least privilege and security. I created user groups for 4 departments: Operations, Finance, Developers and Data_Analyst. Each employee was then created as an IAM user and added to their corresponding user group. To secure their access to AWS services, limited-access policies were attached to each group.

### Group Policies

| Group | Users | Policies |
|---|---|---|
| Operations | buzz.lightyear, woody.pride | AmazonEC2FullAccess, AmazonRDSFullAccess, AmazonSSMFullAccess, CloudWatchFullAccessV2, RequireMFA |
| Data_Analyst | belle.french, ariel.triton, mulan.fa | AmazonRDSReadOnlyAccess, AmazonS3ReadOnlyAccess, RequireMFA |
| Developers | mickey.mouse, donald.duck, goofy.goof, minnie.mouse | AmazonEC2FullAccess, AmazonS3FullAccess, CloudWatchLogsReadOnlyAccess, RequireMFA |
| Finance | scrooge.mcduck | Billing, ReadOnlyAccess, RequireMFA |

MFA is required for every user through the RequireMFA policy. Until a user sets up MFA, everything else is blocked. Ensuring employees authenticate their access adds to company-wide security. I also implemented a password policy that requires 12 characters with uppercase, lowercase, numbers and symbols, and a 90-day expiry. Users can't reuse their last 5 passwords. Finally, the CTO holds the root password and MFA in a password manager.

![After: secured IAM structure](images/after-architecture.png)

## Unique Decisions

**MFA enforced at the group level, not per user.** I attached the RequireMFA policy to each user group instead of to individual IAM users. Any new hire added to a group inherits the MFA requirement automatically, so as StartupCo grows from 10 to 100+ employees, nobody can be missed during onboarding. If the rule ever changes, one update to the policy applies to every user at once.

**Separate member account inside my organization.** Because StartupCo is a fictitious company with no AWS account of its own, I created it as a member account under my AWS Organization, with my personal account as the management account above it. This gave me isolation: StartupCo's users, policies and root stay separate from my personal account, and the account can be closed cleanly when the project ends. In the real world, I wouldn't set it up this way, because my management account would be responsible for StartupCo's bill. Instead, StartupCo would own its AWS account, and I would access it through a cross-account role.

## What Broke

**Wrong policies picked.** In an effort to create an environment that follows the "least privilege" principle, I initially chose policies that were too broad or not matched to each group's role. I researched AWS policy documentation and compared each policy to the group's role. I removed CloudWatch Events and replaced it with CloudWatch Logs. I also replaced RDSData with RDS. Finally, Ops started too broad: I had given this group AdministratorAccess. I reworked it into specific policies for EC2, RDS, SSM and CloudWatch. Being specific is more responsible than offering full access. With AdministratorAccess, Ops could also change IAM permissions and billing, including their own access, which is a risk the role doesn't require.

## The Result

Least privilege and security enhancements accomplished. The root account is no longer the daily access account. It's reserved for its original high-level functions, like full account management and billing control. Root access is now limited to the CTO, who stores the root password and MFA in a password manager.

Employees now each have their own IAM user account and are assigned to user groups by function. Those groups follow the "least privilege" principle, limiting access to only what each role needs. Redesigning IAM this way provides security, financial responsibility and architectural best practices. Without these changes, StartupCo could have destroyed itself before it had a chance to flourish.

The setup today: 10 users, 4 groups, 1 root holder, 0 root access keys, and MFA required for 100% of users.

## Consultative Approach: Terraform

StartupCo has 10 employees today, but that may change. Growth means more employees, accounts and resources. The challenge with infrastructure created manually in the console is the time it takes and the high likelihood of human error. So, as added value for my client, I created a Terraform infrastructure-as-code (IaC) template for StartupCo. It contains the same resources they have today, with room to expand as the business grows. Terraform created 35 resources in about 2 seconds, compared to the hours it took me to build them manually. The template is reusable: there are no account IDs in the code, and it connects through a CLI profile. This was not part of the original project; I wanted to give the founders a next step as they grow.

Security is designed into the template. A .gitignore keeps state files and secrets out of GitHub. `terraform plan` previews every change before it is applied. And no passwords exist in the code; users receive them through onboarding.

Adaptability is built in. Whether StartupCo hires 1 or 100 new employees, each one needs only 1 user line plus a group membership. And when a group policy is edited, every member of that group is updated.

`terraform destroy` removes everything with one command. This went beyond the original scope and shows how powerful Terraform is. Terraform also works across clouds, so the same tool and skills carry over if StartupCo expands to Azure or Google Cloud.

## Repo Structure

```
StartupCo-Terraform/
├── providers.tf        # Terraform and AWS provider blocks
├── variables.tf        # Input variables (aws_region)
├── iam.tf              # Groups, users, memberships, policy attachments, RequireMFA, password policy
├── require-mfa.json    # RequireMFA policy document
├── outputs.tf          # company_directory: each user and their group
├── main.tf             # Reserved for future infrastructure (StartupCo's VPC, EC2, RDS and S3 are managed by their team)
├── images/             # Before and after architecture diagrams
└── .gitignore          # Keeps .terraform/, state files and .tfvars out of Git
```

## How to Use

**Prerequisites:** Terraform 1.x, the AWS CLI, and an AWS CLI profile that can manage IAM in the target account (for example, a profile that assumes `OrganizationAccountAccessRole` in a member account).

```bash
export AWS_PROFILE=<your-profile>
terraform init
terraform plan      # expect: 35 to add
terraform apply
```

To remove everything:

```bash
terraform destroy
```

**Note:** users are created without console passwords, so no secrets end up in the state file. Set passwords through your onboarding process.
