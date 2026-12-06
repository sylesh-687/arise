# Task 5 — Find and Fix the Bug

## Question

The Terraform snippet below is meant to let **roleB** (Account A) assume
**roleC** (Account B). It doesn't work. Find the issues (one in the trust
policy, one in the permissions policy), fix them, and explain why each one
was failing.

```hcl
data "aws_iam_policy_document" "roleC_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:user/roleB"]
    }
  }
}

resource "aws_iam_role" "roleC" {
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}

resource "aws_iam_role_policy" "roleC_s3" {
  name = "roleC-s3-access"
  role = aws_iam_role.roleC.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:*"
      Resource = "*"
    }]
  })
}
```

## Answer


### Bug 1 — Trust policy: wrong principal type (`user/` instead of `role/`)

```hcl
identifiers = ["arn:aws:iam::000000000000:user/roleB"]   # broken
identifiers = ["arn:aws:iam::000000000000:role/roleB"]   # fixed
```


### Bug 2 — Permissions policy: `s3:*` on `Resource = "*"`

```hcl
Resource = "*"                                                      # broken
Resource = ["arn:aws:s3:::<bucket>", "arn:aws:s3:::<bucket>/*"]     # fixed
```


### Fixed code

```hcl
data "aws_iam_policy_document" "roleC_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:role/roleB"]
    }
  }
}

resource "aws_iam_role" "roleC" {
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}

resource "aws_iam_role_policy" "roleC_s3" {
  name = "roleC-s3-access"
  role = aws_iam_role.roleC.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "s3:*"
      Resource = [
        "arn:aws:s3:::acme-shared-data-111111111111",
        "arn:aws:s3:::acme-shared-data-111111111111/*",
      ]
    }]
  })
}
```
