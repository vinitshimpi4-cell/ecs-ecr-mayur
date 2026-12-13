# StreamFlix — AWS ECR + ECS Fargate Demo

This project packages a static streaming-style website in an Nginx Docker image, pushes it to Amazon ECR, and runs it on Amazon ECS Fargate.

## Files
- `index.html`, `style.css`, `app.js`: website source
- `Dockerfile`: builds the Nginx image
- `task-definition.json`: ECS task definition template
- `scripts/build-and-push.sh`: creates ECR repository if needed, builds, tags, logs in, and pushes the image

## Requirements
AWS CLI configured, Docker installed, and IAM permissions for ECR/ECS. An ECS task execution role named `ecsTaskExecutionRole` should exist with `AmazonECSTaskExecutionRolePolicy`.

## 1. Build and push image to ECR
Run from this project folder:
```bash
chmod +x scripts/build-and-push.sh
AWS_REGION=ap-south-1 ./scripts/build-and-push.sh
```
Change the region if your AWS resources use another region. Copy the ECR image URI printed by the script.

## 2. Update task-definition.json
Replace `YOUR_ACCOUNT_ID` with your AWS account ID and `YOUR_REGION` with your AWS region in both the image URI and log options. Verify the execution role ARN.

Register the task definition:
```bash
aws logs create-log-group --log-group-name /ecs/streamflix --region ap-south-1
aws ecs register-task-definition --cli-input-json file://task-definition.json --region ap-south-1
```
If the log group already exists, the create-log-group command may return an error; you can continue.

## 3. Create ECS cluster
```bash
aws ecs create-cluster --cluster-name streamflix-cluster --region ap-south-1
```

## 4. Create Fargate service
Replace subnet IDs and security-group ID with your own VPC resources:
```bash
aws ecs create-service --cluster streamflix-cluster --service-name streamflix-service --task-definition streamflix-task --desired-count 1 --launch-type FARGATE --network-configuration 'awsvpcConfiguration={subnets=[subnet-xxxxxxxx,subnet-yyyyyyyy],securityGroups=[sg-xxxxxxxx],assignPublicIp=ENABLED}' --region ap-south-1
```
The task security group must allow inbound TCP port 80. Public IP access also requires public subnets with a route to an Internet Gateway.

## 5. Test
Find the running task in ECS Console → Cluster → Tasks → select task → Networking → Public IP. Open `http://PUBLIC-IP`.

## Troubleshooting
- `index.html not found`: run `pwd` and `ls -la`; build from the folder containing both Dockerfile and index.html.
- ECR access denied: verify `aws sts get-caller-identity`, region, and IAM ECR permissions.
- ECS task stops: inspect Stopped reason and CloudWatch logs; verify image URI and task execution role.
- No public IP: use public subnets and `assignPublicIp=ENABLED`.

For production, put an Application Load Balancer in front of ECS rather than relying on a task public IP. This is a learning project; customize the site and AWS resource IDs before deployment.
