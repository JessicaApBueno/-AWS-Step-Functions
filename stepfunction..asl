{
  "Comment": "Workflow para criar e configurar um site estático no S3.",
  "StartAt": "CriarBucketS3",
  "States": {
    "CriarBucketS3": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:createBucket",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "CreateBucketConfiguration": {
          "LocationConstraint": "us-east-1"
        }
      },
      "Next": "ConfigurarSiteEstatico"
    },
    "ConfigurarSiteEstatico": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:putBucketWebsite",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "WebsiteConfiguration": {
          "IndexDocument": {
            "Suffix": "index.html"
          }
        }
      },
      "Next": "ConfigurarAcessoPublico"
    },
    "ConfigurarAcessoPublico": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:putBucketPolicy",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "Policy": "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"PublicReadGetObject\",\"Effect\":\"Allow\",\"Principal\":\"*\",\"Action\":[\"s3:GetObject\"],\"Resource\":[\"arn:aws:s3:::NOME-UNICO-DO-SEU-BUCKET/*\"]}]}"
      },
      "End": true
    }
  }
}
