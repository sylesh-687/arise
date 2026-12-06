# Task 4 — Least-Privilege Policy Writing

## Question

The `ci` user (from Task 3) needs to:
1. push Docker images to **one specific ECR repository**,
2. deploy a new task definition to **one specific ECS service**,
3. read (but not write) **one specific S3 bucket**.

Write a custom IAM policy, not a managed policy, that allows only this.
Explain what you deliberately left out.

## Answer

The policy is in `task04/ci-policy.json`. 


### What is allowed, and why

| Need | Actions | Resource | Why |
|---|---|---|---|
| ECR login | `ecr:GetAuthorizationToken` | `*` | Needed for `docker login`. This action doesn't support resource-level permissions, so it must be `*`. It only returns a registry token and gives no access to any repository on its own. |
| ECR push | `BatchCheckLayerAvailability`, `InitiateLayerUpload`, `UploadLayerPart`, `CompleteLayerUpload`, `PutImage`, `BatchGetImage` | `repository/app-repo` only | The set AWS documents for pushing an image. `BatchGetImage` is read-only and is used by the Docker client during push. |
| New task definition | `ecs:RegisterTaskDefinition` | `task-definition/app-task:*` | New revisions of this one family only. |
| Read current task definition | `ecs:DescribeTaskDefinition` | `*` | Read-only. Pipelines usually fetch the current definition and swap the image tag. The action has no resource-level permissions. Remove it if the pipeline builds the definition from a file. |
| Deploy | `ecs:UpdateService`, `ecs:DescribeServices` | `service/app-cluster/app-service` only | Point the one service at the new revision and wait for it to become stable. |
| Pass task roles | `iam:PassRole` | `app-task-role`, `app-task-execution-role` only, with condition `iam:PassedToService = ecs-tasks.amazonaws.com` | **Easy to miss:** a task definition that names a task or execution role needs `iam:PassRole`, or registration fails. The condition means the roles can only be passed to ECS tasks. |
| List bucket | `s3:ListBucket` | `arn:aws:s3:::app-build-artifacts` | Listing is checked against the bucket ARN. |
| Read objects | `s3:GetObject` | `arn:aws:s3:::app-build-artifacts/*` | Reading objects is checked against the object ARN. |

The only `*` resources are the two actions that AWS doesn't allow to be
scoped. Both are harmless on their own.

### What was deliberately left out, and why

**ECR**
- `ecr:BatchDeleteImage`, `DeleteRepository`, `CreateRepository`,
  `SetRepositoryPolicy`, `PutLifecyclePolicy`, `PutImageTagMutability`,
  `PutReplicationConfiguration`: managing the repository is an infrastructure
  job. A pipeline that can delete images or change the repository policy could
  remove rollback images or open the repository to other accounts.
- Push to **any other repository**: `repository/*` would let one compromised
  pipeline overwrite every service's images.
- `DescribeImages` / `ListImages`: not needed to push.

**ECS**
- `CreateService`, `DeleteService`, `CreateCluster`, `DeleteCluster`: the
  pipeline deploys an existing service; it doesn't create or remove
  infrastructure.
- `RunTask`, `StartTask`, `StopTask`:
