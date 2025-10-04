# EKS Cluster with ALB and HTTPBin Deployment

This project contains Terraform code to provision a complete EKS cluster on AWS and deploy the `kennethreitz/httpbin` application exposed via an Application Load Balancer.

## Infrastructure

This project creates the following resources:

**AWS Resources:**

*   **VPC:** A new VPC with public and private subnets.
*   **EKS Cluster:** An EKS cluster with an EC2-based node group using spot instances (cheaper).
*   **Application Load Balancer (ALB):** An internet-facing ALB to expose the `httpbin` application.
*   **IAM Roles and Policies:** Necessary IAM roles and policies for the EKS cluster, nodes, and the AWS Load Balancer Controller.

**Kubernetes Resources:**

*   **`httpbin` Namespace:** A dedicated namespace for the `httpbin` application.
*   **`httpbin` Deployment:** A deployment for the `httpbin` application.
*   **`httpbin` Service:** A `NodePort` service for the `httpbin` application.
*   **Ingress:** A Kubernetes Ingress object that defines the routing rules for the ALB.
*   **AWS Load Balancer Controller:** The controller is installed via Helm and is responsible for managing the ALB.

## Deployment

1.  **Initialize Terraform:**
    ```bash
    terraform init
    ```

2.  **Apply the configuration:**
    ```bash
    terraform apply
    ```
    This will provision all the necessary AWS and Kubernetes resources. It might take a few minutes for the EKS cluster and the node group to be ready.

## Accessing the Application

Once the `terraform apply` command is complete, the `httpbin` application will be accessible via the Application Load Balancer.

1.  **Get the ALB address:**
    It might take a minute or two for the ALB address to be available. You can get the address by running the following command:
    ```bash
    kubectl get ingress httpbin-ingress -n httpbin
    ```
    Look for the value in the `ADDRESS` column.

2.  **Access the application:**
    You can now use `curl` or your web browser to access the `httpbin` application using the ALB address:
    ```bash
    curl http://k8s-httpbin-httpbini-6918b27bc6-791129969.us-east-1.elb.amazonaws.com/get
    ```
    You should see a JSON response from the httpbin service.

## Cleanup

To destroy all the resources created by this project, run the following command:

```bash
terraform destroy
```