#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y nginx

cat <<'EOF' > /usr/share/nginx/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Terraform AWS Web Server</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: #0f172a;
      color: #f8fafc;
      display: flex;
      justify-content: center;
      align-items: center;
      height: 100vh;
      margin: 0;
    }
    .card {
      background: #1e293b;
      padding: 2rem 3rem;
      border-radius: 12px;
      border: 1px solid #334155;
      text-align: center;
      max-width: 520px;
    }
    h1 { color: #38bdf8; margin-top: 0; }
    p { color: #cbd5e1; line-height: 1.6; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Deployment Successful</h1>
    <p>This Nginx web server was automatically provisioned using <strong>Terraform Modules</strong>, <strong>IAM Instance Profile</strong>, and <strong>EC2 User Data</strong>.</p>
    <p>Environment: <strong>${environment}</strong> | S3 Bucket: <strong>${s3_bucket_name}</strong></p>
  </div>
</body>
</html>
EOF

systemctl enable nginx
systemctl start nginx