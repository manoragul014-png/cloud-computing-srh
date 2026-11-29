# Workshop 4: Docker and Kubernetes on Google Kubernetes Engine (GKE)

## 1. Objective

The objective of this workshop was to deploy an event generator application on Google Kubernetes Engine (GKE) using Docker, Terraform, and Kubernetes.

We also explored Kubernetes features such as deployment management, self-healing, scaling, and application rollbacks.

## 2. Tools and Technologies Used

- Google Cloud Platform (GCP)
- Terraform
- Docker
- Google Artifact Registry
- Google Kubernetes Engine (GKE)
- Kubernetes CLI (kubectl)
- Google Cloud Shell

**Google Cloud Project ID:** `mano-515116`

**Cluster Name:** `freight`

**Docker Image:** `europe-west3-docker.pkg.dev/mano-515116/freight/generator:v1`

## 3. Kubernetes Cluster and Deployment

The GKE cluster was created using Terraform, and the event generator application was deployed using a Kubernetes Deployment configuration.

**Command to check nodes:**

`kubectl get nodes -o wide`

**Observed result:**

- Node name: `gke-freight-main-81316856-zghb`
- Node status: `Ready`
- Kubernetes version: `v1.36.4-gke.2377000`

**Command to check the Deployment:**

`kubectl get deployment generator`

**Observed result:**

- Deployment: `generator`
- Ready: `1/1`
- Up-to-date: `1`
- Available: `1`

This confirms that the cluster was available and the generator Deployment was running successfully.

## 4. Pod Status

**Command:**

`kubectl get pods -o wide`

**Actual output:**

[PASTE THE OUTPUT OF THIS COMMAND HERE]

This command displays the pod name, running status, restart count, and the node where the pod is running.

## 5. Generator Application Logs

**Command:**

`kubectl logs deployment/generator --tail=5`

**Observed result:**

The generator successfully produced shipment events in JSON format.

The logs contained both AIR and OCEAN transportation modes, including event types such as:

- DEPARTED
- DISCHARGED
- BOOKED
- ARRIVED

This confirms that the containerized event generator was running and producing data.

## 6. Kubernetes Self-Healing

**Commands:**

`kubectl delete pod -l app=generator`

`kubectl get pods --watch`

**Explanation:**

Kubernetes self-healing means it automatically replaces a failed or deleted pod to maintain the required number of application instances.

The generator Deployment is configured to maintain one replica. When a pod is deleted, Kubernetes should automatically create a replacement pod with a new name.

**Observed result:**

[AFTER PERFORMING THE DELETION TEST, WRITE WHAT YOU OBSERVED HERE]

## 7. Kubernetes Scaling

**Commands:**

`kubectl scale deployment generator --replicas=3`

`kubectl get pods -o wide`

`kubectl scale deployment generator --replicas=1`

**Explanation:**

Kubernetes scaling allows us to increase or decrease the number of application instances based on requirements.

During this exercise, the target is to increase the generator replicas from one to three and then reduce them back to one.

**Observed result:**

[CONFIRM THE RESULTS AFTER COMPLETING THE SCALING TEST]

## 8. Deployment Rollout and Rollback

**Command:**

`kubectl rollout history deployment/generator`

**Actual rollout history from Cloud Shell:**

| Revision | Change Cause |
|---|---|
| 2 | None recorded |
| 3 | None recorded |

This confirms that Kubernetes recorded multiple deployment revisions.

In the workshop, the generator's configuration is updated by setting `MODE` to `air` and `RATE` to `5`.

The purpose of the rollback exercise is to restore the previous application configuration when necessary.

**Rollback command:**

`kubectl rollout undo deployment/generator`

**Rollback verification:**

[CONFIRM THAT THE PREVIOUS CONFIGURATION WAS RESTORED AND THE YAML FILE WAS UPDATED ACCORDINGLY]

## 9. Key Learnings

Through this workshop, I learned:

1. How Terraform can create and manage a GKE cluster.
2. How Docker packages an application into a container image.
3. How Artifact Registry stores Docker images.
4. How Kubernetes Deployments manage containerized applications.
5. How Kubernetes self-healing replaces deleted pods.
6. How scaling changes the number of running application replicas.
7. How rollout history and rollback help manage application updates.

## 10. Conclusion

The event generator was successfully deployed on Google Kubernetes Engine.

The Kubernetes node showed `Ready`, the generator Deployment showed `1/1` available, and the application successfully produced AIR and OCEAN shipment events.

This workshop demonstrated how Docker, Terraform, and Kubernetes work together to deploy and manage containerized applications in the cloud.
