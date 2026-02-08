resource "aws_s3_bucket" "this" {
  bucket = "resources-${random_string.suffix.result}"
  tags = {
    Name = "Resources Bucket"
  }
}

resource "random_string" "suffix" {
  length  = 10
  special = false
  upper   = false
}
# Additional string for name uniqueness

resource "aws_iam_role" "s3_bucket_role" {
  name = "s3-bucket-role-readonly"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
  tags = {
    tag-key = "s3-bucket-role-readonly"
  }
}

resource "aws_iam_role_policy" "s3_bucket_role_policy" {
  name = "s3-bucket-role-policy"
  role = aws_iam_role.s3_bucket_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect = "Allow"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
      },
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "app-server-instance-profile"
  role = aws_iam_role.s3_bucket_role.name
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.this.id
  key          = "index.html"
  source       = "${path.root}/files/index.html"
  content_type = "text/html"
  etag         = filemd5("${path.root}/files/index.html")
}