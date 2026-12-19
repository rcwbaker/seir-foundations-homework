# Week 11: Maarek's S3 static site lab, in Terraform

Ronnie Baker · SEIR Foundations Class 8 · Site region **us-west-2** · State in my existing S3 backend (eu-west-1), key `s3-static-site/terraform.tfstate` · Time zone CST

Lab instructions: [Aaron's S3 Static Site Lab](https://github.com/aaron-dm-mcdonald/class8-notes/blob/main/terraform/s3-static-site-resources/README.md)

## Requirements checklist

| Requirement | Status | Evidence |
|---|---|---|
| New project folder and new state file | ✅ | Own folder; backend key `s3-static-site/terraform.tfstate` |
| Reuse the existing backend bucket (don't create a new one) | ✅ | `0-backend.tf` points at my class 5 state bucket (account number masked here) |
| Region `us-west-2`, latest AWS provider | ✅ | `provider "aws" { region = "us-west-2" }`, `hashicorp/aws ~> 6.0` |
| Everything in Terraform, apply and destroy with no errors | ✅ | [`logs/apply.log`](logs/apply.log) (10 added), [`logs/destroy.log`](logs/destroy.log) (10 destroyed, state empty) |
| Bucket with static website hosting | ✅ | `aws_s3_bucket_website_configuration.site` (index + error documents) |
| At least 5 objects, at the bucket root | ✅ | `error.html`, `img.png`, `index.html`, `main.js`, `styles.css` ([`logs/verify.log`](logs/verify.log)) |
| `content_type` set on every object | ✅ | 200 + correct MIME type for every file in `verify.log` |
| One output with the website endpoint (not the object URL) | ✅ | `website_url` |
| Invalid path returns the provided error page | ✅ | `/DOES-NOT-EXIST` → **404** with the provided `error.html` body |
| No ACLs | ✅ | Access comes only from the bucket policy; `block_public_acls` and `ignore_public_acls` stay `true` |
| Style guide (snake_case local names) | ✅ | `aws_s3_bucket.site`, `aws_s3_object.site`, `terraform fmt` clean |

## Run

| Step | Time (CST, Dec 19 2026) | Result |
|---|---|---|
| `init`, `validate` | 05:42 | Success |
| `plan -out` | 05:42 | 10 to add ([`tfplan-1797680560.txt`](tfplan-1797680560.txt)) |
| `apply` saved plan | 05:43 | **10 added**, output `website_url = http://seir-static-site-ronniebaker-3640565c.s3-website-us-west-2.amazonaws.com` |
| Verify with curl | 05:43 | `/` 200 text/html · `styles.css` 200 text/css · `main.js` 200 text/javascript · `img.png` 200 image/png · `/DOES-NOT-EXIST` **404** error page |
| Reviewed destroy | 05:44 | Plan 10 to destroy → **10 destroyed**, state list empty |

The site is destroyed, so the URL above no longer works. Run `terraform apply` again to rebuild it in a few seconds.

**Screenshots:** [FILL IN: browser screenshots of the home page and the 404 page with my clock, if Theo/Aaron want them: `site_home.jpg`, `site_404.jpg`]

## Files

| File | What it does |
|---|---|
| `0-backend.tf` | Terraform + provider versions, S3 backend (existing bucket, new key), `us-west-2` provider with default tags |
| `1-s3.tf` | `random_id` suffix, the bucket (`force_destroy` so destroy works with objects in it), website configuration, public access block |
| `2-objects.tf` | `for_each` over `fileset("site", "*")` uploads all 5 files, with `etag = filemd5(...)` and a MIME map for `content_type` |
| `3-iam.tf` | Public-read bucket policy, written with the `aws_iam_policy_document` data source; `depends_on` the public access block |
| `outputs.tf` | `website_url` (clickable `http://` URL) and `bucket_policy` |
| `site/` | Aaron's provided web assets, unchanged |

## Bonus challenges

| Bonus | Done | How |
|---|---|---|
| Unique bucket name | ✅ | `random_id` (4 bytes → 8 hex chars) appended to the name |
| Clickable URL output | ✅ | `"http://${aws_s3_bucket_website_configuration.site.website_endpoint}"` |
| `etag` on objects | ✅ | `etag = filemd5("site/${each.value}")`: editing a file locally changes its MD5, so the next plan shows an update |
| Path expressions | ✅ (answer below) | Not used |
| Save the policy with `terraform output` | ✅ | `terraform output -raw bucket_policy > policy.json` (sample in `policy.json.example`) |
| Policy via `aws_iam_policy_document` | ✅ | `3-iam.tf` |

## Notes: design decisions

- **Why `depends_on` on the bucket policy:** new buckets have Block Public Access on, and S3 rejects a public bucket policy until `block_public_policy` is off. The policy never references the access-block resource, so without `depends_on` Terraform could create both at the same time and the policy call would fail with AccessDenied.
- **Why `for_each` instead of five `aws_s3_object` blocks:** `fileset` returns the five file names, so one block covers all of them, and adding a sixth file to `site/` needs no code change. The key is the file name, so objects land at the bucket root and the HTML paths work as-is.
- **Why a MIME map:** S3 sends whatever `content_type` you give it. Without it the browser downloads the file instead of rendering it. The map uses each file's extension to choose `text/html`, `text/css`, `text/javascript` or `image/png`.
- **Why `force_destroy = true`:** `terraform destroy` would otherwise fail on a non-empty bucket if an object was added outside Terraform. Here Terraform also deletes the objects it uploaded, but `force_destroy` keeps destroy clean either way.
- **Why the backend region differs from the provider region:** the backend block is where the state file lives (my existing eu-west-1 bucket). The provider block is where resources get built (us-west-2). They are independent.
- **Path expressions:** `path.module` is the folder of the module the expression is in, `path.root` is the root module's folder, and `path.cwd` is where you ran `terraform`. They matter when a module is called from somewhere else, because relative paths resolve from the working directory. All my code is in the root module and I run Terraform from this folder, so `site/...` works without them.

## Documentation I used

- AWS provider: [`aws_s3_bucket`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket), [`aws_s3_bucket_website_configuration`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_website_configuration), [`aws_s3_bucket_public_access_block`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block), [`aws_s3_object`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_object), [`aws_s3_bucket_policy`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy), [`aws_iam_policy_document`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document)
- Terraform language: [`fileset`](https://developer.hashicorp.com/terraform/language/functions/fileset), [`filemd5`](https://developer.hashicorp.com/terraform/language/functions/filemd5), [`for_each`](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each), [`depends_on`](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on), [outputs](https://developer.hashicorp.com/terraform/language/values/outputs), [path references](https://developer.hashicorp.com/terraform/language/expressions/references#filesystem-and-workspace-info)
- AWS: [Hosting a static website on S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html), [Website access permissions](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteAccessPermissionsReqd.html), [Block Public Access](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-control-block-public-access.html)

## Questions for code review

1. Is `force_destroy = true` acceptable for a lab bucket, or should it be off so a destroy can never wipe a bucket someone else wrote to?
2. Should the MIME map live in `locals`, or is there a provider-side way to detect content types?
3. The data-source policy and Aaron's `jsonencode` policy produce the same JSON. Which one would you use at work, and why?
4. [FILL IN: my own questions after reading the code again]

> Drafted with Claude (Claude Code) on 2026-12-19. Aaron asked us to try this lab without AI, so be ready to explain every line yourself.
