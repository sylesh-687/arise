# Task 3 — Multi-Account IAM & Cross-Account Access

## Question

**Account A (000000000000):**
- `group1`: CLI/programmatic-only access. Members: `engine`, `ci`.
- `group2`: full console + CLI access. Two named users of your choice.
- `roleA`: administrative access to all AWS services except IAM.
- `roleB`: its only permission is to assume a role in Account B.

**Account B (111111111111):**
- `roleC`: full access to a single named S3 bucket, assumable only by roleB
  in Account A, and by nothing else in Account A.

Answer in writing:
1. Would you really give `engine` and `ci` IAM users with access keys in
   production? What would you do instead?
2. In roleC's trust policy, what is the difference between trusting all of
   Account A (root) and trusting only roleB's ARN?

## Answer


### Q1. Would you really give `engine` and `ci` IAM users with access keys in production? What would you do instead?

**No.** Long-lived access keys , they never expire and leak easily. They also need manual rotation, and when they
are shared you can't tell which job or machine used them.

- oidc federation
- Instance Profile
- SSO, MFA ( for named users ) , Permission Boundary etc 

if these are not possible, store the secrets in Secret Manager and use Federation for credentials less ( Eg Store secrets in OpenBao, Attach the CI engine with JWT , Enable Secret rotation using Secret Manager ) 

### Q2. In roleC's trust policy, what is the difference between trusting all of Account A (root) and trusting only roleB's ARN?

- `arn:aws:iam::000000000000:root` this gives control to Account A to decide the scope 1. user or role in Account A
- `arn:aws:iam::000000000000:role/roleB` here only role B in account A can assume reducing the attack surface, enforcing least privilege
